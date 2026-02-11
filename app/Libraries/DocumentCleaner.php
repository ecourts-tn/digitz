<?php

namespace App\Libraries;

class DocumentCleaner
{
    /**
     * Clean extracted text from any document
     */
    public function cleanText($text)
    {
        if (empty($text)) {
            return '';
        }
        
        // Apply cleaning steps in sequence
        $text = $this->removeExcessiveWhitespace($text);
        $text = $this->removeControlCharacters($text);
        $text = $this->fixEncoding($text);
        $text = $this->removeInvalidCharacters($text);
        $text = $this->normalizeLineEndings($text);
        $text = $this->removePageHeadersFooters($text);
        $text = $this->removePageNumbers($text);
        $text = $this->removeRedundantSpaces($text);
        $text = $this->normalizeQuotes($text);
        $text = $this->normalizeDashes($text);
        $text = $this->removeNonPrintable($text);
        $text = $this->normalizeSpacing($text);
        $text = $this->fixCommonOCRProblems($text);
        $text = $this->removeCommonNoise($text);
        $text = $this->normalizeCase($text);
        $text = $this->trimText($text);
        
        return $text;
    }
    
    /**
     * Remove excessive whitespace
     */
    public function removeExcessiveWhitespace($text)
    {
        // Replace multiple spaces with single space
        $text = preg_replace('/[ \t]+/', ' ', $text);
        
        // Replace multiple newlines with max 2 newlines
        $text = preg_replace('/\n{3,}/', "\n\n", $text);
        
        // Remove leading/trailing whitespace on each line
        $text = preg_replace('/^[ \t]+|[ \t]+$/m', '', $text);
        
        return $text;
    }
    
    /**
     * Remove control characters
     */
    public function removeControlCharacters($text)
    {
        // Remove all control characters except newline, tab, and carriage return
        $text = preg_replace('/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/u', '', $text);
        
        return $text;
    }
    
    /**
     * Fix character encoding issues
     */
    public function fixEncoding($text)
    {
        // Convert to UTF-8 if not already
        if (!mb_check_encoding($text, 'UTF-8')) {
            $text = mb_convert_encoding($text, 'UTF-8', mb_detect_encoding($text));
        }
        
        // Remove UTF-8 BOM if present
        $text = str_replace("\xEF\xBB\xBF", '', $text);
        
        // Fix common encoding issues
        $text = str_replace(
            ['â€œ', 'â€', 'â€˜', 'â€™', 'â€”', 'â€“', 'â€¢', 'Â'],
            ['"', '"', "'", "'", '—', '–', '•', ''],
            $text
        );
        
        return $text;
    }
    
    /**
     * Remove invalid characters
     */
    public function removeInvalidCharacters($text)
    {
        // Remove non-printable Unicode characters
        $text = preg_replace('/[^\p{L}\p{N}\p{P}\p{Z}\p{S}\r\n]/u', ' ', $text);
        
        // Remove invalid Unicode sequences
        $text = preg_replace('/\p{C}/u', '', $text);
        
        return $text;
    }
    
    /**
     * Normalize line endings
     */
    public function normalizeLineEndings($text)
    {
        // Convert Windows (\r\n) and old Mac (\r) line endings to Unix (\n)
        $text = str_replace(["\r\n", "\r"], "\n", $text);
        
        return $text;
    }
    
