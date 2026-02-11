<?= $this->extend('auth'); ?>
<?= $this->section('content') ?>
    <div class="login-section">
        <div class="login-header">
            <div class="login-icon">
                <i class="fas fa-check"></i>
            </div>
            <h2 class="login-title">Verify Identity</h2>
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
        <form id="identityForm" method="POST" action="<?= base_url('verify-identity') ?>">
            <?= csrf_field() ?>
            <input type="hidden" id="user_id" value="<?= session('userId') ?>">
            <div id="display-message"></div>
            <?php if($user->email_verified): ?>
                <div class="alert alert-info"><i class="fas fa-info-circle me-2"></i>Your email is already verified.</div>
            <?php else: ?>
            <div class="row">
                <div class="col-md-12">
                    <label for="email" class="form-label">Email Address</label>
                    <div class="row">
                        <div class="col-md-7">
                            <input type="email" class="form-control bg-light" id="email" name="email" value="<?= $user->email ?>" readonly="readonly">
                        </div>
                        <div class="col-md-5">
                            <button id="send-email-otp" class="btn btn-primary" type="button">
                                <span class="spinner-border spinner-border-sm d-none" id="email-loader"></span>
                                <span class="btn-text">Send Email OTP</span>
                            </button>
                        </div>
                        <div class="col-md-12">
                            <input type="password" class="form-control" placeholder="Enter Email OTP" name="otp_email" id="otp_email">
                        </div>
                    </div>
                </div>
            </div>
            <?php endif; ?>
            <?php if($user->mobile_verified): ?>
                <div class="alert alert-info"><i class="fas fa-info-circle me-2"></i>Your mobile number is already verified.</div>
            <?php else: ?>
            <div class="row">
                <div class="col-md-12">
                    <label for="mobile" class="form-label">Mobile Number</label>
                    <div class="row">
                        <div class="col-md-7">
                            <input type="text" class="form-control bg-light" id="mobile" name="mobile" value="<?= $user->mobile ?>" readonly="readonly">
                        </div>
                        <div class="col-md-5">
                            <button id="send-mobile-otp" class="btn btn-primary" type="button">
                                <span class="spinner-border spinner-border-sm d-none" id="mobile-loader"></span>
                                <span class="btn-text">Send Mobile OTP</span>
                            </button>
                        </div>
                        <div class="col-md-12">
                            <input type="password" class="form-control" placeholder="Enter Mobile OTP" name="otp_mobile" id="otp_mobile">
                        </div>
                    </div>
                </div>
                <div class="col-md-12">
                    <button type="submit" class="btn btn-login">Verify</button>
                    
                    <div class="login-links">
                        <a href="#">Forgot your password?</a>
                    </div>

                </div>
            </div>
            <?php endif; ?>
            
            
            <div class="text-center mt-3">
                <p>Don't have an account? <a href="#">Sign up here</a></p>
            </div>
        </form>
    </div>
<?= $this->endSection(); ?>


<?= $this->section('scripts'); ?>
<script>
    $(document).ready(function() {

    $("#otp_email").hide();
    $("#otp_mobile").hide();

    $("#send-email-otp").click(function() {
        sendOtp("email");
    });

    $("#send-mobile-otp").click(function() {
        sendOtp("mobile");
    });

    function sendOtp(type) {
        let userId = $("#user_id").val();

        // Identify button and loader based on `type`
        let btn = type === "email" ? $("#send-email-otp") : $("#send-mobile-otp");
        let loader = type === "email" ? $("#email-loader") : $("#mobile-loader");

        // Show loader
        btn.prop("disabled", true);
        loader.removeClass("d-none");
        btn.find(".btn-text").addClass("d-none");

        $.ajax({
            url: "<?= site_url(route_to('authSendOTP')) ?>",
            type: "POST",
            data: {
                user_id: userId,
                type: type
            },

            success: function(res) {

                if (res.status === 'success') {
                    showAlert(res.message, 'success');

                    if (type === "email") {
                        $("#otp_email").show();
                    } else {
                        $("#otp_mobile").show();
                    }

                    startTimer(btn); // your existing timer
                } else {
                    showAlert(res.message, 'danger');
                }
            },

            error: function() {
                showAlert("Something went wrong", "danger");
            },

            complete: function() {
                // Hide loader and enable button again
                loader.addClass("d-none");
                btn.find(".btn-text").removeClass("d-none");
                btn.prop("disabled", false);
            }
        });
    }


    function startTimer(button) {
        button.prop("disabled", true);

        let sec = 60;
        let timer = setInterval(function() {

            button.text("Wait (" + sec + "s)");

            sec--;

            if (sec < 0) {
                clearInterval(timer);
                button.prop("disabled", false);
                button.text("Send OTP");
            }
        }, 1000);
    }

});

// =========================
// AJAX Submit for Verification Form
// =========================

$("#identityForm").submit(function (e) {
    e.preventDefault(); // stop normal submission

    let form = $(this);
    let formData = form.serialize();

    $.ajax({
        url: form.attr("action"),
        type: "POST",
        data: formData,
        dataType: "json",

        beforeSend: function () {
            showAlert("Validating OTPs, please wait...", "info");
        },

        success: function (res) {
            if (res.status === "success") {
                showAlert(res.message, "success");

                // Redirect after success
                setTimeout(function () {
                    window.location.href = res.redirect;
                }, 1000);
            } else {
                showAlert(res.message, "danger");
            }
        },

        error: function () {
            showAlert("Server error. Try again.", "danger");
        }
    });
});



    function showAlert(message, type) {
        // Remove existing alerts
        $('.dynamic-alert').remove();
        
        const alertHtml = `
            <div class="alert alert-${type} alert-dismissible fade show dynamic-alert mt-3" role="alert">
                <i class="fas fa-${type === 'success' ? 'check' : 'exclamation'}-circle me-2"></i>
                ${message}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        `;
        
        $('#display-message').after(alertHtml);
        
        // Auto remove after 3 seconds
        setTimeout(() => {
            $('.dynamic-alert').alert('close');
        }, 3000);
    }
</script>
<?= $this->endSection(); ?>