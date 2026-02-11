<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="ie=edge">
    <title><?= $title ?? 'Admin Panel' ?> | <?= env('app.name', 'MyApp') ?></title>
    
    <!-- Favicon -->
    <link rel="shortcut icon" href="<?= base_url('favicon.ico') ?>" type="image/x-icon">
    
    <!-- Bootstrap 4 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.0.2/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-EVSTQN3/azprG1Anm3QDgpJLIm9Nao0Yz1ztcQTwFspd3yD65VohhpuuCOmLASjC" crossorigin="anonymous">

    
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
    
    <!-- Page-specific CSS -->
    <?= $this->renderSection('styles') ?>
</head>
<body class="hold-transition sidebar-mini layout-fixed">
    <div class="wrapper">
        <!-- Navbar -->
        <nav class="main-header navbar navbar-expand navbar-white navbar-light">
            <!-- Left navbar links -->
            <ul class="navbar-nav">
                <li class="nav-item">
                    <a class="nav-link" data-widget="pushmenu" href="#" role="button">
                        <i class="fas fa-bars"></i>
                    </a>
                </li>
                <li class="nav-item d-none d-sm-inline-block">
                    <a href="<?= site_url('/') ?>" class="nav-link">Home</a>
                </li>
                <li class="nav-item d-none d-sm-inline-block">
                    <a href="<?= site_url('/dashboard') ?>" class="nav-link">Dashboard</a>
                </li>
            </ul>

            <!-- Right navbar links -->
            <ul class="navbar-nav ml-auto">
                <!-- Notifications Dropdown Menu -->
                <li class="nav-item dropdown">
                    <a class="nav-link" data-toggle="dropdown" href="#">
                        <i class="far fa-bell"></i>
                        <span class="badge badge-warning navbar-badge"><?= $notificationCount ?? 0 ?></span>
                    </a>
                    <div class="dropdown-menu dropdown-menu-lg dropdown-menu-right">
                        <span class="dropdown-item dropdown-header"><?= $notificationCount ?? 0 ?> Notifications</span>
                        <div class="dropdown-divider"></div>
                        <a href="#" class="dropdown-item">
                            <i class="fas fa-envelope mr-2"></i> 4 new messages
                            <span class="float-right text-muted text-sm">3 mins</span>
                        </a>
                        <div class="dropdown-divider"></div>
                        <a href="#" class="dropdown-item">
                            <i class="fas fa-users mr-2"></i> 8 friend requests
                            <span class="float-right text-muted text-sm">12 hours</span>
                        </a>
                        <div class="dropdown-divider"></div>
                        <a href="#" class="dropdown-item">
                            <i class="fas fa-file mr-2"></i> 3 new reports
                            <span class="float-right text-muted text-sm">2 days</span>
                        </a>
                        <div class="dropdown-divider"></div>
                        <a href="#" class="dropdown-item dropdown-footer">See All Notifications</a>
                    </div>
                </li>
                
                <!-- User Menu -->
                <li class="nav-item dropdown user-menu">
                    <a href="#" class="nav-link dropdown-toggle" data-toggle="dropdown">
                        <img src="<?= $currentUser->profile_image ?? base_url('assets/img/avatar.png') ?>" 
                             class="user-image img-circle elevation-2" alt="User Image">
                        <span class="d-none d-md-inline"><?= $currentUser->name ?? 'User' ?></span>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-lg dropdown-menu-right">
                        <!-- User image -->
                        <li class="user-header bg-primary">
                            <img src="<?= $currentUser->profile_image ?? base_url('assets/img/avatar.png') ?>" 
                                 class="img-circle elevation-2" alt="User Image">
                            <p>
                                <?= $currentUser->name ?? 'User' ?>
                                <small><?= ucfirst($currentUser->role ?? 'user') ?></small>
                            </p>
                        </li>
                        <!-- Menu Footer-->
                        <li class="user-footer">
                            <a href="<?= site_url('/profile') ?>" class="btn btn-default btn-flat">Profile</a>
                            <a href="<?= site_url('/logout') ?>" class="btn btn-default btn-flat float-right">Sign out</a>
                        </li>
                    </ul>
                </li>
                
                <!-- Fullscreen Toggle -->
                <li class="nav-item">
                    <a class="nav-link" data-widget="fullscreen" href="#" role="button">
                        <i class="fas fa-expand-arrows-alt"></i>
                    </a>
                </li>
            </ul>
        </nav>

        <!-- Sidebar -->
        <aside class="main-sidebar sidebar-dark-primary elevation-4">
            <!-- Brand Logo -->
            <a href="<?= site_url('/dashboard') ?>" class="brand-link">
                <img src="<?= base_url('assets/img/logo.png') ?>" alt="Logo" class="brand-image img-circle elevation-3" 
                     style="opacity: .8">
                <span class="brand-text font-weight-light"><?= env('app.name', 'MyApp') ?></span>
            </a>

            <!-- Sidebar -->
            <div class="sidebar">
                <!-- Sidebar user panel -->
                <div class="user-panel mt-3 pb-3 mb-3 d-flex">
                    <div class="image">
                        <img src="<?= $currentUser->profile_image ?? base_url('assets/img/avatar.png') ?>" 
                             class="img-circle elevation-2" alt="User Image">
                    </div>
                    <div class="info">
                        <a href="#" class="d-block"><?= $currentUser->name ?? 'User' ?></a>
                        <small class="text-success"><?= ucfirst($currentUser->role ?? 'user') ?></small>
                    </div>
                </div>

                <!-- Sidebar Menu -->
                <nav class="mt-2">
                    <ul class="nav nav-pills nav-sidebar flex-column" data-widget="treeview" role="menu" data-accordion="false">
                        <!-- Dashboard -->
                        <li class="nav-item">
                            <a href="<?= site_url('/dashboard') ?>" class="nav-link <?= current_url() == site_url('/dashboard') ? 'active' : '' ?>">
                                <i class="nav-icon fas fa-tachometer-alt"></i>
                                <p>Dashboard</p>
                            </a>
                        </li>

                        <!-- Documents Menu -->
                        <?php if (isset($currentUser) && in_array($currentUser->role, ['admin', 'manager', 'user'])): ?>
                        <li class="nav-item has-treeview <?= strpos(current_url(), '/documents') !== false ? 'menu-open' : '' ?>">
                            <a href="#" class="nav-link <?= strpos(current_url(), '/documents') !== false ? 'active' : '' ?>">
                                <i class="nav-icon fas fa-file"></i>
                                <p>
                                    Documents
                                    <i class="right fas fa-angle-left"></i>
                                </p>
                            </a>
                            <ul class="nav nav-treeview">
                                <li class="nav-item">
                                    <a href="<?= site_url('/documents') ?>" 
                                       class="nav-link <?= current_url() == site_url('/documents') ? 'active' : '' ?>">
                                        <i class="far fa-circle nav-icon"></i>
                                        <p>All Documents</p>
                                    </a>
                                </li>
                                <li class="nav-item">
                                    <a href="<?= site_url('/documents/upload') ?>" 
                                       class="nav-link <?= current_url() == site_url('/documents/upload') ? 'active' : '' ?>">
                                        <i class="far fa-circle nav-icon"></i>
                                        <p>Upload Document</p>
                                    </a>
                                </li>
                                <li class="nav-item">
                                    <a href="<?= site_url('/categories') ?>" 
                                       class="nav-link <?= current_url() == site_url('/categories') ? 'active' : '' ?>">
                                        <i class="far fa-circle nav-icon"></i>
                                        <p>Categories</p>
                                    </a>
                                </li>
                                <?php if (isset($currentUser) && $currentUser->role === 'admin'): ?>
                                <li class="nav-item">
                                    <a href="<?= site_url('/reports/documents') ?>" 
                                       class="nav-link <?= current_url() == site_url('/reports/documents') ? 'active' : '' ?>">
                                        <i class="far fa-circle nav-icon"></i>
                                        <p>Reports</p>
                                    </a>
                                </li>
                                <?php endif; ?>
                            </ul>
                        </li>
                        <?php endif; ?>

                        <!-- Admin Menu -->
                        <?php if (isset($currentUser) && $currentUser->role === 'admin'): ?>
                        <li class="nav-header">ADMINISTRATION</li>
                        
                        <li class="nav-item has-treeview <?= strpos(current_url(), '/admin') !== false ? 'menu-open' : '' ?>">
                            <a href="#" class="nav-link <?= strpos(current_url(), '/admin') !== false ? 'active' : '' ?>">
                                <i class="nav-icon fas fa-users-cog"></i>
                                <p>
                                    User Management
                                    <i class="right fas fa-angle-left"></i>
                                </p>
                            </a>
                            <ul class="nav nav-treeview">
                                <li class="nav-item">
                                    <a href="<?= site_url('/admin/users') ?>" 
                                       class="nav-link <?= current_url() == site_url('/admin/users') ? 'active' : '' ?>">
                                        <i class="far fa-circle nav-icon"></i>
                                        <p>All Users</p>
                                    </a>
                                </li>
                                <li class="nav-item">
                                    <a href="<?= site_url('/admin/users/create') ?>" 
                                       class="nav-link <?= current_url() == site_url('/admin/users/create') ? 'active' : '' ?>">
                                        <i class="far fa-circle nav-icon"></i>
                                        <p>Add New User</p>
                                    </a>
                                </li>
                                <li class="nav-item">
                                    <a href="<?= site_url('/admin/roles') ?>" 
                                       class="nav-link <?= current_url() == site_url('/admin/roles') ? 'active' : '' ?>">
                                        <i class="far fa-circle nav-icon"></i>
                                        <p>Roles & Permissions</p>
                                    </a>
                                </li>
                            </ul>
                        </li>

                        <li class="nav-item">
                            <a href="<?= site_url('/admin/settings') ?>" 
                               class="nav-link <?= current_url() == site_url('/admin/settings') ? 'active' : '' ?>">
                                <i class="nav-icon fas fa-cog"></i>
                                <p>System Settings</p>
                            </a>
                        </li>

                        <li class="nav-item">
                            <a href="<?= site_url('/admin/logs') ?>" 
                               class="nav-link <?= current_url() == site_url('/admin/logs') ? 'active' : '' ?>">
                                <i class="nav-icon fas fa-history"></i>
                                <p>Activity Logs</p>
                            </a>
                        </li>
                        <?php endif; ?>

                        <!-- Reports Menu -->
                        <li class="nav-header">REPORTS</li>
                        <li class="nav-item">
                            <a href="<?= site_url('/reports/analytics') ?>" 
                               class="nav-link <?= current_url() == site_url('/reports/analytics') ? 'active' : '' ?>">
                                <i class="nav-icon fas fa-chart-bar"></i>
                                <p>Analytics</p>
                            </a>
                        </li>

                        <!-- Support -->
                        <li class="nav-header">SUPPORT</li>
                        <li class="nav-item">
                            <a href="<?= site_url('/help') ?>" class="nav-link">
                                <i class="nav-icon fas fa-question-circle"></i>
                                <p>Help & Support</p>
                            </a>
                        </li>
                    </ul>
                </nav>
            </div>
        </aside>

        <!-- Content Wrapper -->
        <div class="content-wrapper">
            <!-- Content Header -->
            <div class="content-header">
                <div class="container-fluid">
                    <div class="row mb-2">
                        <div class="col-sm-6">
                            <h1 class="m-0 text-dark"><?= $pageTitle ?? 'Dashboard' ?></h1>
                        </div>
                        <div class="col-sm-6">
                            <ol class="breadcrumb float-sm-right">
                                <li class="breadcrumb-item"><a href="<?= site_url('/dashboard') ?>">Home</a></li>
                                <?php //if (isset($breadcrumbs)): ?>
                                    <?php //foreach ($breadcrumbs as $crumb): ?>
                                        <?php //if ($crumb['active']): ?>
                                            <li class="breadcrumb-item active"><?php // $crumb['title'] ?></li>
                                        <?php //else: ?>
                                            <li class="breadcrumb-item">
                                                <a href="<?php // $crumb['url'] ?>"><?php // $crumb['title'] ?></a>
                                            </li>
                                        <?php //endif; ?>
                                    <?php //endforeach; ?>
                                <?php //else: ?>
                                    <li class="breadcrumb-item active"><?php  // $pageTitle ?? 'Dashboard' ?></li>
                                <?php //endif; ?>
                            </ol>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Main Content -->
            <section class="content">
                <div class="container-fluid">
                    <!-- Flash Messages -->
                    <?php if (session()->getFlashdata('success')): ?>
                        <div class="alert alert-success alert-dismissible fade show" role="alert">
                            <?= session()->getFlashdata('success') ?>
                            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                                <span aria-hidden="true">&times;</span>
                            </button>
                        </div>
                    <?php endif; ?>
                    
                    <?php if (session()->getFlashdata('error')): ?>
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <?= session()->getFlashdata('error') ?>
                            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                                <span aria-hidden="true">&times;</span>
                            </button>
                        </div>
                    <?php endif; ?>
                    
                    <?php if (session()->getFlashdata('errors')): ?>
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <ul class="mb-0">
                                <?php foreach (session()->getFlashdata('errors') as $error): ?>
                                    <li><?= $error ?></li>
                                <?php endforeach; ?>
                            </ul>
                            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                                <span aria-hidden="true">&times;</span>
                            </button>
                        </div>
                    <?php endif; ?>
                    
                    <?php if (session()->getFlashdata('warning')): ?>
                        <div class="alert alert-warning alert-dismissible fade show" role="alert">
                            <?= session()->getFlashdata('warning') ?>
                            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                                <span aria-hidden="true">&times;</span>
                            </button>
                        </div>
                    <?php endif; ?>
                    
                    <?php if (session()->getFlashdata('info')): ?>
                        <div class="alert alert-info alert-dismissible fade show" role="alert">
                            <?= session()->getFlashdata('info') ?>
                            <button type="button" class="close" data-dismiss="alert" aria-label="Close">
                                <span aria-hidden="true">&times;</span>
                            </button>
                        </div>
                    <?php endif; ?>

                    <!-- Page Content -->
                    <?= $this->renderSection('content') ?>
                </div>
            </section>
        </div>

        <!-- Footer -->
        <footer class="main-footer">
            <strong>Copyright &copy; <?= date('Y') ?> 
                <a href="<?= env('app.url', '#') ?>"><?= env('app.name', 'MyApp') ?></a>.
            </strong>
            All rights reserved.
            <div class="float-right d-none d-sm-inline-block">
                <b>Version</b> <?= env('app.version', '1.0.0') ?>
            </div>
        </footer>

        <!-- Control Sidebar -->
        <aside class="control-sidebar control-sidebar-dark">
            <!-- Control sidebar content goes here -->
            <div class="p-3">
                <h5>Quick Settings</h5>
                <div class="form-group">
                    <div class="custom-control custom-switch">
                        <input type="checkbox" class="custom-control-input" id="darkModeSwitch">
                        <label class="custom-control-label" for="darkModeSwitch">Dark Mode</label>
                    </div>
                </div>
                <div class="form-group">
                    <div class="custom-control custom-switch">
                        <input type="checkbox" class="custom-control-input" id="notificationSwitch" checked>
                        <label class="custom-control-label" for="notificationSwitch">Notifications</label>
                    </div>
                </div>
            </div>
        </aside>
    </div>

    <!-- jQuery -->
    <script src="https://cdn.jsdelivr.net/npm/jquery@3.6.0/dist/jquery.min.js"></script>
    
    <!-- Bootstrap 4 Bundle with Popper -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@4.6.2/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- AdminLTE App -->
    <script src="https://cdn.jsdelivr.net/npm/admin-lte@3.2/dist/js/adminlte.min.js"></script>
    
    <!-- DataTables -->
    <script type="text/javascript" src="https://cdn.datatables.net/v/bs4/dt-1.11.5/datatables.min.js"></script>
    
    <!-- Select2 -->
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
    
    <!-- Toastr -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/toastr.js/latest/toastr.min.js"></script>
    
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js@3.7.0/dist/chart.min.js"></script>
    
    <!-- Input Mask -->
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jquery.inputmask/5.0.7/jquery.inputmask.min.js"></script>
    
    <!-- Custom JS -->
    <script src="<?= base_url('assets/js/admin.js') ?>"></script>

    <!-- Page-specific JS -->
    <?= $this->renderSection('scripts') ?>

    <!-- Initialize common plugins -->
    <script>
        $(document).ready(function() {
            // Initialize DataTables
            $('.data-table').DataTable({
                "responsive": true,
                "autoWidth": false,
                "pageLength": 25,
                "language": {
                    "search": "_INPUT_",
                    "searchPlaceholder": "Search..."
                }
            });
            
            // Initialize Select2
            $('.select2').select2({
                theme: 'bootstrap4'
            });
            
            // Initialize tooltips
            $('[data-toggle="tooltip"]').tooltip();
            
            // Toastr configuration
            toastr.options = {
                "closeButton": true,
                "progressBar": true,
                "positionClass": "toast-top-right",
                "timeOut": "5000"
            };
            
            // Dark mode toggle
            $('#darkModeSwitch').change(function() {
                $('body').toggleClass('dark-mode');
                localStorage.setItem('darkMode', $(this).is(':checked'));
            });
            
            // Load dark mode preference
            if (localStorage.getItem('darkMode') === 'true') {
                $('#darkModeSwitch').prop('checked', true);
                $('body').addClass('dark-mode');
            }
            
            // Auto-dismiss alerts after 5 seconds
            setTimeout(function() {
                $('.alert').alert('close');
            }, 5000);
        });
    </script>
</body>
</html>