<?php

namespace App\Libraries;

use Config\DocumentConfig;
use CodeIgniter\Files\File;
use App\Services\CourtDirectoryService;

class DocumentUploader
{
    protected $config;
    protected $cleaner;
    protected $directory; 

    public function __construct()
    {
        $this->config = config('DocumentConfig');
        $this->cleaner = new DocumentCleaner();
        $this->directory = new CourtDirectoryService();
    }
    
    /**
     * Upload a document file
     */
    public function upload($file)
    {
        if (!$file->isValid()) {
            return ['success' => false, 'message' => $file->getErrorString()];
        }
        
        // Validate file type
        if (!$this->validateFileType($file)) {
            return ['success' => false, 'message' => 'File type not allowed'];
        }
        
        // Validate file size
        if ($file->getSize() > $this->config->maxSize) {
            return ['success' => false, 'message' => 'File size exceeds maximum limit'];
        }
        
        // Generate unique filename
        $newName = $file->getRandomName();
        $originalName = $file->getClientName();
        $ext = $file->getClientExtension();

        $paths = $this->directory->createCourtDirectories(1);
        $yearMonth = date('Y/m');
        $uploadPath = $paths['main'] . $yearMonth;
        
        if (!is_dir($uploadPath)) {
            mkdir($uploadPath, 0777, true);
        }
        
        // Move file
        if ($file->move($uploadPath, $newName)) {
            $filePath = $uploadPath . '/' . $newName;
            
            // Generate thumbnail for images
            $thumbnail = null;
            if (in_array(strtolower($ext), ['jpg', 'jpeg', 'png', 'gif'])) {
                $thumbnail = $this->generateThumbnail($filePath, $newName);
            }
            
            // Extract file metadata
            $fileSize = $file->getSize();
            $mimeType = $file->getClientMimeType();
            
            return [
                'success' => true,
                'file_name' => $originalName,
                'file_path' => $filePath,
                'file_size' => $fileSize,
                'file_type' => strtolower($ext),
                'mime_type' => $mimeType,
                'thumbnail' => $thumbnail,
                'upload_date' => date('Y-m-d H:i:s')
            ];
        }
        
        return ['success' => false, 'message' => 'Failed to upload file'];
    }
    
    /**
     * Upload multiple files
     */
    public function uploadMultiple($files)
    {
        $results = [];
        
        foreach ($files as $file) {
            $results[] = $this->upload($file);
        }
        
        return $results;
    }
    
    /**
     * Generate thumbnail for image files
     */
    public function generateThumbnail($sourcePath, $filename)
    {
        $paths = $this->directory->createCourtDirectories(1);
        $thumbnailPath = $paths['thumbnails'] . date('Y/m');
        
        if (!is_dir($thumbnailPath)) {
            mkdir($thumbnailPath, 0777, true);
        }
        
        $thumbnailName = 'thumb_' . $filename;
        $thumbnailFullPath = $thumbnailPath . '/' . $thumbnailName;
        
        try {
            $image = \Config\Services::image()
                ->withFile($sourcePath)
                ->fit($this->config->thumbnailSize[0], $this->config->thumbnailSize[1], 'center')
                ->save($thumbnailFullPath);
            
            return $thumbnailFullPath;
        } catch (\Exception $e) {
            log_message('error', 'Thumbnail generation failed: ' . $e->getMessage());
            return null;
        }
    }
    
