<?php

namespace App\Models;

use CodeIgniter\Model;

class DocumentModel extends Model
{
    protected $table = 'documents';
    protected $primaryKey = 'id';
    protected $useAutoIncrement = true;
    
    protected $returnType = 'App\Entities\DocumentEntity';
    protected $useSoftDeletes = true;
    
    protected $allowedFields = [
        'document_number', 'title', 'description', 'category_id',
        'department_id', 'file_name', 'file_path', 'file_size',
        'file_type', 'uploaded_by', 'expiry_date', 'status',
        'access_level', 'version', 'parent_document_id', 'tags', 'metadata'
    ];
    
    protected $useTimestamps = true;
    protected $createdField = 'upload_date';
    protected $updatedField = 'updated_at';
    protected $deletedField = 'deleted_at';
    
    protected $validationRules = [
        'title' => 'required|min_length[3]|max_length[255]',
        'document_number' => 'required|is_unique[documents.document_number,id,{id}]',
        'category_id' => 'required|numeric',
        'access_level' => 'required|in_list[public,department,confidential]'
    ];
    
    protected $validationMessages = [
        'document_number' => [
            'is_unique' => 'This document number already exists.'
        ]
    ];
    

    public function search($keywords = null, $filters = [], $limit = null, $offset = null){
        // Use $this->db->table() instead of $this->builder() to get proper return type
        $builder = $this->db->table($this->table);
        
        // Apply search
        $this->applySearch($builder, $keywords);

        // Apply filters
        $this->applyFilters($builder, $filters);
        
        // Apply ordering
        $builder->orderBy('upload_date', 'DESC');
        
        // Apply pagination if specified
        if ($limit !== null) {
            $builder->limit($limit, $offset);
        }
        
        // Get results as array first
        $results = $builder->get()->getResultArray();
        
        // Convert to DocumentEntity objects
        $entities = [];
        foreach ($results as $row) {
            $entities[] = $this->createEntity($row);
        }
        
        return $entities;
    }


    private function createEntity(array $data){
        $entity = new \App\Entities\DocumentEntity($data);
        
        // Set custom properties if they exist
        if (isset($data['category_name'])) {
            $entity->category_name = $data['category_name'];
        }
        if (isset($data['department_name'])) {
            $entity->department_name = $data['department_name'];
        }
        if (isset($data['uploaded_by_name'])) {
            $entity->uploaded_by_name = $data['uploaded_by_name'];
        }
        
        return $entity;
    }

    /**
     * Get total count for search results
     */
    public function getSearchCount($keywords = null, $filters = []){
        $builder = $this->builder();
        
        // Apply search
        $this->applySearch($builder, $keywords);
        
        // Apply filters
        $this->applyFilters($builder, $filters);
        
        // Apply access control
        $this->applyAccessControl($builder);
        
        return $builder->countAllResults();
    }
    
    /**
     * Apply search conditions
     */
    private function applySearch(&$builder, $keywords){
        if (empty($keywords)) {
            return;
        }
        $db = \Config\Database::connect();
        $escaped = $db->escapeLikeString($keywords);
            $builder->groupStart()
                ->like('title', $keywords, 'both', null, true)          // ILIKE
                ->orLike('description', $keywords, 'both', null, true)
                ->orLike('document_number', $keywords, 'both', null, true)
                ->orLike('tags', $keywords, 'both', null, true)
                ->orWhere(
                "metadata::text ILIKE '%{$escaped}%'",
                null,
                false
            )
            ->groupEnd();
    }
    
    /**
     * Apply filters
     */
    private function applyFilters(&$builder, $filters){
        foreach ($filters as $field => $value) {
            if (!empty($value) || $value === '0') {
                if (strpos($field, ' ') !== false) {
                    // Handle operators like 'upload_date >='
                    list($field, $operator) = explode(' ', $field);
                    if (in_array($operator, ['=', '!=', '<', '<=', '>', '>='])) {
                        $builder->where("$field $operator", $value);
                    }
                } else {
                    $builder->where($field, $value);
                }
            }
        }
        
        // Additional filters
        if (isset($filters['status']) && $filters['status'] !== '') {
            $builder->where('status', $filters['status']);
        }
        
        if (isset($filters['access_level']) && $filters['access_level'] !== '') {
            $builder->where('access_level', $filters['access_level']);
        }
    }
    
