<?= $this->extend('auth'); ?>
<?= $this->section('content'); ?>
    <div class="login-section">
        <div class="login-header pt-5">
            <div class="login-icon">
                <i class="fas fa-key"></i>
            </div>
            <h2 class="login-title mb-5">Forgot Password</h2>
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
        <form method="post" action="<?= site_url(route_to('authForgotPassword'))?>">
            <?= csrf_field() ?>
            <div class="mb-3">
                <label for="email" class="form-label">Email Address</label>
                <input type="email" class="form-control" id="email" name="email" value="<?= old('email') ?>" required>
            </div>
            <button type="submit" class="btn btn-login w-100">Send Reset Link</button>
        </form>
        <div class="text-center mt-3 mb-5">
            <a href="<?= site_url('login') ?>">Back to Login</a>
        </div>
    </div>
<?= $this->endSection(); ?>