    /**
     * Remove page headers and footers (court document specific)
     */
    public function removePageHeadersFooters($text)
    {
        // Common court document patterns
        $patterns = [
            // Page numbers in various formats
            '/Page\s+\d+\s+of\s+\d+/i',
            '/-\s*\d+\s*-/',
            '/\b\d+\s*\/\s*\d+\b/',
            
            // Court headers
            '/IN THE (?:HIGH|SUPREME|DISTRICT) COURT OF .+/i',
            '/BEFORE THE HON\'BLE .+/i',
            '/Case No\.?:?.+/',
            
            // Date stamps
            '/\d{1,2}\/\d{1,2}\/\d{4}.*\d{1,2}:\d{2}/',
            
            // Confidential markings
            '/CONFIDENTIAL|SECRET|RESTRICTED/i',
            
            // Document control numbers
            '/DOC ID:.+/i',
            '/File No:.+/i',
            
            // PDF metadata artifacts
            '/www\.\w+\.\w+/i', // URLs
            '/\b\d{10,}\b/', // Long numbers (likely artifact)
        ];
        
        foreach ($patterns as $pattern) {
            $text = preg_replace($pattern, '', $text);
        }
        
        // Remove lines that are too short (likely headers/footers)
        $lines = explode("\n", $text);
        $cleanLines = [];
        
        foreach ($lines as $line) {
            $trimmed = trim($line);
            // Keep lines that are more than 2 characters and not just special chars
            if (strlen($trimmed) > 2 && !preg_match('/^[^\w]{3,}$/u', $trimmed)) {
                $cleanLines[] = $line;
            }
        }
        
        return implode("\n", $cleanLines);
    }
    
    /**
     * Remove page numbers
     */
    public function removePageNumbers($text)
    {
        // Remove standalone page numbers
        $text = preg_replace('/^\s*\d+\s*$/m', '', $text);
        
        // Remove page numbers at beginning/end of lines
        $text = preg_replace('/^\d+\s+/m', '', $text);
        $text = preg_replace('/\s+\d+$/m', '', $text);
        
        return $text;
    }
    
    /**
     * Remove redundant spaces around punctuation
     */
    public function removeRedundantSpaces($text)
    {
        // Remove spaces before punctuation
        $text = preg_replace('/\s+([.,;:!?])/', '$1', $text);
        
        // Remove spaces after opening brackets
        $text = preg_replace('/([\[({])\s+/', '$1', $text);
        
        // Remove spaces before closing brackets
        $text = preg_replace('/\s+([\])}])/', '$1', $text);
        
        // Fix spaces in abbreviations
        $text = preg_replace('/([A-Z])\.\s+([A-Z])\./', '$1.$2.', $text);
        
        return $text;
    }
    
    /**
     * Normalize quotes
     */
    public function normalizeQuotes($text)
    {
        // Convert smart quotes to straight quotes
        $text = str_replace(
            ['"', "'", '""', "''", '«', '»', '„', '“', '‟', '‹', '›', '〝', '〞', '〟'],
            ['"', "'", '"', "'", '"', '"', '"', '"', '"', "'", "'", '"', '"', '"'],
            $text
        );
        
        return $text;
    }
    
    /**
     * Normalize dashes
     */
    public function normalizeDashes($text)
    {
        // Convert various dash types to standard hyphen
        $text = str_replace(
            ['–', '—', '―', '‒'],
            ['-', '-', '-', '-'],
            $text
        );
        
        // Ensure spaces around dashes for readability
        $text = preg_replace('/(\w)-(\w)/', '$1 - $2', $text);
        
        return $text;
    }
    
    /**
     * Remove non-printable characters
     */
    public function removeNonPrintable($text)
    {
        // Remove characters that are not printable ASCII (with some Unicode exceptions)
        $text = preg_replace('/[^\x20-\x7E\x{0A}\x{0D}\x{2013}\x{2014}\x{2018}\x{2019}\x{201C}\x{201D}]/u', ' ', $text);
        
        return $text;
    }
    
    /**
     * Normalize spacing
     */
    public function normalizeSpacing($text)
    {
        // Ensure single space after periods (except in decimals and initials)
        $text = preg_replace('/([a-z])\.([A-Z])/', '$1. $2', $text);
        
        // Ensure space after commas
        $text = preg_replace('/,(\S)/', ', $1', $text);
        
        // Fix multiple spaces to single space
        $text = preg_replace('/\s{2,}/', ' ', $text);
        
        return $text;
    }
    
