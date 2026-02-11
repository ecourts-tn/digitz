<?php

namespace App\Models;

use CodeIgniter\Model;

class DocumentAccessLogModel extends Model
{
    protected $table = 'document_access_logs';
    protected $primaryKey = 'id';
    protected $useAutoIncrement = true;
    
    // protected $returnType = 'App\Entities\DocumentAccessLogEntity';
    protected $returnType = 'object';
    protected $useSoftDeletes = true;
    
    protected $allowedFields = [
        'document_id', 'action', 'ip_address', 'user_agent', 'user_id', 'access_time'
    ];
    
    protected $useTimestamps = true;
    protected $createdField = 'created_at';
    protected $updatedField = 'updated_at';
    protected $deletedField = 'deleted_at';
    
    protected $validationRules = [];
    
    protected $validationMessages = [];
    
    protected $skipValidation = false;
}