    /**
     * Apply access control based on user role
     */
    private function applyAccessControl(&$builder){
        $user = null; //service('auth')->user();
        
        if (!$user) {
            // If no user, only show public documents
            $builder->where('access_level', 'public');
            return;
        }
        
        if ($user->isAdmin()) {
            // Admin can see all documents
            return;
        }
        
        // Regular users - apply access control
        $builder->groupStart()
               ->where('access_level', 'public')
               ->orGroupStart()
               ->where('access_level', 'department')
               ->where('department_id', $user->department_id)
               ->groupEnd()
               ->orGroupStart()
               ->where('access_level', 'confidential')
               ->whereIn('id', function($builder) use ($user) {
                   // Check if user has permission to view confidential docs
                   return $builder->select('document_id')
                                ->from('document_access')
                                ->where('user_id', $user->id);
               })
               ->groupEnd()
               ->groupEnd();
    }
    
    /**
     * Alternative method: Get search results with pagination in one query
     */
    public function searchWithPagination($keywords = null, $filters = [], $perPage = 20, $page = 1){
        // Clone the builder to get count without affecting main query
        $countBuilder = clone $this->builder();
        
        // Apply conditions to count builder
        $this->applySearch($countBuilder, $keywords);
        $this->applyFilters($countBuilder, $filters);
        $this->applyAccessControl($countBuilder);
        
        $total = $countBuilder->countAllResults();
        
        // Now get the actual results
        $builder = $this->builder();
        $this->applySearch($builder, $keywords);
        $this->applyFilters($builder, $filters);
        $this->applyAccessControl($builder);
        
        $offset = ($page - 1) * $perPage;
        $results = $builder->orderBy('upload_date', 'DESC')
                          ->limit($perPage, $offset)
                          ->get()
                          ->getResult();
        
        return [
            'results' => $results,
            'total' => $total,
            'perPage' => $perPage,
            'currentPage' => $page,
            'totalPages' => ceil($total / $perPage)
        ];
    }
    
    /**
     * Enhanced search with multiple options
     */
    public function advancedSearch($params){
        $builder = $this->builder();
        
        // Keyword search
        if (!empty($params['keywords'])) {
            $keywords = $params['keywords'];
            $builder->groupStart()
                   ->like('title', $keywords)
                   ->orLike('description', $keywords)
                   ->orLike('document_number', $keywords)
                   ->orLike('tags', $keywords)
                   ->orLike('file_name', $keywords)
                   ->groupEnd();
        }
        
        // Date range
        if (!empty($params['date_from'])) {
            $builder->where('upload_date >=', $params['date_from'] . ' 00:00:00');
        }
        if (!empty($params['date_to'])) {
            $builder->where('upload_date <=', $params['date_to'] . ' 23:59:59');
        }
        
        // File type filter
        if (!empty($params['file_type'])) {
            $builder->where('file_type', $params['file_type']);
        }
        
        // Multiple categories
        if (!empty($params['categories'])) {
            if (is_array($params['categories'])) {
                $builder->whereIn('category_id', $params['categories']);
            } else {
                $builder->where('category_id', $params['categories']);
            }
        }
        
        // Status filter
        if (!empty($params['status'])) {
            $builder->where('status', $params['status']);
        }
        
        // Uploaded by
        if (!empty($params['uploaded_by'])) {
            $builder->where('uploaded_by', $params['uploaded_by']);
        }
        
        // Apply access control
        $this->applyAccessControl($builder);
        
        // Ordering
        $orderBy = $params['order_by'] ?? 'upload_date';
        $orderDir = $params['order_dir'] ?? 'DESC';
        $builder->orderBy($orderBy, $orderDir);
        
        return $builder;
    }

    
    public function getDocumentWithRelations($id){
        return $this->select('documents.*, 
                            categories.name as category_name,
                            departments.name as department_name,
                            users.username as uploaded_by_name')
                   ->join('document_categories categories', 'categories.id = documents.category_id', 'left')
                   ->join('departments', 'departments.id = documents.department_id', 'left')
                   ->join('users', 'users.id = documents.uploaded_by', 'left')
                   ->where('documents.id', $id)
                   ->first();
    }
    
    public function getDocumentStatistics(){

        $data = [];
        
        // Total documents
        $data['total'] = $this->countAllResults();
        
        // Documents by category
        $data['by_category'] = $this->select('categories.name, COUNT(*) as count')
                                   ->join('document_categories categories', 'categories.id = documents.category_id')
                                   ->groupBy('category_id')
                                   ->get()
                                   ->getResultArray();
        
        // Documents by department
        $data['by_department'] = $this->select('departments.name, COUNT(*) as count')
                                     ->join('departments', 'departments.id = documents.department_id')
                                     ->groupBy('department_id')
                                     ->get()
                                     ->getResultArray();
        
        // Recent uploads
        $data['recent'] = $this->orderBy('upload_date', 'DESC')
                              ->limit(10)
                              ->findAll();
        return $data;
    }
}