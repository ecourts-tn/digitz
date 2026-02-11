<?php
class ReportController extends BaseController
{
    public function documentReport()
    {
        $model = new DocumentModel();
        
        $data = [
            'total_documents' => $model->countAll(),
            'documents_by_month' => $this->getMonthlyStats(),
            'popular_categories' => $this->getCategoryStats(),
            'user_activity' => $this->getUserActivity(),
            'storage_usage' => $this->getStorageUsage()
        ];
        
        // Export options
        if ($this->request->getGet('export') === 'pdf') {
            return $this->exportPDF($data);
        } elseif ($this->request->getGet('export') === 'excel') {
            return $this->exportExcel($data);
        }
        
        return view('reports/documents', $data);
    }
}