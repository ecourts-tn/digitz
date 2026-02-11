<?php 

namespace App\Controllers;

use CodeIgniter\Controller;

class CaptchaController extends Controller{

    public function image(){

        $session = session();
        $text = $session->get('captcha_text');

        header('Content-Type: image/png');
        header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');

        $img = imagecreatetruecolor(180, 25);
        $bg  = imagecolorallocate($img, 255, 255, 255);
        imagefilledrectangle($img, 0, 0, 180, 50, $bg);

        // Noise lines
        for ($i = 0; $i < 8; $i++) {
            imageline(
                $img,
                rand(0, 180), rand(0, 50),
                rand(0, 180), rand(0, 50),
                imagecolorallocate($img, rand(100,255), rand(100,255), rand(100,255))
            );
        }

        // Draw characters
        $x = 15;
        foreach (str_split($text) as $char) {
            imagestring(
                $img,
                5,
                $x,
                rand(5, 10),
                $char,
                imagecolorallocate($img, rand(0,100), rand(0,100), rand(0,100))
            );
            $x += 25;
        }

        imagepng($img);
        imagedestroy($img);
        exit;
    }

    public function refresh(){
        
        $session = session();

        $newCaptcha = substr(
            str_shuffle('ABCDEFGHJKLMNPQRSTUVWXYZ23456789'),
            0,
            6
        );

        $session->set('captcha_text', $newCaptcha);

        return $this->response->setJSON([
            'status' => 'ok'
        ]);
    }
}
