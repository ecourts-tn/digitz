<?= $this->extend('layouts/admin'); ?>
<?= $this->section('content'); ?>
    <div class="container-fluid">
        <?php if (session()->getFlashdata('error')): ?>
            <div class="alert alert-danger"><?= session()->getFlashdata('error') ?></div>
        <?php endif; ?>
        
        <?php if (session()->getFlashdata('success')): ?>
            <div class="alert alert-success"><?= session()->getFlashdata('success') ?></div>
        <?php endif; ?>

        <?php if (session()->getFlashdata('errors')): ?>
            <?php foreach (session()->getFlashdata('errors') as $error): ?>
                <div class="alert alert-danger"><?= $error ?></div>
            <?php endforeach; ?>
        <?php endif; ?>
        <div class="card">
            <div class="card-header fw-bold">Register New Account</div>
            <div class="card-body">
                <form method="POST" action="<?= base_url('register'); ?>">
                    <?= csrf_field() ?>
                    <div class="row mb-3">
                        <div class="col-md-4">
                            <label for="username" class="form-label">Username</label>
                            <input type="text" class="form-control" id="username" name="username" value="<?= old('username') ?>" required>
                        </div>
                        <div class="col-md-4">
                            <label for="first_name" class="form-label">First Name</label>
                            <input type="text" class="form-control" id="first_name" name="first_name" value="<?= old('first_name') ?>" required>
                        </div>
                        <div class="col-md-4">
                            <label for="last_name" class="form-label">Last Name</label>
                            <input type="text" class="form-control" id="last_name" name="last_name" value="<?= old('last_name') ?>" required>
                        </div>
                    </div>
                    <div class="row mb-3">
                        <div class="col-md-3">
                            <label for="email" class="form-label">Email</label>
                            <input type="email" class="form-control" id="email" name="email" value="<?= old('email') ?>" required>
                        </div>
                        <div class="col-md-3">
                            <label for="mobile" class="form-label">Mobile Number</label>
                            <input type="mobile" class="form-control" id="mobile" name="mobile" value="<?= old('mobile') ?>" required>
                        </div>
                        <div class="col-md-3">
                            <label for="password" class="form-label">Password</label>
                            <input type="password" class="form-control" id="password" name="password" required>
                        </div>
                        <div class="col-md-3">
                            <label for="password_confirm" class="form-label">Confirm Password</label>
                            <input type="password" class="form-control" id="password_confirm" name="password_confirm" required>
                        </div>
                    </div>
                    <div class="row mb-3">
                        <div class="col-md-4">
                            <label for="district" class="form-label">District</label>
                            <select name="district" id="district" class="form-select">
                                <option value="">Select District</option>
                                <?php foreach ($districts as $district): ?>
                                    <option value="<?= $district->district_code ?>" <?= old('district') == $district->district_code ? 'selected' : '' ?>>
                                        <?= $district->district_name ?>
                                    </option>
                                <?php endforeach; ?>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label for="establishment" class="form-label">Establishment</label>
                            <input type="text" class="form-control" id="establishment" name="establishment" value="<?= old('establishment') ?>" required>
                        </div>
                        <div class="col-md-4">
                            <label for="court" class="form-label">Court</label>
                            <input type="text" class="form-control" id="court" name="court" value="<?= old('court') ?>" required>
                        </div>
                    </div>
                    <div class="row mb-3">
                        <div class="col-md-4">
                            <label for="role" class="form-label">Role</label>
                            <select name="role" id="role" class="form-select" required>
                                <option value="">Select Role</option>
                                <option value="user" <?= old('role') == 'user' ? 'selected' : '' ?>>Uploader</option>
                                <option value="district_admin" <?= old('role') == 'district_admin' ? 'selected' : '' ?>>Verification Officer</option>
                                <option value="admin" <?= old('role') == 'admin' ? 'selected' : '' ?>>Section Head</option>
                                <option value="system_admin">System Admin</option>
                            </select>
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary">Register</button>                           
                </form>
            </div>
        </div>
    </div>
<?= $this->endSection(); ?>