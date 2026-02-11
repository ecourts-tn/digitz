<?php

namespace App\Commands;

use CodeIgniter\CLI\BaseCommand;

class CheckExpiry extends BaseCommand
{
    protected $group = 'Documents';
    protected $name = 'documents:check-expiry';
    protected $description = 'Check for expired documents and send notifications';
    
    public function run(array $params)
    {
        $model = new DocumentModel();
        
        // Get documents expiring in next 7 days
        $expiringSoon = $model->where('expiry_date >=', date('Y-m-d'))
                              ->where('expiry_date <=', date('Y-m-d', strtotime('+7 days')))
                              ->findAll();
        
        foreach ($expiringSoon as $doc) {
            $this->sendExpiryNotification($doc);
        }
        
        // Archive expired documents
        $expired = $model->where('expiry_date <', date('Y-m-d'))
                         ->where('status', 'active')
                         ->findAll();
        
        foreach ($expired as $doc) {
            $model->update($doc->id, ['status' => 'archived']);
            $this->sendArchivalNotification($doc);
        }
    }
}