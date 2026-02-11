<?php

namespace App\Models;

use CodeIgniter\Model;

class CategoryModel extends Model
{
    protected $table = 'document_categories';
    protected $primaryKey = 'id';
    protected $useAutoIncrement = true;
    
    protected $returnType = 'object';
    protected $useSoftDeletes = true;
    
    protected $allowedFields = ['name', 'slug', 'parent_id', 'description', 'icon', 'color'];
    
    protected $useTimestamps = true;
    protected $createdField = 'created_at';
    protected $updatedField = 'updated_at';
    protected $deletedField = 'deleted_at';
    
    protected $validationRules = [
        'name' => 'required|min_length[3]|max_length[100]',
        'slug' => 'required|alpha_dash|is_unique[document_categories.slug,id,{id}]'
    ];
    
    public function getCategoriesWithCount()
    {
        return $this->select('document_categories.*, COUNT(documents.id) as document_count')
                   ->join('documents', 'documents.category_id = document_categories.id', 'left')
                   ->groupBy('document_categories.id')
                   ->findAll();
    }
    
    public function getNestedCategories()
    {
        $categories = $this->where('parent_id', null)->findAll();
        
        foreach ($categories as &$category) {
            $category->children = $this->where('parent_id', $category->id)->findAll();
        }
        
        return $categories;
    }

    public function getCategories($parent = null){
        if($parent){
            $categories = $this->where('parent_id', $parent)->findAll();
        } else {
            $categories = $this->where('parent_id', null)->findAll();
        }
        return $categories;
    }
}