<?= $this->extend('layouts/admin') ?>
<?= $this->section('content') ?>
    <div class="px-3">
        <div class="d-sm-flex align-items-center justify-content-between mb-4">
            <h1 class="h3 mb-0">Dashboard</h1>
            <a href="#" class="d-none d-sm-inline-block btn btn-primary shadow-sm">
                <i class="bi bi-download me-1"></i> Generate Report
            </a>
        </div>
        
        <!-- Stats Row -->
        <div class="row">
            <div class="col-xl-3 col-md-6 mb-4">
                <div class="card stat-card stat-card-primary">
                    <div class="card-body">
                        <div class="row no-gutters align-items-center">
                            <div class="col mr-2">
                                <div class="stat-label">TOTAL USERS</div>
                                <div class="stat-value">12,345</div>
                                <div class="small text-success">
                                    <i class="bi bi-arrow-up me-1"></i>
                                    12% increase
                                </div>
                            </div>
                            <div class="col-auto">
                                <i class="bi bi-people text-primary" style="font-size: 2rem;"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="col-xl-3 col-md-6 mb-4">
                <div class="card stat-card stat-card-success">
                    <div class="card-body">
                        <div class="row no-gutters align-items-center">
                            <div class="col mr-2">
                                <div class="stat-label">REVENUE</div>
                                <div class="stat-value">$24,580</div>
                                <div class="small text-success">
                                    <i class="bi bi-arrow-up me-1"></i>
                                    8% increase
                                </div>
                            </div>
                            <div class="col-auto">
                                <i class="bi bi-currency-dollar text-success" style="font-size: 2rem;"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="col-xl-3 col-md-6 mb-4">
                <div class="card stat-card stat-card-info">
                    <div class="card-body">
                        <div class="row no-gutters align-items-center">
                            <div class="col mr-2">
                                <div class="stat-label">TASKS</div>
                                <div class="stat-value">78%</div>
                                <div class="small text-danger">
                                    <i class="bi bi-arrow-down me-1"></i>
                                    3% decrease
                                </div>
                            </div>
                            <div class="col-auto">
                                <i class="bi bi-clipboard-check text-info" style="font-size: 2rem;"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="col-xl-3 col-md-6 mb-4">
                <div class="card stat-card stat-card-warning">
                    <div class="card-body">
                        <div class="row no-gutters align-items-center">
                            <div class="col mr-2">
                                <div class="stat-label">PENDING REQUESTS</div>
                                <div class="stat-value">18</div>
                                <div class="small text-success">
                                    <i class="bi bi-arrow-up me-1"></i>
                                    5% increase
                                </div>
                            </div>
                            <div class="col-auto">
                                <i class="bi bi-clock text-warning" style="font-size: 2rem;"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- Charts & Tables Row -->
        <div class="row">
            <!-- Area Chart -->
            <div class="col-xl-8 col-lg-7">
                <div class="card mb-4">
                    <div class="card-header">
                        <i class="bi bi-bar-chart me-1"></i>
                        Revenue Overview
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="revenueChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Pie Chart -->
            <div class="col-xl-4 col-lg-5">
                <div class="card mb-4">
                    <div class="card-header">
                        <i class="bi bi-pie-chart me-1"></i>
                        Traffic Sources
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="trafficChart"></canvas>
                        </div>
                        <div class="mt-4 text-center small">
                            <span class="me-3">
                                <i class="bi bi-circle-fill text-primary"></i> Direct
                            </span>
                            <span class="me-3">
                                <i class="bi bi-circle-fill text-success"></i> Social
                            </span>
                            <span>
                                <i class="bi bi-circle-fill text-info"></i> Referral
                            </span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- DataTables Row -->
        <div class="row">
            <div class="col-xl-6">
                <div class="card mb-4">
                    <div class="card-header">
                        <i class="bi bi-table me-1"></i>
                        Recent Orders
                    </div>
                    <div class="card-body">
                        <div class="table-responsive">
                            <table class="table table-hover">
                                <thead>
                                    <tr>
                                        <th>Order #</th>
                                        <th>Customer</th>
                                        <th>Status</th>
                                        <th>Amount</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr>
                                        <td>#ORD-001</td>
                                        <td>John Smith</td>
                                        <td><span class="badge bg-success">Completed</span></td>
                                        <td>$245.99</td>
                                    </tr>
                                    <tr>
                                        <td>#ORD-002</td>
                                        <td>Emma Johnson</td>
                                        <td><span class="badge bg-warning">Pending</span></td>
                                        <td>$128.50</td>
                                    </tr>
                                    <tr>
                                        <td>#ORD-003</td>
                                        <td>Michael Brown</td>
                                        <td><span class="badge bg-danger">Cancelled</span></td>
                                        <td>$67.99</td>
                                    </tr>
                                    <tr>
                                        <td>#ORD-004</td>
                                        <td>Sarah Davis</td>
                                        <td><span class="badge bg-success">Completed</span></td>
                                        <td>$499.99</td>
                                    </tr>
                                    <tr>
                                        <td>#ORD-005</td>
                                        <td>Robert Wilson</td>
                                        <td><span class="badge bg-info">Shipped</span></td>
                                        <td>$89.99</td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="col-xl-6">
                <div class="card mb-4">
                    <div class="card-header">
                        <i class="bi bi-list-task me-1"></i>
                        Task Progress
                    </div>
                    <div class="card-body">
                        <div class="mb-3">
                            <div class="d-flex justify-content-between mb-1">
                                <span>Dashboard Design</span>
                                <span>75%</span>
                            </div>
                            <div class="progress">
                                <div class="progress-bar bg-primary" role="progressbar" style="width: 75%" aria-valuenow="75" aria-valuemin="0" aria-valuemax="100"></div>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <div class="d-flex justify-content-between mb-1">
                                <span>Mobile App Development</span>
                                <span>60%</span>
                            </div>
                            <div class="progress">
                                <div class="progress-bar bg-success" role="progressbar" style="width: 60%" aria-valuenow="60" aria-valuemin="0" aria-valuemax="100"></div>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <div class="d-flex justify-content-between mb-1">
                                <span>Backend API</span>
                                <span>90%</span>
                            </div>
                            <div class="progress">
                                <div class="progress-bar bg-info" role="progressbar" style="width: 90%" aria-valuenow="90" aria-valuemin="0" aria-valuemax="100"></div>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <div class="d-flex justify-content-between mb-1">
                                <span>Database Migration</span>
                                <span>40%</span>
                            </div>
                            <div class="progress">
                                <div class="progress-bar bg-warning" role="progressbar" style="width: 40%" aria-valuenow="40" aria-valuemin="0" aria-valuemax="100"></div>
                            </div>
                        </div>
                        
                        <div class="mb-3">
                            <div class="d-flex justify-content-between mb-1">
                                <span>Testing & QA</span>
                                <span>30%</span>
                            </div>
                            <div class="progress">
                                <div class="progress-bar bg-danger" role="progressbar" style="width: 30%" aria-valuenow="30" aria-valuemin="0" aria-valuemax="100"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
<?= $this->endSection() ?>