    /**
     * Fix common OCR problems
     */
    public function fixCommonOCRProblems($text)
    {
        $replacements = [
            // Common OCR misreads
            '|' => 'I',
            'l' => 'I', // lowercase L to uppercase I
            '0' => 'O', // zero to letter O
            '5' => 'S',
            '8' => 'B',
            '1' => 'I',
            
            // Common word corrections
            'rn' => 'm',
            'vv' => 'w',
            'cl' => 'd',
            'ci' => 'd',
            
            // Legal document specific
            'petiton' => 'petition',
            'respondant' => 'respondent',
            'appellant' => 'appellant',
            'respondent' => 'respondent',
            'honourable' => 'honourable',
            'judgement' => 'judgment',
            'witnesss' => 'witness',
            'affidavitt' => 'affidavit',
            'affidavits' => 'affidavit',
            
            // Court names
            'hight' => 'high',
            'supreme' => 'supreme',
            'district' => 'district',
            'session' => 'session',
        ];
        
        foreach ($replacements as $wrong => $correct) {
            $text = str_ireplace($wrong, $correct, $text);
        }
        
        return $text;
    }
    
    /**
     * Remove common noise from documents
     */
    public function removeCommonNoise($text)
    {
        // Remove email addresses
        $text = preg_replace('/\S+@\S+\.\S+/', '', $text);
        
        // Remove phone numbers
        $text = preg_replace('/\b\d{3}[-.]?\d{3}[-.]?\d{4}\b/', '', $text);
        
        // Remove URLs
        $text = preg_replace('/https?:\/\/\S+/', '', $text);
        
        // Remove long strings of special characters
        $text = preg_replace('/[^\w\s]{5,}/', '', $text);
        
        // Remove single character lines
        $text = preg_replace('/^\s*.\s*$/m', '', $text);
        
        // Remove lines with only numbers
        $text = preg_replace('/^\s*\d+\s*$/m', '', $text);
        
        return $text;
    }
    
    /**
     * Normalize text case (for legal documents)
     */
    public function normalizeCase($text)
    {
        // Convert to uppercase for section headers
        $lines = explode("\n", $text);
        $result = [];
        
        foreach ($lines as $line) {
            $trimmed = trim($line);
            
            // Check if line looks like a section header
            if (preg_match('/^(SECTION|ARTICLE|CLAUSE|RULE|CHAPTER)\s+\w+/i', $trimmed)) {
                $result[] = strtoupper($trimmed);
            } 
            // Check if line looks like a document title
            elseif (preg_match('/^[A-Z][A-Z\s]{10,}$/', $trimmed)) {
                $result[] = $trimmed;
            }
            // Normal sentence case for regular text
            else {
                $result[] = $this->sentenceCase($trimmed);
            }
        }
        
        return implode("\n", $result);
    }
    
    /**
     * Convert text to proper sentence case
     */
    private function sentenceCase($text)
    {
        // Split into sentences
        $sentences = preg_split('/([.?!]+\s*)/', $text, -1, PREG_SPLIT_DELIM_CAPTURE);
        
        $result = '';
        for ($i = 0; $i < count($sentences); $i += 2) {
            $sentence = $sentences[$i];
            $delimiter = $sentences[$i + 1] ?? '';
            
            // Capitalize first letter of sentence
            $sentence = ucfirst(mb_strtolower($sentence));
            
            // Preserve proper nouns and acronyms
            $sentence = preg_replace_callback(
                '/\b([A-Z]{2,})\b/',
                function($matches) {
                    return strtoupper($matches[1]);
                },
                $sentence
            );
            
            $result .= $sentence . $delimiter;
        }
        
        return $result;
    }
    
    /**
     * Trim and finalize text
     */
    public function trimText($text)
    {
        $text = trim($text);
        
        // Remove empty lines at start and end
        $text = preg_replace('/^\s*\n+/', '', $text);
        $text = preg_replace('/\n+\s*$/', '', $text);
        
        // Ensure text ends with proper punctuation
        if (!preg_match('/[.!?]$/', $text)) {
            $text .= '.';
        }
        
        return $text;
    }
    
