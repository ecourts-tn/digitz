<?= $this->extend('layouts/admin') ?>

<?= $this->section('content') ?>

<div class="container-fluid">
    <div class="row">
        <div class="col-md-12">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h3 class="h5 fw-bold">Documents Management</h3>
                    <div>
                        <a href="<?= site_url(route_to('document.upload_single')) ?>" class="btn btn-primary">
                            <i class="fas fa-upload"></i> Upload Document
                        </a>
                        <a href="<?= site_url(route_to('document.bulk_upload')) ?>" class="btn btn-success">
                            <i class="fas fa-file-import"></i> Bulk Upload
                        </a>
                    </div>
                </div>
               
                <div class="card-body">
                    <!-- Search Form -->
                    <form method="get" class="mb-4">
                        <div class="row">
                            <div class="col-md-3">
                                <input type="text" name="search" class="form-control" placeholder="Search..." 
                                       value="<?= $filters['search'] ?? '' ?>">
                            </div>
                            <div class="col-md-2">
                                <select name="category" class="form-control">
                                    <option value="">All Categories</option>
                                    <?php foreach ($categories as $cat): ?>
                                        <option value="<?= $cat->id ?>" 
                                            <?= ($filters['category'] ?? '') == $cat->id ? 'selected' : '' ?>>
                                            <?= $cat->name ?>
                                        </option>
                                    <?php endforeach; ?>
                                </select>
                            </div>
                            <div class="col-md-2">
                                <input type="date" name="date_from" class="form-control" 
                                       value="<?= $filters['date_from'] ?? '' ?>" placeholder="From Date">
                            </div>
                            <div class="col-md-2">
                                <input type="date" name="date_to" class="form-control" 
                                       value="<?= $filters['date_to'] ?? '' ?>" placeholder="To Date">
                            </div>
                            <div class="col-md-2">
                                <select name="perPage" class="form-control">
                                    <option value="10" <?= ($filters['perPage'] ?? 20) == 10 ? 'selected' : '' ?>>10 per page</option>
                                    <option value="20" <?= ($filters['perPage'] ?? 20) == 20 ? 'selected' : '' ?>>20 per page</option>
                                    <option value="50" <?= ($filters['perPage'] ?? 20) == 50 ? 'selected' : '' ?>>50 per page</option>
                                </select>
                            </div>
                            <div class="col-md-1">
                                <button type="submit" class="btn btn-primary w-100">
                                    <i class="fas fa-search"></i>
                                </button>
                            </div>
                        </div>
                    </form>
                    
                    <!-- Documents Table -->
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th width="600">Document</th>
                                    <th>Category</th>
                                    <th>Upload Date</th>
                                    <th>Size</th>
                                    <th>Access</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($documents as $index => $doc): ?>
                                    <tr>
                                        <td><?= $index + 1 + (($pager['page'] - 1) * $pager['perPage']) ?></td>
                                        <td>
                                            <div class="d-flex align-items-center">
                                                <i class="<?= $doc->getIcon() ?> fa-2x mr-3"></i>
                                                <div>
                                                    <strong><?= esc($doc->title) ?></strong><br>
                                                    <?php if(isset($filters['search']) && !empty($filters['search']) && !empty($doc->metadata)): ?>
                                                    <small><?= highlightSnippet($doc->metadata, $filters['search']) ?></small>
                                                    <?php endif; ?>
                                                    <small class="text-muted"><?= $doc->document_number ?></small>
                                                </div>
                                            </div>
                                        </td>
                                        <td><?= $doc->category_id ?? 'N/A' ?></td>
                                        <td><?= date('d M Y', strtotime($doc->upload_date)) ?></td>
                                        <td><?= $doc->getFileSizeHuman() ?></td>
                                        <td>
                                            <span class="badge bg-<?= 
                                                $doc->access_level == 'public' ? 'success' : 
                                                ($doc->access_level == 'department' ? 'warning' : 'danger') ?>">
                                                <?= ucfirst($doc->access_level) ?>
                                            </span>
                                        </td>
                                        <td>
                                            <div class="btn-group btn-group-sm">
                                                <a href="<?= site_url('documents/view/' . $doc->id) ?>" 
                                                   class="btn btn-info" title="View">
                                                    <i class="fas fa-eye"></i>
                                                </a>
                                                <a href="<?= site_url('documents/download/' . $doc->id) ?>" 
                                                   class="btn btn-success" title="Download">
                                                    <i class="fas fa-download"></i>
                                                </a>
                                                <?php #if (user()->can('edit_document')): ?>
                                                    <a href="<?= site_url('documents/edit/' . $doc->id) ?>" 
                                                       class="btn btn-warning" title="Edit">
                                                        <i class="fas fa-edit"></i>
                                                    </a>
                                                <?php #endif; ?>
                                                <?php #if (user()->can('delete_document')): ?>
                                                    <button type="button" class="btn btn-danger delete-document" 
                                                            data-id="<?= $doc->id ?>" title="Delete">
                                                        <i class="fas fa-trash"></i>
                                                    </button>
                                                <?php #endif; ?>
                                            </div>
                                        </td>
                                    </tr>
                                <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                    
                    <!-- Pagination -->
                    <?php if ($pager['total'] > $pager['perPage']): ?>
                        <nav>
                            <ul class="pagination justify-content-center">
                                <?php
                                $totalPages = ceil($pager['total'] / $pager['perPage']);
                                $currentPage = $pager['page'];
                                $url = current_url() . '?' . http_build_query($filters);
                                
                                // Previous button
                                if ($currentPage > 1): ?>
                                    <li class="page-item">
                                        <a class="page-link" href="<?= $url ?>&page=<?= $currentPage - 1 ?>">
                                            Previous
                                        </a>
                                    </li>
                                <?php endif;
                                
                                // Page numbers
                                for ($i = 1; $i <= $totalPages; $i++):
                                    if ($i == $currentPage): ?>
                                        <li class="page-item active">
                                            <span class="page-link"><?= $i ?></span>
                                        </li>
                                    <?php else: ?>
                                        <li class="page-item">
                                            <a class="page-link" href="<?= $url ?>&page=<?= $i ?>">
                                                <?= $i ?>
                                            </a>
                                        </li>
                                    <?php endif;
                                endfor;
                                
                                // Next button
                                if ($currentPage < $totalPages): ?>
                                    <li class="page-item">
                                        <a class="page-link" href="<?= $url ?>&page=<?= $currentPage + 1 ?>">
                                            Next
                                        </a>
                                    </li>
                                <?php endif; ?>
                            </ul>
                        </nav>
                    <?php endif; ?>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Delete Confirmation Modal -->
<div class="modal fade" id="deleteModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Confirm Delete</h5>
                <button type="button" class="close" data-dismiss="modal">
                    <span>&times;</span>
                </button>
            </div>
            <div class="modal-body">
                Are you sure you want to delete this document? This action cannot be undone.
            </div>
            <div class="modal-footer">
                <form id="deleteForm" method="post">
                    <?= csrf_field() ?>
                    <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-danger">Delete</button>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
document.addEventListener('DOMContentLoaded', function() {
    // Delete document
    document.querySelectorAll('.delete-document').forEach(button => {
        button.addEventListener('click', function() {
            const docId = this.dataset.id;
            const form = document.getElementById('deleteForm');
            form.action = `<?= site_url('documents/delete/') ?>${docId}`;
            $('#deleteModal').modal('show');
        });
    });
});
</script>
<?= $this->endSection() ?>