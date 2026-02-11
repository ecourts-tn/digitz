<?php

namespace App\Controllers;

use App\Models\DocumentModel;
use App\Models\DocumentAccessLogModel;
use App\Models\CategoryModel;
use App\Libraries\DocumentUploader;
use CodeIgniter\API\ResponseTrait;

class DocumentController extends BaseController{

    use ResponseTrait;
    
    protected $model;
    protected $uploader;
    protected $categoryModel;
    protected $documentAccessLogModel;

    public function __construct(){

        $this->model = new DocumentModel();
        $this->categoryModel = new CategoryModel();
        $this->documentAccessLogModel = new DocumentAccessLogModel();
        $this->uploader = new DocumentUploader();
        helper(['form', 'text', 'date']);
    }
    
    public function index(){

        $perPage = $this->request->getGet('perPage') ?? 20;
        $page = $this->request->getGet('page') ?? 1;
        
        $keywords = $this->request->getGet('search');
        $category = $this->request->getGet('category');
        $department = $this->request->getGet('department');
        $dateFrom = $this->request->getGet('date_from');
        $dateTo = $this->request->getGet('date_to');
        
        $filters = [
            'category_id' => $category,
            'department_id' => $department
        ];
        
        if ($dateFrom && $dateTo) {
            $filters['upload_date >='] = $dateFrom;
            $filters['upload_date <='] = $dateTo;
        }      
        $documents = $this->model->search($keywords, $filters, $perPage, ($page - 1) * $perPage);

        $total = $this->model->getSearchCount($keywords, $filters);
                
        $data = [
            'documents' => $documents,
            'categories' => $this->categoryModel->findAll(),
            'pager' => [
                'total' => $total,
                'perPage' => $perPage,
                'page' => $page
            ],
            'filters' => $this->request->getGet()
        ];
        
        return view('documents/index', $data);
    }
    
    public function upload()
    {
        if ($this->request->getMethod(true) === 'POST') {
            $validation = service('validation');
            
            $rules = [
                'title' => 'required|min_length[3]',
                'category_id' => 'required|numeric',
                'document_file' => 'uploaded[document_file]|max_size[document_file,10240]|mime_in[document_file,application/pdf,image/jpeg,image/png,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document]'
            ];
            
            if (!$validation->setRules($rules)->run($this->request->getPost())) {
                return redirect()->back()->withInput()->with('errors', $validation->getErrors());
            }
            
            // Generate document number
            $docNumber = 'DOC-' . date('Ymd') . '-' . random_string('numeric', 4);
            
            // Upload file
            $file = $this->request->getFile('document_file');
            $uploadResult = $this->uploader->upload($file);
            
            if (!$uploadResult['success']) {
                return redirect()->back()->withInput()->with('error', $uploadResult['message']);
            }
            
            // Prepare document data
            $documentData = [
                'document_number' => $docNumber,
                'title' => $this->request->getPost('title'),
                'description' => $this->request->getPost('description'),
                'category_id' => $this->request->getPost('category_id'),
                'department_id' => 1,
                'file_name' => $uploadResult['file_name'],
                'file_path' => $uploadResult['file_path'],
                'file_size' => $uploadResult['file_size'],
                'file_type' => $uploadResult['file_type'],
                'uploaded_by' => 1,
                'tags' => $this->request->getPost('tags'),
                'expiry_date' => '2026-02-02',
                'access_level' => $this->request->getPost('access_level') ?? 'department'
            ];
            
            // Extract text from document (OCR)
            if (config('DocumentConfig')->ocrEnabled && in_array($uploadResult['file_type'], ['pdf', 'jpg', 'jpeg', 'png'])) {
                $ocrText = $this->uploader->extractText($uploadResult['file_path']);
                $documentData['metadata'] = json_encode(['ocr_text' => $ocrText]);
            }
            // Save document
            if ($this->model->save($documentData)) {
                // Log activity
                // log_activity(user()->id, 'uploaded document: ' . $documentData['title']);
                
                return redirect()->to('/documents')->with('success', 'Document uploaded successfully');
            }
            
            return redirect()->back()->withInput()->with('error', 'Failed to save document');
        }
        
        $categoryModel = new CategoryModel();
        $data['categories'] = $categoryModel->findAll();
        
        return view('documents/upload', $data);
    }
    
