<?php

namespace App\Models;

use CodeIgniter\Model;

class PasswordResetTokenModel extends Model
{
    protected $table            = 'auth_reset_token';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'object';
    protected $useSoftDeletes   = false;
    protected $protectFields    = true;
    protected $allowedFields    = ['email', 'token', 'expires_at'];

    // Dates
    protected $useTimestamps = false;
    protected $dateFormat    = 'datetime';
    protected $createdField  = 'created_at';
    protected $updatedField  = null;

    public function createToken($email)
    {
        // Delete any existing tokens for this email
        $this->where('email', $email)->delete();
        
        // Generate token
        $token = bin2hex(random_bytes(32));
        $expiresAt = date('Y-m-d H:i:s', strtotime('+1 hour'));
        
        $tokenData = [
            'email' => $email,
            'token' => $token,
            'expires_at' => $expiresAt,
            'created_at' => date('Y-m-d H:i:s')
        ];
        return $this->insert($tokenData) ? $token : false;
    }

    public function validateToken($token){
        return $this->where('token', $token)
                    ->where('expires_at >', date('Y-m-d H:i:s'))
                    ->first();
    }

    public function deleteToken($email){
        return $this->where('email', $email)->delete();
    }

    public function cleanupExpiredTokens(){
        return $this->where('expires_at <', date('Y-m-d H:i:s'))->delete();
    }
}