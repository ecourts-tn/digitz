<?php

namespace App\Controllers;

class DashboardController extends BaseController
{
    public $helpers = ['html', 'form'];

    public function __construct()
    {
        if (!session()->get('isLoggedIn')) {
            return redirect()->to('/login');
        }
    }

    public function index(){
        
        $data = [
            'title' => 'Dashboard'
        ];
        return view('dashboard', $data);
    }

    public function list($status=null){
        $status = ucfirst($status);
        $user = [
            'id'          => session()->get('userId'),
            'role'        => session()->get('role'),
            'district_id' => session()->get('district_id'),
        ];

        $applications = $this->applicationModel->getApplicationsByStatus($status, $user);
        $data = [
            'applications' => $applications,
            'title' => $status. ' Applications'
        ];
        return view('application/index', $data);
    }
}