    public function view($id)
    {
        $document = $this->model->getDocumentWithRelations($id);
        
        if (!$document) {
            return redirect()->to('/documents')->with('error', 'Document not found');
        }
        
        // Check access permissions
        if (!$this->checkAccess($document)) {
            return redirect()->to('/documents')->with('error', 'Access denied');
        }
        
        // Log access
        $this->logAccess($id, 'view');
        
        $data['document'] = $document;
        return view('documents/view', $data);
    }
    
    public function download($id)
    {
        $document = $this->model->find($id);
        
        if (!$document) {
            return $this->response->setStatusCode(404)->setBody('Document not found');
        }
        
        // Check access permissions
        if (!$this->checkAccess($document)) {
            return $this->response->setStatusCode(403)->setBody('Access denied');
        }
        
        // Apply watermark if needed
        $filePath = $document->file_path;
        if (config('DocumentConfig')->watermarkEnabled && $document->access_level === 'confidential') {
            $filePath = $this->uploader->applyWatermark($document->file_path);
        }
        
        // Log access
        $this->logAccess($id, 'download');
        
        return $this->response->download($filePath, null);
    }
    
    public function delete($id)
    {
        if ($this->request->getMethod() === 'post') {
            $document = $this->model->find($id);
            
            if (!$document) {
                return redirect()->back()->with('error', 'Document not found');
            }
            
            // Soft delete
            if ($this->model->delete($id)) {
                // Log activity
                log_activity(user()->id, 'deleted document: ' . $document->title);
                
                return redirect()->to('/documents')->with('success', 'Document deleted successfully');
            }
        }
        
        return redirect()->back()->with('error', 'Failed to delete document');
    }
    
    // public function bulkUpload()
    // {
    //     if ($this->request->getMethod() === 'post') {
    //         $files = $this->request->getFileMultiple('documents');
    //         $categoryId = $this->request->getPost('category_id');
            
    //         $successCount = 0;
    //         $errorCount = 0;
    //         $errors = [];
            
    //         foreach ($files as $file) {
    //             if ($file->isValid() && !$file->hasMoved()) {
    //                 $uploadResult = $this->uploader->upload($file);
                    
    //                 if ($uploadResult['success']) {
    //                     $docNumber = 'DOC-' . date('Ymd') . '-' . random_string('numeric', 4);
                        
    //                     $documentData = [
    //                         'document_number' => $docNumber,
    //                         'title' => $file->getClientName(),
    //                         'category_id' => $categoryId,
    //                         'department_id' => user()->department_id,
    //                         'file_name' => $uploadResult['file_name'],
    //                         'file_path' => $uploadResult['file_path'],
    //                         'file_size' => $uploadResult['file_size'],
    //                         'file_type' => $uploadResult['file_type'],
    //                         'uploaded_by' => user()->id
    //                     ];
                        
    //                     if ($this->model->save($documentData)) {
    //                         $successCount++;
    //                     } else {
    //                         $errorCount++;
    //                         $errors[] = $file->getClientName();
    //                     }
    //                 } else {
    //                     $errorCount++;
    //                     $errors[] = $file->getClientName() . ': ' . $uploadResult['message'];
    //                 }
    //             }
    //         }
            
    //         $message = "Uploaded {$successCount} documents successfully";
    //         if ($errorCount > 0) {
    //             $message .= ". Failed: {$errorCount} documents";
    //         }
            
    //         return redirect()->to('/documents')->with('success', $message);
    //     }
        
    //     $categoryModel = new CategoryModel();
    //     $data['categories'] = $categoryModel->findAll();
        
    //     return view('documents/bulk_upload', $data);
    // }

