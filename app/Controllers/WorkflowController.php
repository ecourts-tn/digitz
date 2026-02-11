<?php 
class WorkflowController extends BaseController
{
    public function initiateWorkflow($documentId)
    {
        $workflowSteps = [
            ['step' => 1, 'action' => 'review', 'role' => 'reviewer'],
            ['step' => 2, 'action' => 'approval', 'role' => 'approver'],
            ['step' => 3, 'action' => 'archival', 'role' => 'archivist']
        ];
        
        foreach ($workflowSteps as $step) {
            $workflowModel = new DocumentWorkflowModel();
            $workflowModel->save([
                'document_id' => $documentId,
                'step' => $step['step'],
                'action' => $step['action'],
                'assigned_to' => $this->getUserByRole($step['role']),
                'status' => 'pending',
                'deadline' => date('Y-m-d', strtotime('+3 days'))
            ]);
        }
    }
}