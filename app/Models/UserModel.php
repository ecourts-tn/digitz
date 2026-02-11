<?php

namespace App\Models;

use CodeIgniter\Model;

class UserModel extends Model
{
    protected $table            = 'users';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'object';
    protected $useSoftDeletes   = false;
    protected $protectFields    = true;
    protected $allowedFields    = [
        'username',
        'password', 
        'first_name', 
        'last_name', 
        'email',
        'mobile',
        'district',
        'establishment',
        'court', 
        'role', 
        'last_login',
        'is_active', 
        'mobile', 

    ];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat    = 'datetime';
    protected $createdField  = 'created_at';
    protected $updatedField  = 'updated_at';

    // Validation
    protected $validationRules      = [
        'email'      => 'required|valid_email|is_unique[auth_user.email]',
        'password'   => 'required|min_length[6]',
        'first_name' => 'required|min_length[2]',
        'last_name'  => 'required|min_length[1]',
        'role'       => 'required|in_list[user,district_admin,admin]'
    ];
    protected $validationMessages   = [];
    protected $skipValidation       = false;
    protected $cleanValidationRules = true;

    public function createUser($userData){

        $userData['password'] = password_hash($userData['password'], PASSWORD_DEFAULT);
        return $this->insert($userData);
    }

    public function getUserByEmail($email){
        return $this->where('email', $email)->first();
    }

    public function getUserById($id){
        return $this->find($id);
    }

    public function verifyPassword($password, $hashedPassword){
        return password_verify($password, $hashedPassword);
    }

    public function getUsersWithDistricts($role = null)
    {
        $builder = $this->db->table('auth_user u');
        $builder->select('u.*, d.district_name as district_name');
        $builder->join('auth_user_district ud', 'u.id = ud.user_id', 'left');
        $builder->join('districts d', 'ud.district_id = d.district_code', 'left');

        if ($role) {
            $builder->where('u.role', $role);
        }

        return $builder->get()->getResult();
    }

    public function updateUserRole($userId, $role)
    {
        return $this->update($userId, ['role' => $role]);
    }

    public function assignDistrictsToUser($userId, $districtIds)
    {
        // Remove existing assignments
        $this->db->table('user_districts')->where('user_id', $userId)->delete();

        // Add new assignments
        if (!empty($districtIds)) {
            $data = [];
            foreach ($districtIds as $districtId) {
                $data[] = [
                    'user_id' => $userId,
                    'district_id' => $districtId
                ];
            }
            return $this->db->table('user_districts')->insertBatch($data);
        }

        return true;
    }

    public function getUserDistricts($userId)
    {
        return $this->db->table('auth_user_district ud')
            ->select('d.*')
            ->join('districts d', 'ud.district_id = d.district_code')
            ->where('ud.user_id', $userId)
            ->get()
            ->getResult();
    }

    public function getVerifyStatus(int $userId)
    {
        return $this->select('email_verified, mobile_verified')
                    ->where('id', $userId)
                    ->first();
    }

    public function verifyUser(int $userId, ?string $email = null, ?string $mobile = null)
    {
        return $this->select('*')
            ->set('email', $email)
            ->set('mobile', $mobile)
            ->where('id', $userId)
            ->first() ? true : false;

    }
}