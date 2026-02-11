<?php

namespace App\Controllers;

use App\Models\StateModel;
use App\Models\DistrictModel;
use App\Models\EstablishmentModel;
use App\Models\CourtModel;
use App\Models\CategoryModel;

class DropdownController extends BaseController
{
    
    protected $stateModel;
    protected $districtModel;
    protected $establishmentModel;
    protected $courtModel;
    protected $categoryModel;
    public $helpers = ['html', 'text'];


    public function __construct(){
        $this->stateModel = new StateModel();
        $this->districtModel = new DistrictModel();
        $this->establishmentModel = new EstablishmentModel();
        $this->courtModel = new CourtModel();
        $this->categoryModel = new CategoryModel();
    }


    public function getDistricts($state){
        $districts = $this->districtModel->where('state_code_id', $state)->findAll();
        return $this->response->setJSON($districts);
    }

    public function getEstablishments($district){
        $establishments = $this->establishmentModel->where('district', $district)->findAll();
        return $this->response->setJSON($establishments);
    }

    public function getCourts($establishment){
        $courts = $this->courtModel->where('establishment', $establishment)->findAll();
        return $this->response->setJSON($courts);
    }

    public function getCategories($parent = null){
        if($parent){
            $categories = $this->categoryModel->where('parent_id', $parent)->findAll();
        } else {
            $categories = $this->categoryModel->where('parent_id', null)->findAll();
        }
        return $this->response->setJSON($categories);
    }
}