    public function bulkUpload()
{
    if ($this->request->getMethod() === 'post') {
        // Validate category
        $validation = service('validation');
        $validation->setRules([
            'category_id' => 'required|numeric',
            'documents.*' => 'uploaded[documents]|max_size[documents,10240]|mime_in[documents,application/pdf,image/jpeg,image/png,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document]'
        ]);
        
        if (!$validation->withRequest($this->request)->run()) {
            return $this->response->setJSON([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $validation->getErrors()
            ]);
        }
        
        $files = $this->request->getFileMultiple('documents');
        $categoryId = $this->request->getPost('category_id');
        $accessLevel = $this->request->getPost('access_level') ?? 'department';
        
        $successCount = 0;
        $errorCount = 0;
        $errors = [];
        
        foreach ($files as $file) {
            if ($file->isValid() && !$file->hasMoved()) {
                $uploadResult = $this->uploader->upload($file);
                
                if ($uploadResult['success']) {
                    // Generate unique document number
                    $docNumber = 'DOC-' . date('Ymd') . '-' . random_string('numeric', 4);
                    
                    $documentData = [
                        'document_number' => $docNumber,
                        'title' => pathinfo($file->getClientName(), PATHINFO_FILENAME),
                        'category_id' => $categoryId,
                        'department_id' => user()->department_id,
                        'file_name' => $uploadResult['file_name'],
                        'file_path' => $uploadResult['file_path'],
                        'file_size' => $uploadResult['file_size'],
                        'file_type' => $uploadResult['file_type'],
                        'uploaded_by' => user()->id,
                        'access_level' => $accessLevel
                    ];
                    
                    if ($this->model->save($documentData)) {
                        $successCount++;
                    } else {
                        $errorCount++;
                        $errors[] = $file->getClientName() . ': Failed to save to database';
                    }
                } else {
                    $errorCount++;
                    $errors[] = $file->getClientName() . ': ' . $uploadResult['message'];
                }
            } else {
                $errorCount++;
                $errors[] = $file->getClientName() . ': Invalid file';
            }
        }
        
        return $this->response->setJSON([
            'success' => true,
            'message' => "Upload completed. Success: {$successCount}, Failed: {$errorCount}",
            'success_count' => $successCount,
            'error_count' => $errorCount,
            'errors' => $errors
        ]);
    }
    
    // GET request - show bulk upload form
    $categoryModel = new CategoryModel();
    $data['categories'] = $categoryModel->findAll();
    
    return view('documents/bulk_upload', $data);
}

public function quickUpload()
{
    if ($this->request->getMethod() === 'post') {
        $file = $this->request->getFile('quick_file');
        $categoryId = $this->request->getPost('quick_category') ?? 1;
        
        if ($file && $file->isValid()) {
            $uploadResult = $this->uploader->upload($file);
            
            if ($uploadResult['success']) {
                $docNumber = 'DOC-' . date('Ymd') . '-' . random_string('numeric', 4);
                
                $documentData = [
                    'document_number' => $docNumber,
                    'title' => pathinfo($file->getClientName(), PATHINFO_FILENAME),
                    'category_id' => $categoryId,
                    'department_id' => user()->department_id,
                    'file_name' => $uploadResult['file_name'],
                    'file_path' => $uploadResult['file_path'],
                    'file_size' => $uploadResult['file_size'],
                    'file_type' => $uploadResult['file_type'],
                    'uploaded_by' => user()->id
                ];
                
                if ($this->model->save($documentData)) {
                    return $this->response->setJSON([
                        'success' => true,
                        'message' => 'Document uploaded successfully',
                        'document_id' => $this->model->getInsertID()
                    ]);
                }
            }
        }
        
        return $this->response->setJSON([
            'success' => false,
            'message' => 'Failed to upload document'
        ]);
    }
}
    
    public function apiSearch()
    {
        $keywords = $this->request->getGet('q');
        $documents = $this->model->search($keywords, [], 10);
        
        $results = [];
        foreach ($documents as $doc) {
            $results[] = [
                'id' => $doc->id,
                'title' => $doc->title,
                'document_number' => $doc->document_number,
                'category' => $doc->category_name,
                'upload_date' => $doc->upload_date,
                'file_type' => $doc->file_type,
                'icon' => $doc->getIcon()
            ];
        }
        
        return $this->respond($results);
    }
    
    private function checkAccess($document)
    {
        return true;
        $user = user();
        
        if ($user->isAdmin()) {
            return true;
        }
        
        switch ($document->access_level) {
            case 'public':
                return true;
            case 'department':
                return $document->department_id == $user->department_id;
            case 'confidential':
                return in_array($user->role, ['manager', 'admin']);
            default:
                return false;
        }
    }
    
    private function logAccess($documentId, $action)
    {
        
        $logData = [
            'document_id' => $documentId,
            'user_id' => 1, //user()->id,
            'action' => $action,
            'ip_address' => $this->request->getIPAddress(),
            'user_agent' => $this->request->getUserAgent()->getAgentString(),
            'access_time' => date('Y-m-d H:i:s')
        ];
        $this->documentAccessLogModel->save($logData);
    }