    /**
     * Extract text from any document type
     */
    public function extractText($filePath, $options = [])
    {
        $ext = strtolower(pathinfo($filePath, PATHINFO_EXTENSION));
        $result = [
            'raw_text' => '',
            'clean_text' => '',
            'redacted_text' => '',
            'metadata' => [],
            'success' => false
        ];
        
        try {
            switch ($ext) {
                case 'pdf':
                    $result = $this->extractFromPDF($filePath);
                    break;
                    
                case 'doc':
                case 'docx':
                    $result['raw_text'] = $this->extractFromWord($filePath);
                    break;
                    
                case 'txt':
                    $result['raw_text'] = file_get_contents($filePath);
                    break;
                    
                case 'jpg':
                case 'jpeg':
                case 'png':
                    if ($this->config->ocrEnabled) {
                        $result['raw_text'] = $this->extractFromImage($filePath);
                    }
                    break;
                    
                default:
                    $result['raw_text'] = '';
            }
            
            // Clean the text if we got any
            if (!empty($result['raw_text'])) {
                $result['clean_text'] = $this->cleaner->cleanText($result['raw_text']);
                
                // Extract metadata
                $result['metadata'] = $this->cleaner->extractMetadata($result['clean_text']);
                
                // Redact if option is set
                if (isset($options['redact_sensitive']) && $options['redact_sensitive']) {
                    $result['redacted_text'] = $this->cleaner->redactSensitiveInfo($result['clean_text']);
                } else {
                    $result['redacted_text'] = $result['clean_text'];
                }
                
                $result['success'] = true;
            }
            
        } catch (\Exception $e) {
            log_message('error', 'Text extraction failed: ' . $e->getMessage());
            $result['error'] = $e->getMessage();
        }
        
        return $result;
    }
    
    /**
     * Extract text from PDF
     */
    private function extractFromPDF($filePath)
    {
        try {
            // Check if Smalot PDF Parser is available
            if (!class_exists('Smalot\PdfParser\Parser')) {
                throw new \Exception('PDF parser library not installed');
            }
            
            $parser = new \Smalot\PdfParser\Parser();
            $pdf = $parser->parseFile($filePath);
            $rawText = $pdf->getText();
            
            // Clean and process the extracted text
            $cleanText = $this->cleaner->cleanText($rawText);
            
            // Extract metadata
            $metadata = $this->cleaner->extractMetadata($cleanText);
            $courtInfo = $this->cleaner->extractCourtDocumentInfo($cleanText);
            
            // Redact sensitive information if needed
            $redactedText = $this->cleaner->redactSensitiveInfo($cleanText);
            
            return [
                'raw_text' => $rawText,
                'clean_text' => $cleanText,
                'redacted_text' => $redactedText,
                'metadata' => array_merge($metadata, $courtInfo),
                'success' => true
            ];
            
        } catch (\Exception $e) {
            log_message('error', 'PDF extraction failed: ' . $e->getMessage());
            return [
                'raw_text' => '',
                'clean_text' => '',
                'redacted_text' => '',
                'metadata' => [],
                'success' => false,
                'error' => $e->getMessage()
            ];
        }
    }
    
    /**
     * Extract text from Word documents
     */
    private function extractFromWord($filePath)
    {
        try {
            // Check if phpword is installed
            if (class_exists('PhpOffice\PhpWord\IOFactory')) {
                $phpWord = \PhpOffice\PhpWord\IOFactory::load($filePath);
                $text = '';
                
                foreach ($phpWord->getSections() as $section) {
                    foreach ($section->getElements() as $element) {
                        if (method_exists($element, 'getText')) {
                            $text .= $element->getText() . "\n";
                        }
                    }
                }
                
                return $text;
            }
            
            // Fallback: try using shell command (requires antiword or catdoc)
            if (strtolower(pathinfo($filePath, PATHINFO_EXTENSION)) === 'doc') {
                if (function_exists('shell_exec')) {
                    $text = shell_exec("antiword \"$filePath\" 2>/dev/null");
                    if ($text) return $text;
                    
                    $text = shell_exec("catdoc \"$filePath\" 2>/dev/null");
                    if ($text) return $text;
                }
            }
            
            // For DOCX, we can try reading the XML
            if (strtolower(pathinfo($filePath, PATHINFO_EXTENSION)) === 'docx') {
                $zip = new \ZipArchive();
                if ($zip->open($filePath) === true) {
                    $text = '';
                    if (($index = $zip->locateName("word/document.xml")) !== false) {
                        $xml = $zip->getFromIndex($index);
                        $text = strip_tags($xml);
                        $text = preg_replace('/<[^>]+>/', ' ', $text);
                        $text = preg_replace('/\s+/', ' ', $text);
                    }
                    $zip->close();
                    return $text;
                }
            }
            
            return '';
            
        } catch (\Exception $e) {
            log_message('error', 'Word extraction failed: ' . $e->getMessage());
            return '';
        }
    }
    
