<?php

namespace App\Controllers;

use App\Services\MailService;

use App\Models\UserModel;
use App\Models\PasswordResetTokenModel;
use App\Models\AuthOTPModel;
use App\Models\DistrictModel;

class AuthController extends BaseController
{
    protected $userModel;
    protected $tokenModel;
    protected $districtModel;
    public $helpers = ['html', 'text'];


    public function __construct(){
        $this->userModel = new UserModel();
        $this->districtModel = new DistrictModel();
        $this->tokenModel = new PasswordResetTokenModel();
    }


    private function getRedirectRoute($role){

        switch($role){
            case 'high_court':
                return redirect()->to(route_to('adminDashboard'));
                break;
            case 'district_court':
                return redirect()->to(route_to('districtDashboard'));
                break;
            case 'applicant':
                return redirect()->to(route_to('userDashboard'));
                break;
            default:
                return redirect()->to(route_to('userDashboard'));
                break;
        }
    }


    public function login(){

        if (session()->get('isLoggedIn')) {
            return redirect()->route('dashboard');
        }

        if ($this->request->getMethod(true) === 'POST') {

            $rules = [
                'email'    => 'required|valid_email',
                'password' => 'required',
                'captcha'  => 'required'
            ];

            if (!$this->validate($rules)) {
                return redirect()->back()->withInput()->with('errors', $this->validator->getErrors());
            }

            $inputCaptcha  = strtolower($this->request->getPost('captcha'));
            $storedCaptcha = strtolower(session()->get('captcha_text'));

            if ($inputCaptcha !== $storedCaptcha) {
                return redirect()->back()->withInput()->with('error', 'Invalid CAPTCHA.');
            }
            $email = $this->request->getPost('email');
            $password = $this->request->getPost('password');
            $user = $this->userModel->getUserByEmail($email);

            if ($user && $this->userModel->verifyPassword($password, $user->password)) {

                if (!$user->is_active) {
                    return redirect()->back()->withInput()->with('error', 'Your account is deactivated.');
                }

                session()->remove('captcha_text'); 

                session()->set([
                    'userId'     => $user->id,
                    'email'      => $user->email,
                    'firstName'  => $user->first_name,
                    'lastName'   => $user->last_name,
                    'role'       => $user->role,
                    'district'   => $user->district,
                    'isLoggedIn' => true
                ]);
                return $this->getRedirectRoute($user->role);
            }

            return redirect()->back()->withInput()->with('error', 'Invalid email or password.');
        }

        session()->set('login_captcha', random_string('alnum', 5));

        return view('auth/login');
    }


    public function register(){

        if ($this->request->getMethod(true) === 'POST') {
            $rules = [
                'first_name' => 'required|min_length[2]|max_length[100]',
                'last_name' => 'required|min_length[1]|max_length[100]',
                'email' => 'required|valid_email|is_unique[auth_user.email]',
                'password' => 'required|min_length[6]',
                'password_confirm' => 'required|matches[password]'
            ];

            if (!$this->validate($rules)) {
                return redirect()->back()->withInput()->with('errors', $this->validator->getErrors());
            }

            $inputCaptcha  = strtolower($this->request->getPost('captcha'));
            $storedCaptcha = strtolower(session()->get('captcha_text'));

            if ($inputCaptcha !== $storedCaptcha) {
                return redirect()->back()->withInput()->with('error', 'Invalid CAPTCHA.');
            }
            session()->remove('captcha_text'); 
            $userData = [
                'first_name' => $this->request->getPost('first_name'),
                'last_name' => $this->request->getPost('last_name'),
                'email' => $this->request->getPost('email'),
                'mobile' => $this->request->getPost('mobile'),
                'password' => $this->request->getPost('password'),
                'role'     => 'applicant'
            ];
            if ($this->userModel->createUser($userData)) {
                return redirect()->to('/login')->with('success', 'Registration successful! Please login.');
            } else {
                $errors = $this->userModel->errors();
                return redirect()->back()->withInput()->with('error', 'Registration failed. Please try again.');
            }
        }
        $data = [
            'districts' => $this->districtModel->findAll()
        ];  
        return view('auth/register', $data);
    }


    public function verifyIdentity(){

        $userId     = session()->get('userId');
        $user = $this->userModel->find($userId);

        if ($this->request->getMethod(true) === 'POST') {

            $otpEmail   = $this->request->getPost('otp_email');
            $otpMobile  = $this->request->getPost('otp_mobile');
    
            $storedOtpMobile = $this->otpModel->getOtp($userId, 'mobile');
            $storedOtpEmail  = $this->otpModel->getOtp($userId, 'email');
    
            if ($otpEmail != $storedOtpEmail['otp_code']) {
                return $this->response->setJSON([
                    'status' => 'error',
                    'message' => 'Invalid Email OTP.'
                ]);
            }
    
            if ($otpMobile != $storedOtpMobile['otp_code']) {
                return $this->response->setJSON([
                    'status' => 'error',
                    'message' => 'Invalid Mobile OTP.'
                ]);
            }
    
            // Update user data
            $this->userModel->update($userId, [
                'email_verified'  => 1,
                'mobile_verified' => 1
            ]);
    
            return $this->response->setJSON([
                'status' => 'success',
                'message' => 'Identity verified successfully!',
                'redirect' => site_url(route_to('dashboard'))
            ]);
        }
        return view('auth/verify_identity', ['user' => $user]);
    }


