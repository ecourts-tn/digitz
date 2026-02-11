<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>eCourt Applications Portal</title>
    <!-- Favicon -->
    <link rel="shortcut icon" href="<?= base_url('favicon.ico') ?>" type="image/x-icon">
    
    <!-- Bootstrap 4 CSS -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/css/bootstrap.min.css">
    
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css">
    
    <!-- AdminLTE CSS (Optional) -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/admin-lte@3.2/dist/css/adminlte.min.css">
    
    <!-- DataTables CSS -->
    <link rel="stylesheet" type="text/css" href="https://cdn.datatables.net/v/bs4/dt-1.11.5/datatables.min.css"/>
    
    <!-- Select2 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    
    <!-- Toastr CSS -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/toastr.js/latest/toastr.min.css">
    
    <!-- Custom CSS -->
    <link rel="stylesheet" href="<?= base_url('assets/css/admin.css') ?>">
</head>
<body>
    <div class="application-container">
        <div class="container">
            <div class="row">
                <div class="col-lg-6 offset-md-3 col-md-8 offset-md-2 col-sm-10 offset-sm-1">
                    <?= $this->renderSection('content'); ?>
                </div>

            </div>
        </div>
    </div>
    <?= script_tag('public/js/jquery.min.js') ?>
    <?= script_tag('public/js/bootstrap.min.js') ?>
    <?= script_tag('public/js/flatpickr.min.js') ?>
    <?= script_tag('public/js/select2.min.js') ?>
    <?= script_tag('public/js/sweetalert2.min.js') ?>
    <script>
        $(document).ready(function() {
            $('#preferred_district').select2({
                placeholder: 'Select preferred districts',
                tags: true,            // Allows custom tags if needed
                tokenSeparators: [','] // Optional: separates tags by comma
            });
            flatpickr(".date-picker", {
                dateFormat: "d-m-Y",   // SQL friendly format
                maxDate: "today"       // Prevent selecting future dates
            });
        });
    </script>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const searchInput = document.querySelector('input[type="text"]');
            const appCards = document.querySelectorAll('.app-card');
            
            searchInput.addEventListener('input', function() {
                const searchTerm = this.value.toLowerCase();
                
                appCards.forEach(card => {
                    const title = card.querySelector('.card-title').textContent.toLowerCase();
                    const description = card.querySelector('.card-text').textContent.toLowerCase();
                    
                    if (title.includes(searchTerm) || description.includes(searchTerm)) {
                        card.parentElement.style.display = 'block';
                    } else {
                        card.parentElement.style.display = 'none';
                    }
                });
            });
        });
    </script>
    <script>
    document.getElementById('refreshCaptcha').addEventListener('click', function () {

        fetch("<?= site_url(route_to('refreshCaptcha')) ?>", {
            method: 'GET',
            cache: 'no-store'
        })
        .then(() => {
            const img = document.getElementById('captchaImage');
            img.src = "<?= site_url(route_to('fetchCaptcha')) ?>" + "?t=" + Date.now();
        });

    });
</script>
    <?= $this->renderSection('scripts'); ?>
</body>
</html>