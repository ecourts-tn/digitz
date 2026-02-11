<?php

namespace App\Entities;

use CodeIgniter\Entity\Entity;

class DocumentEntity extends Entity
{
    protected $attributes = [
        'id' => null,
        'document_number' => null,
        'title' => null,
        'description' => null,
        'category_id' => null,
        'department_id' => null,
        'file_name' => null,
        'file_path' => null,
        'file_size' => null,
        'file_type' => null,
        'uploaded_by' => null,
        'upload_date' => null,
        'expiry_date' => null,
        'status' => 'active',
        'access_level' => 'department',
        'version' => 1,
        'parent_document_id' => null,
        'tags' => null,
        'metadata' => null
    ];
    
    protected $datamap = [];
    protected $dates = ['upload_date', 'expiry_date', 'created_at', 'updated_at', 'deleted_at'];
    protected $casts = [
        'id' => 'integer',
        'category_id' => 'integer',
        'department_id' => 'integer',
        'file_size' => 'integer',
        'version' => 'integer',
        'parent_document_id' => 'integer',
        'metadata' => 'json-array'
    ];
    
    // Custom getters and setters
    
    public function getFileSizeHuman()
    {
        $size = $this->attributes['file_size'];
        $units = ['B', 'KB', 'MB', 'GB'];
        $i = 0;
        
        while ($size >= 1024 && $i < count($units) - 1) {
            $size /= 1024;
            $i++;
        }
        
        return round($size, 2) . ' ' . $units[$i];
    }
    
    public function getIcon()
    {
        $icons = [
            'pdf' => 'far fa-file-pdf text-danger',
            'doc' => 'far fa-file-word text-primary',
            'docx' => 'far fa-file-word text-primary',
            'xls' => 'far fa-file-excel text-success',
            'xlsx' => 'far fa-file-excel text-success',
            'ppt' => 'far fa-file-powerpoint text-warning',
            'pptx' => 'far fa-file-powerpoint text-warning',
            'jpg' => 'far fa-file-image text-info',
            'jpeg' => 'far fa-file-image text-info',
            'png' => 'far fa-file-image text-info',
            'txt' => 'far fa-file-alt text-secondary'
        ];
        
        $ext = strtolower(pathinfo($this->attributes['file_name'], PATHINFO_EXTENSION));
        
        return $icons[$ext] ?? 'far fa-file text-secondary';
    }
    
    public function isExpired()
    {
        if (empty($this->attributes['expiry_date'])) {
            return false;
        }
        
        return strtotime($this->attributes['expiry_date']) < time();
    }
}