    /**
     * Extract text from images using OCR
     */
    private function extractFromImage($filePath)
    {
        try {
            if ($this->config->ocrEngine === 'tesseract') {
                // Using Tesseract OCR
                if (class_exists('thiagoalessio\TesseractOCR\TesseractOCR')) {
                    $tesseract = new \thiagoalessio\TesseractOCR\TesseractOCR($filePath);
                    
                    // Set language if configured
                    if (isset($this->config->ocrLanguage)) {
                        $tesseract->lang($this->config->ocrLanguage);
                    }
                    
                    return $tesseract->run();
                }
                
                // Fallback to system command
                if (function_exists('shell_exec')) {
                    $command = "tesseract \"$filePath\" stdout 2>/dev/null";
                    $text = shell_exec($command);
                    return $text ? trim($text) : '';
                }
            }
            
            // Google Vision API (requires setup)
            if ($this->config->ocrEngine === 'google_vision') {
                return $this->extractFromGoogleVision($filePath);
            }
            
            return '';
            
        } catch (\Exception $e) {
            log_message('error', 'Image OCR failed: ' . $e->getMessage());
            return '';
        }
    }
    
    /**
     * Extract text using Google Vision API
     */
    private function extractFromGoogleVision($filePath)
    {
        // This requires Google Cloud Vision API setup
        // You need to install google/cloud-vision package
        
        try {
            if (!class_exists('Google\Cloud\Vision\V1\ImageAnnotatorClient')) {
                throw new \Exception('Google Cloud Vision client not installed');
            }
            
            // This is a placeholder - actual implementation requires API key and setup
            // $imageAnnotator = new \Google\Cloud\Vision\V1\ImageAnnotatorClient();
            // $image = file_get_contents($filePath);
            // $response = $imageAnnotator->textDetection($image);
            // $texts = $response->getTextAnnotations();
            // $text = $texts ? $texts[0]->getDescription() : '';
            
            return ''; // Placeholder
            
        } catch (\Exception $e) {
            log_message('error', 'Google Vision OCR failed: ' . $e->getMessage());
            return '';
        }
    }
    
    /**
     * Validate file type
     */
    private function validateFileType($file)
    {
        $ext = strtolower($file->getClientExtension());
        $mime = $file->getClientMimeType();
        
        return in_array($ext, $this->config->allowedTypes);
    }
    
    /**
     * Apply watermark to document
     */
    public function applyWatermark($filePath, $watermarkText = null)
    {
        if (!$this->config->watermarkEnabled) {
            return $filePath;
        }
        
        $watermarkText = $watermarkText ?? $this->config->watermarkText;
        $ext = strtolower(pathinfo($filePath, PATHINFO_EXTENSION));
        
        if (in_array($ext, ['jpg', 'jpeg', 'png'])) {
            return $this->watermarkImage($filePath, $watermarkText);
        } elseif ($ext === 'pdf') {
            return $this->watermarkPDF($filePath, $watermarkText);
        }
        
        return $filePath;
    }
    
    /**
     * Apply watermark to image
     */
    private function watermarkImage($filePath, $watermarkText)
    {
        try {
            $watermarkedPath = $filePath . '.watermarked';
            
            $image = \Config\Services::image()
                ->withFile($filePath)
                ->text($watermarkText, [
                    'color' => '#ffffff',
                    'opacity' => 0.3,
                    'withShadow' => false,
                    'hAlign' => 'center',
                    'vAlign' => 'middle',
                    'fontSize' => 50,
                    'fontPath' => FCPATH . 'assets/fonts/arial.ttf' // You need to provide a font file
                ])
                ->save($watermarkedPath);
            
            return $watermarkedPath;
            
        } catch (\Exception $e) {
            log_message('error', 'Image watermark failed: ' . $e->getMessage());
            return $filePath;
        }
    }
    
