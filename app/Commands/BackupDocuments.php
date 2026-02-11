<?php
function run()
{
    $backupPath = WRITEPATH . 'backups/documents_' . date('Y-m-d_H-i-s');
    
    // Backup database records
    $model = new DocumentModel();
    $documents = $model->findAll();
    file_put_contents($backupPath . '.json', json_encode($documents));
    
    // Backup files
    $this->backupFiles($backupPath);
    
    // Upload to cloud storage
    $this->uploadToCloud($backupPath);
}