    /**
     * Extract key information from court documents
     */
    public function extractCourtDocumentInfo($text)
    {
        $info = [
            'case_number' => '',
            'parties' => [],
            'judge' => '',
            'date' => '',
            'court' => '',
            'sections' => [],
            'keywords' => []
        ];
        
        // Extract case number
        if (preg_match('/(Case|Cr\.?|Civil|Crl\.?|O\.?S\.?)\s*(No\.?|N\.?)\s*[:\.]?\s*([A-Za-z0-9\/\-\. ]+)/i', $text, $matches)) {
            $info['case_number'] = trim($matches[3]);
        }
        
        // Extract parties (Petitioner vs Respondent)
        if (preg_match('/(Petitioner|Appellant|Complainant)[\s\S]*?(Respondent|Accused|Defendant)/i', $text, $matches)) {
            $info['parties'] = [$matches[1], $matches[2]];
        }
        
        // Extract judge name
        if (preg_match('/HON\'?BLE\s+([A-Z\.\s]+)(?:,? J\.?)/i', $text, $matches)) {
            $info['judge'] = trim($matches[1]);
        }
        
        // Extract date
        if (preg_match('/(\d{1,2}\/\d{1,2}\/\d{4}|\d{1,2}-\w{3,9}-\d{4})/', $text, $matches)) {
            $info['date'] = $matches[1];
        }
        
        // Extract court name
        if (preg_match('/IN THE (?:HIGH|SUPREME|DISTRICT|SESSION) COURT OF ([A-Z\s]+)/i', $text, $matches)) {
            $info['court'] = trim($matches[1]);
        }
        
        // Extract legal sections
        if (preg_match_all('/(Section|Article|Rule)\s+(\d+[A-Z]?)\s+of\s+([A-Za-z ]+)/i', $text, $matches)) {
            for ($i = 0; $i < count($matches[0]); $i++) {
                $info['sections'][] = [
                    'type' => $matches[1][$i],
                    'number' => $matches[2][$i],
                    'act' => $matches[3][$i]
                ];
            }
        }
        
        // Extract keywords (common legal terms)
        $legalTerms = [
            'injunction', 'stay', 'appeal', 'revision', 'bail', 'anticipatory',
            'summons', 'warrant', 'affidavit', 'deposition', 'testimony',
            'evidence', 'exhibit', 'witness', 'hearing', 'trial', 'judgment',
            'decree', 'order', 'petition', 'application', 'plaint', 'written statement'
        ];
        
        foreach ($legalTerms as $term) {
            if (stripos($text, $term) !== false) {
                $info['keywords'][] = $term;
            }
        }
        
        return $info;
    }
    
    /**
     * Extract structured metadata from document
     */
    public function extractMetadata($text)
    {
        $metadata = [
            'word_count' => str_word_count($text),
            'line_count' => substr_count($text, "\n") + 1,
            'paragraph_count' => count(preg_split('/\n\s*\n/', $text)),
            'avg_sentence_length' => 0,
            'readability_score' => 0,
            'contains_tables' => false,
            'contains_signatures' => false,
            'document_type' => $this->detectDocumentType($text)
        ];
        
        // Calculate average sentence length
        $sentences = preg_split('/[.!?]+/', $text);
        $sentenceCount = count(array_filter($sentences));
        if ($sentenceCount > 0) {
            $totalWords = 0;
            foreach ($sentences as $sentence) {
                $totalWords += str_word_count($sentence);
            }
            $metadata['avg_sentence_length'] = round($totalWords / $sentenceCount, 2);
        }
        
        // Check for tables (lines with multiple spaces or tabs in a row)
        if (preg_match('/\s{5,}/', $text)) {
            $metadata['contains_tables'] = true;
        }
        
        // Check for signatures
        if (preg_match('/(Sd\/-|Signature|Signed|Yours (?:faithfully|sincerely))/i', $text)) {
            $metadata['contains_signatures'] = true;
        }
        
        // Calculate basic readability (Flesch-Kincaid approximate)
        $metadata['readability_score'] = $this->calculateReadability($text);
        
        return $metadata;
    }
    
