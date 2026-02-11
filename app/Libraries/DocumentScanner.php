<?php 
class DocumentScanner
{
    public function scanAndUpload($scannerId)
    {
        // Connect to scanner
        $scanner = new \Sane\Sane($scannerId);
        
        // Scan document
        $image = $scanner->scan();
        
        // Save scanned image
        $tempPath = WRITEPATH . 'temp/scan_' . time() . '.jpg';
        file_put_contents($tempPath, $image);
        
        // OCR processing
        $text = $this->extractText($tempPath);
        
        // Auto-categorize based on content
        $category = $this->autoCategorize($text);
        
        // Extract metadata
        $metadata = $this->extractMetadata($text);
        
        return [
            'file_path' => $tempPath,
            'text' => $text,
            'category' => $category,
            'metadata' => $metadata
        ];
    }
}