    public function logout(){

        session()->destroy();
        return redirect()->to(route_to('authLogin'))->with('success', 'You are logged out successfully');
    }


    public function forgotPassword(){

        if ($this->request->getMethod(true) === 'POST') {
            $rules = ['email' => 'required|valid_email'];
            
            if (!$this->validate($rules)) {
                return redirect()->back()->withInput()->with('errors', $this->validator->getErrors());
            }

            $email = $this->request->getPost('email');
            $user = $this->userModel->getUserByEmail($email);

            if ($user) {
                $token = $this->tokenModel->createToken($email);
                $resetLink = site_url("reset-password/{$token}");
                $message = "Hello, $user->first_name $user->last_name\n\n";
                $message .= "You have requested to reset your password. Please click the link below to reset your password:\n\n";
                $message .= $resetLink . "\n\n";
                $message .= "This link will expire in 1 hour.\n\n";
                $message .= "If you didn't request this, please ignore this email.\n";

                if ($token && $this->mailService->send($email, 'Password reset request', $message)) {
                    return redirect()->back()->with('success', 'Password reset link has been sent to your email.');
                } else {
                    return redirect()->back()->with('error', 'Failed to send reset email. Please try again.');
                }
            } else {
                return redirect()->back()->with('error', 'Invalid account details. Please try later.');
            }
        }

        return view('auth/forgot_password');
    }


    public function resetPassword($token = null){
        if (!$token) {
            throw \CodeIgniter\Exceptions\PageNotFoundException::forPageNotFound();
        }

        // Validate token
        $tokenData = $this->tokenModel->validateToken($token);
        
        if (!$tokenData) {
            return redirect()->to(route_to('authForgotPassword'))->with('error', 'Invalid or expired reset token.');
        }

        if ($this->request->getMethod(true) === 'POST') {
            $rules = [
                'password' => 'required|min_length[6]',
                'password_confirm' => 'required|matches[password]'
            ];

            if (!$this->validate($rules)) {
                return redirect()->back()->withInput()->with('errors', $this->validator->getErrors());
            }

            $password = $this->request->getPost('password');
            
            // Update password
            $this->userModel->set('password', password_hash($password, PASSWORD_DEFAULT))
                           ->where('email', $tokenData->email)
                           ->update();
            
            // Delete used token
            $this->tokenModel->deleteToken($tokenData->email);

            return redirect()->to('/login')->with('success', 'Password has been reset successfully. Please login.');
        }

        return view('auth/reset_password', ['token' => $token]);
    }


    public function changePassword(){

        if($this->request->getMethod(true) === 'POST'){
            $rules = [
                'old_password' => 'required',
                'new_password' => 'required',
                'confirm_password' => 'required|matches[new_password]'
            ];
            $messages = [
                'old_password' => [
                    'required' => 'Old Password is required'
                ],
                'new_password' => [
                    'required' => 'New Password is required'
                ],
                'confirm_password' => [
                    'required' => 'Confirm Password is required',
                    'matches' => 'Confirm password should match with New Password'
                ]
            ];

            if (!$this->validate($rules, $messages)) {
                return redirect()->back()->withInput()->with('errors', $this->validator->getErrors());
            }
            $password = $this->request->getPost('old_password');
            $user = $this->userModel->where('id', session()->get('userId'))->first();
            
            if($user && $this->userModel->verifyPassword($password, $user->password)){
                return redirect()->back()->withInput()->with('error', 'Invalid old password');
            }
            $this->userModel->set('password', password_hash($this->request->getPost('new_password'), PASSWORD_DEFAULT))
                           ->where('id', $user->id)
                           ->update();
            return redirect()->back()->with('message', 'Password changed successfully');
        }
        return view('auth/change_password');
    }


    public function sendOTP(){
        
        $userId = $this->request->getPost('user_id');
        $type   = $this->request->getPost('type');
        // Generate OTP
        $result = $this->otpModel->generateOtp($userId, $type);

        // If model returned an error (rate limit, max attempts, etc.)
        if (isset($result['error'])) {
            return $this->response->setJSON([
                'status'  => 'error',
                'message' => $result['error']
            ]);
        }

        // OTP generated
        $otp  = $result['otp'];
        $user = $this->userModel->find($userId);

        if (!$user) {
            return $this->response->setJSON([
                'status'  => 'error',
                'message' => 'User not found.'
            ]);
        }

        // Email message
        $message = "
                        Hello,

                        Your OTP for verification is: {$otp}

                        This code will expire in 10 minutes.
                        Please do not share it with anyone.

                        Thank you,
                        Support Team
                    "
        ;
        // Send email
        if ($this->mailService->send($user->email, 'OTP for Verify Identity', $message)) {

            return $this->response->setJSON([
                'status'  => 'success',
                'message' => 'OTP sent successfully.'
            ]);

        } else {

            return $this->response->setJSON([
                'status'  => 'error',
                'message' => 'Failed to send OTP. Please try again.'
            ]);
        }
    }

}