    /**
     * Apply watermark to PDF
     */
    private function watermarkPDF($filePath, $watermarkText)
    {
        // PDF watermarking requires additional libraries like TCPDF or FPDI
        // This is a placeholder implementation
        
        try {
            // Check if FPDI is available
            if (class_exists('setasign\Fpdi\Fpdi')) {
                // Implementation would go here
                // Requires: composer require setasign/fpdi
            }
            
            return $filePath;
            
        } catch (\Exception $e) {
            log_message('error', 'PDF watermark failed: ' . $e->getMessage());
            return $filePath;
        }
    }
    
    /**
     * Get file information
     */
    public function getFileInfo($filePath)
    {
        if (!file_exists($filePath)) {
            return ['success' => false, 'message' => 'File not found'];
        }
        
        $fileInfo = new File($filePath);
        
        return [
            'success' => true,
            'name' => $fileInfo->getFilename(),
            'path' => $filePath,
            'size' => $fileInfo->getSize(),
            'size_human' => $this->formatFileSize($fileInfo->getSize()),
            'extension' => $fileInfo->getExtension(),
            'mime_type' => $fileInfo->getMimeType(),
            'modified_time' => date('Y-m-d H:i:s', $fileInfo->getMTime()),
            'is_readable' => $fileInfo->isReadable(),
            'is_writable' => $fileInfo->isWritable()
        ];
    }
    
    /**
     * Format file size for display
     */
    public function formatFileSize($bytes)
    {
        if ($bytes == 0) return '0 Bytes';
        
        $k = 1024;
        $sizes = ['Bytes', 'KB', 'MB', 'GB', 'TB'];
        $i = floor(log($bytes) / log($k));
        
        return sprintf("%.2f %s", $bytes / pow($k, $i), $sizes[$i]);
    }
    
    /**
     * Delete uploaded file
     */
    public function deleteFile($filePath)
    {
        try {
            if (file_exists($filePath)) {
                unlink($filePath);
                
                // Also delete thumbnail if exists
                $thumbnail = $this->getThumbnailPath($filePath);
                if ($thumbnail && file_exists($thumbnail)) {
                    unlink($thumbnail);
                }
                
                return ['success' => true, 'message' => 'File deleted successfully'];
            }
            
            return ['success' => false, 'message' => 'File not found'];
            
        } catch (\Exception $e) {
            log_message('error', 'File deletion failed: ' . $e->getMessage());
            return ['success' => false, 'message' => $e->getMessage()];
        }
    }
    
    /**
     * Get thumbnail path for a file
     */
    private function getThumbnailPath($filePath)
    {
        $filename = basename($filePath);
        $directory = dirname($filePath);
        $thumbnailDir = str_replace(
            $this->config->uploadPath,
            $this->config->thumbnailPath,
            $directory
        );
        
        $thumbnailPath = $thumbnailDir . '/thumb_' . $filename;
        
        return file_exists($thumbnailPath) ? $thumbnailPath : null;
    }
    
    /**
     * Check if file is a valid document
     */
    public function isValidDocument($filePath)
    {
        if (!file_exists($filePath)) {
            return false;
        }
        
        $ext = strtolower(pathinfo($filePath, PATHINFO_EXTENSION));
        return in_array($ext, $this->config->allowedTypes);
    }
    
    /**
     * Get allowed file extensions
     */
    public function getAllowedExtensions()
    {
        return $this->config->allowedTypes;
    }
    
    /**
     * Get maximum file size
     */
    public function getMaxFileSize()
    {
        return $this->config->maxSize;
    }
    
    /**
     * Get maximum file size in human readable format
     */
    public function getMaxFileSizeHuman()
    {
        return $this->formatFileSize($this->config->maxSize);
    }
}