    /**
     * Detect document type based on content
     */
    private function detectDocumentType($text)
    {
        $text = strtolower($text);
        
        if (strpos($text, 'in the court') !== false) {
            if (strpos($text, 'petition') !== false) {
                return 'petition';
            } elseif (strpos($text, 'judgment') !== false) {
                return 'judgment';
            } elseif (strpos($text, 'order') !== false) {
                return 'court_order';
            }
            return 'court_document';
        }
        
        if (strpos($text, 'government of') !== false || strpos($text, 'memorandum') !== false) {
            return 'government_order';
        }
        
        if (strpos($text, 'invoice') !== false || strpos($text, 'bill') !== false) {
            return 'invoice';
        }
        
        if (strpos($text, 'contract') !== false || strpos($text, 'agreement') !== false) {
            return 'contract';
        }
        
        if (strpos($text, 'affidavit') !== false) {
            return 'affidavit';
        }
        
        return 'general_document';
    }
    
    /**
     * Calculate approximate readability score
     */
    private function calculateReadability($text)
    {
        $words = str_word_count($text);
        $sentences = preg_split('/[.!?]+/', $text);
        $sentenceCount = count(array_filter($sentences));
        
        if ($words == 0 || $sentenceCount == 0) {
            return 0;
        }
        
        // Simple Flesch Reading Ease approximation
        $wordsPerSentence = $words / $sentenceCount;
        $syllables = $this->countSyllables($text);
        $syllablesPerWord = $syllables / $words;
        
        $score = 206.835 - (1.015 * $wordsPerSentence) - (84.6 * $syllablesPerWord);
        
        return max(0, min(100, round($score)));
    }
    
    /**
     * Count syllables in text (approximate)
     */
    private function countSyllables($text)
    {
        $text = strtolower($text);
        $text = preg_replace('/[^a-z ]/', '', $text);
        $words = explode(' ', $text);
        
        $syllableCount = 0;
        foreach ($words as $word) {
            if (empty($word)) continue;
            
            // Simple syllable counting rules
            $count = 0;
            $vowels = 'aeiouy';
            $word = preg_replace('/[^a-z]/', '', $word);
            
            if (strlen($word) == 0) continue;
            
            $prevChar = '';
            for ($i = 0; $i < strlen($word); $i++) {
                $char = $word[$i];
                if (strpos($vowels, $char) !== false) {
                    if ($i == 0 || strpos($vowels, $prevChar) === false) {
                        $count++;
                    }
                }
                $prevChar = $char;
            }
            
            // Adjust for silent 'e'
            if (substr($word, -1) == 'e') {
                $count--;
            }
            
            // Word must have at least one syllable
            if ($count == 0) $count = 1;
            
            $syllableCount += $count;
        }
        
        return $syllableCount;
    }
    
    /**
     * Remove sensitive information (PII)
     */
    public function redactSensitiveInfo($text)
    {
        // Redact Aadhaar numbers
        $text = preg_replace('/\b\d{4}\s?\d{4}\s?\d{4}\b/', '[AADHAAR_REDACTED]', $text);
        
        // Redact PAN numbers
        $text = preg_replace('/[A-Z]{5}[0-9]{4}[A-Z]{1}/', '[PAN_REDACTED]', $text);
        
        // Redact bank account numbers
        $text = preg_replace('/\b\d{9,18}\b/', '[ACCOUNT_REDACTED]', $text);
        
        // Redact credit card numbers
        $text = preg_replace('/\b\d{4}[\s-]?\d{4}[\s-]?\d{4}[\s-]?\d{4}\b/', '[CARD_REDACTED]', $text);
        
        // Redact phone numbers
        $text = preg_replace('/\b\d{10}\b/', '[PHONE_REDACTED]', $text);
        
        // Redact email addresses
        $text = preg_replace('/\S+@\S+\.\S+/', '[EMAIL_REDACTED]', $text);
        
        return $text;
    }
}