    /**
        * Edit document
    */
    public function edit($id)
    {
        // Get the document
        $document = $this->model->find($id);
        
        if (!$document) {
            return redirect()->to(route_to('document.index'))->with('error', 'Document not found');
        }
        
        // Check permission
        // if (!$this->hasPermission('edit_document') && $document->uploaded_by != user()->id) {
        //     return redirect()->to('/documents')->with('error', 'You do not have permission to edit this document');
        // }
        $data = [
            'title' => 'Edit Document',
            'document' => $document,
            'categories' => $this->categoryModel->getCategories(),
            'sub_categories' => $this->categoryModel->getCategories($document->category_id),
            'breadcrumbs' => [
                ['title' => 'Documents', 'url' => '/documents'],
                ['title' => 'Edit Document', 'active' => true]
            ]
        ];
        
        return view('documents/edit', $data);
    }

/**
 * Update document
 */
public function update($id)
{
    if ($this->request->getMethod() === 'post') {
        // Get the document
        $document = $this->model->find($id);
        
        if (!$document) {
            return redirect()->back()->with('error', 'Document not found');
        }
        
        // Check permission
        // if (!$this->hasPermission('edit_document') && $document->uploaded_by != user()->id) {
        //     return redirect()->back()->with('error', 'You do not have permission to edit this document');
        // }
        
        // Validation rules
        $validation = service('validation');
        $rules = [
            'title' => 'required|min_length[3]|max_length[255]',
            'category_id' => 'required|numeric',
            'document_number' => "required|is_unique[documents.document_number,id,{$id}]"
        ];
        
        // Validate
        if (!$validation->setRules($rules)->run($this->request->getPost())) {
            return redirect()->back()
                ->withInput()
                ->with('errors', $validation->getErrors());
        }
        
        // Prepare update data
        $updateData = [
            'title' => $this->request->getPost('title'),
            'description' => $this->request->getPost('description'),
            'category_id' => $this->request->getPost('category_id'),
            'document_number' => $this->request->getPost('document_number'),
            'tags' => $this->request->getPost('tags'),
            'expiry_date' => $this->request->getPost('expiry_date'),
            'access_level' => $this->request->getPost('access_level') ?? 'department',
            'status' => $this->request->getPost('status') ?? 'active'
        ];
        
        // Handle file upload if new file provided
        $file = $this->request->getFile('document_file');
        if ($file && $file->isValid() && !$file->hasMoved()) {
            // Validate file
            if (!$this->validateFile($file)) {
                return redirect()->back()
                    ->withInput()
                    ->with('error', 'Invalid file type or size');
            }
            
            // Upload new file
            $uploadResult = $this->uploader->upload($file);
            
            if (!$uploadResult['success']) {
                return redirect()->back()
                    ->withInput()
                    ->with('error', $uploadResult['message']);
            }
            
            // Delete old file
            if (file_exists($document->file_path)) {
                unlink($document->file_path);
            }
            
            // Update file information
            $updateData['file_name'] = $uploadResult['file_name'];
            $updateData['file_path'] = $uploadResult['file_path'];
            $updateData['file_size'] = $uploadResult['file_size'];
            $updateData['file_type'] = $uploadResult['file_type'];
            
            // Extract text from new file
            $extractionResult = $this->uploader->extractText($uploadResult['file_path']);
            if ($extractionResult['success']) {
                $metadata = json_decode($document->metadata ?? '{}', true) ?: [];
                $metadata['ocr_text'] = $extractionResult['clean_text'];
                $metadata['redacted_text'] = $extractionResult['redacted_text'];
                $metadata['extraction_metadata'] = $extractionResult['metadata'];
                $metadata['word_count'] = $extractionResult['metadata']['word_count'] ?? 0;
                
                $updateData['metadata'] = json_encode($metadata);
                $updateData['has_ocr_text'] = true;
                $updateData['word_count'] = $metadata['word_count'];
            }
        }
        
        // Update document
        if ($this->model->update($id, $updateData)) {
            // Log activity
            log_activity(user()->id, 'updated document: ' . $updateData['title']);
            
            return redirect()->to('/documents/view/' . $id)
                ->with('success', 'Document updated successfully');
        }
        
        return redirect()->back()
            ->withInput()
            ->with('error', 'Failed to update document');
    }
    
    return redirect()->to('/documents');
}

/**
 * Validate uploaded file
 */
private function validateFile($file)
{
    $allowedTypes = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'jpg', 'jpeg', 'png', 'gif'];
    $maxSize = 10 * 1024 * 1024; // 10MB
    
    $ext = strtolower($file->getClientExtension());
    $size = $file->getSize();
    
    return in_array($ext, $allowedTypes) && $size <= $maxSize;
}
}