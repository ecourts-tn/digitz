<?php

namespace Config;

use CodeIgniter\Config\BaseConfig;

class DocumentConfig extends BaseConfig{

    public $baseUploadPath = WRITEPATH . 'uploads/';
    
    public $allowedTypes = [
        'pdf', 'doc', 'docx', 'xls', 'xlsx', 
        'ppt', 'pptx', 'txt', 'jpg', 'jpeg', 
        'png', 'gif', 'zip', 'rar'
    ];
    
    public $maxSize = 10485760; // 10MB
    public $maxFiles = 20;
    
    public $thumbnailSize = [300, 300];
    
    public $ocrEnabled = true;
    public $ocrEngine = 'tesseract'; // or 'google_vision'
    
    public $autoIndexing = true;
    public $indexFields = ['title', 'description', 'tags', 'ocr_text'];
    
    public $watermarkEnabled = false;
    public $watermarkText = 'CONFIDENTIAL';
    
    public $backupEnabled = true;
    public $backupSchedule = 'daily';
}