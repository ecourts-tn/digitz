<?= $this->extend('auth'); ?>
<?= $this->section('content'); ?>
    <div class="login-section">
        <div class="login-header">
            <div class="login-icon">
                <i class="fas fa-key"></i>
            </div>
            <h2 class="login-title mb-5">Reset Password</h2>
        </div>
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
        <form method="POST" action="<?= site_url(route_to('authResetPassword', $token))?>">
            <?= csrf_field() ?>
            <input type="hidden" name="token" value="<?= $token ?>">
            <div class="mb-3">
                <label for="password" class="form-label">New Password</label>
                <input type="password" class="form-control" id="password" name="password" required>
            </div>
            <div class="mb-3">
                <label for="password_confirm" class="form-label">Confirm New Password</label>
                <input type="password" class="form-control" id="password_confirm" name="password_confirm" required>
            </div>
            <button type="submit" class="btn btn-login w-100">Reset Password</button>
        </form>
        <div class="text-center mt-3 mb-5">
            <a href="<?= site_url('login') ?>">Back to Login</a>
        </div>
    </div>
<?= $this->endSection(); ?>
