<?php 

namespace App\Services;

use App\Models\SectionModel;
use Config\DocumentConfig;

class CourtDirectoryService
{
    protected $config;
    protected $sectionModel;

    public function __construct()
    {
        $this->config = new DocumentConfig();
        $this->sectionModel = new SectionModel();
    }

    public function createCourtDirectories(int $sectionId): array
    {
        $section = $this->sectionModel->find($sectionId);

        if (!$section) {
            throw new \Exception('Invalid section');
        }

        $basePath = $this->config->baseUploadPath .
            $section->district . '/' .
            $section->establishment . '/' .
            $section->court . '/';

        $paths = [
            'main'       => $basePath,
            'temp'       => $basePath . 'temp/',
            'thumbnails' => $basePath . 'thumbnails/',
        ];

        foreach ($paths as $path) {
            if (!is_dir($path)) {
                mkdir($path, 0775, true);
            }
        }

        return $paths;
    }
}
