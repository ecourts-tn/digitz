<?php

if (!function_exists('highlightSnippet')) {
    function highlightSnippet($text, $search, $length = 160) {
        if (!$search || stripos($text, $search) === false) {
            return esc(substr($text, 0, $length)) . '...';
        }

        // Position of first match
        $pos = stripos($text, $search);

        // Start exactly from the search word
        $snippet = substr($text, $pos, $length);

        // Highlight search term
        $highlighted = preg_replace(
            '/(' . preg_quote($search, '/') . ')/i',
            '<mark>$1</mark>',
            esc($snippet)
        );

        return $highlighted . '...';
    }
}
