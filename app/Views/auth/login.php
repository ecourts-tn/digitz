<?= $this->extend('auth'); ?>
<?= $this->section('content') ?>
<div class="login-section">
    <div class="login-header">
        <div class="login-icon">
            <i class="fas fa-lock"></i>
        </div>
        <h2 class="login-title">Login</h2>
        <p class="login-subtitle">Sign in to access your account</p>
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
    <form id="loginForm" method="POST" action="<?= base_url('login') ?>">
        <?= csrf_field() ?>
        <div class="row">
            <div class="col-md-12">
                <div class="form-group">
                    <label for="loginEmail" class="form-label">Email Address</label>
                    <input type="email" class="form-control" id="loginEmail" placeholder="name@example.com" name="email">
                </div>                           
                <div class="form-group">
                    <label for="loginPassword" class="form-label">Password</label>
                    <input type="password" class="form-control" id="loginPassword" placeholder="Enter your password" name="password">
                </div>                          
                <div class="form-group">
                    <div class="row">
                        <div class="col-md-12">
                            <label class="form-label">Enter CAPTCHA</label>
                        </div>
                        <div class="col-md-6">
                            <input type="text" class="form-control" name="captcha" required>
                        </div>
                        <div class="col-md-6 text-right">
                            <div class="input-group mb-3">
                                <img
                                    id="captchaImage"
                                    src="<?= site_url(route_to('fetchCaptcha')) ?>"
                                    alt="Captcha"
                                    class="border"
                                />
                                <span class="btn btn-primary btn-lg" id="refreshCaptcha"><i class="fas fa-refresh"></i></span>
                            </div>
                        </div>
                    </div>
                </div>
                <button type="submit" class="btn btn-login">Sign In</button>
                
                <div class="login-links">
                    <a href="<?= site_url(route_to('authForgotPassword'))?>">Forgot your password?</a>
                </div>
                <div class="text-center mt-3">
                    <p>Don't have an account? <a href="<?= site_url(route_to('authRegister'))?>" class="text-decoration-none">Register here</a></p>
                </div>
            </div>
        </div>                           
    </form>
</div>

<?= $this->endSection(); ?>