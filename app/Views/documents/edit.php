<?= $this->extend('layouts/admin') ?>

<?= $this->section('content') ?>
<div class="container-fluid">
    <div class="row">
        <div class="col-md-12">
            <div class="card card-primary">
                <div class="card-header d-flex align-items-center justify-content-between">
                    <h3 class="h5 fw-bold mb-0">
                        <i class="fas fa-edit"></i>
                        Edit Document
                    </h3>
                    <a href="<?= site_url(route_to('document.index')) ?>" class="btn btn-primary"><i class="fas fa-arrow-left me-2"></i>Back to Documents</a>
                </div>
                
                <form action="<?= site_url('documents/update/' . $document->id) ?>" method="post" enctype="multipart/form-data" class="needs-validation" novalidate>
                    <?= csrf_field() ?>
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-8">
                                <!-- Document Number -->
                                <div class="form-group mb-3">
                                    <label for="document_number" class="form-label">Document Number <span class="text-danger">*</span></label>
                                    <input 
                                        type="text" 
                                        name="document_number" 
                                        id="document_number" 
                                        class="form-control <?= session('errors.document_number') ? 'is-invalid' : '' ?>" 
                                        value="<?= old('document_number', $document->document_number) ?>" 
                                    >                                 
                                    <?php if (session('errors.document_number')): ?>
                                        <div class="invalid-feedback">
                                            <?= session('errors.document_number') ?>
                                        </div>
                                    <?php endif; ?>
                                </div>

                                <!-- Title -->
                                <div class="form-group mb-3">
                                    <label for="title" class="form-label">Document Title <span class="text-danger">*</span></label>
                                    <input type="text" 
                                           name="title" 
                                           id="title" 
                                           class="form-control <?= session('errors.title') ? 'is-invalid' : '' ?>" 
                                           value="<?= old('title', $document->title) ?>" 
                                           required
                                           placeholder="Enter document title">
                                    <?php if (session('errors.title')): ?>
                                        <div class="invalid-feedback">
                                            <?= session('errors.title') ?>
                                        </div>
                                    <?php endif; ?>
                                </div>

                                <!-- Description -->
                                <div class="form-group mb-3">
                                    <label for="description" class="form-label">Description</label>
                                    <textarea 
                                        name="description" 
                                        id="description" 
                                        class="form-control <?= session('errors.description') ? 'is-invalid' : '' ?>" 
                                        rows="3" 
                                        placeholder="Enter document description"><?= old('description', $document->description) ?></textarea>
                                    <?php if (session('errors.description')): ?>
                                        <div class="invalid-feedback">
                                            <?= session('errors.description') ?>
                                        </div>
                                    <?php endif; ?>
                                </div>

                                <!-- Category -->
                                <div class="form-group mb-3">
                                    <label for="category_id" class="form-label">Category <span class="text-danger">*</span></label>
                                    <select name="category_id" 
                                            id="category_id" 
                                            class="form-select <?= session('errors.category_id') ? 'is-invalid' : '' ?>" 
                                            required>
                                        <option value="">Select Category</option>
                                        <?php foreach ($categories as $category): ?>
                                            <option value="<?= $category->id ?>" 
                                                <?= old('category_id', $document->category_id) == $category->id ? 'selected' : '' ?>>
                                                <?= esc($category->name) ?>
                                            </option>
                                        <?php endforeach; ?>
                                    </select>
                                    <?php if (session('errors.category_id')): ?>
                                        <div class="invalid-feedback">
                                            <?= session('errors.category_id') ?>
                                        </div>
                                    <?php endif; ?>
                                </div>

                                <!-- Category -->
                                <div class="form-group mb-3">
                                    <label for="sub_category_id" class="form-label">Category <span class="text-danger">*</span></label>
                                    <select name="sub_category_id" 
                                            id="sub_category_id" 
                                            class="form-select <?= session('errors.sub_category_id') ? 'is-invalid' : '' ?>" 
                                            required>
                                        <option value="">Select Sub Category</option>
                                        <?php foreach ($sub_categories as $category): ?>
                                            <option value="<?= $category->id ?>" 
                                                <?= old('sub_category_id', $document->sub_category_id) == $category->id ? 'selected' : '' ?>>
                                                <?= esc($category->name) ?>
                                            </option>
                                        <?php endforeach; ?>
                                    </select>
                                    <?php if (session('errors.sub_category_id')): ?>
                                        <div class="invalid-feedback">
                                            <?= session('errors.sub_category_id') ?>
                                        </div>
                                    <?php endif; ?>
                                </div>

                                <!-- Tags -->
                                <div class="form-group mb-3">
                                    <label for="tags" class="form-label">Tags</label>
                                    <input type="text" 
                                           name="tags" 
                                           id="tags" 
                                           class="form-control" 
                                           value="<?= old('tags', $document->tags) ?>" 
                                           placeholder="Enter tags separated by commas">
                                    <small class="form-text text-muted">
                                        Add relevant keywords separated by commas (e.g., Circular, Government Order, R.O.C, etc.)
                                    </small>
                                </div>
                            </div>

                            <div class="col-md-4">
                                <!-- Current File Info -->
                                <div class="card card-info">
                                    <div class="card-header">
                                        <h4 class="h6 fw-bold mb-0">
                                            <i class="fas fa-file me-2"></i>Current File
                                        </h4>
                                    </div>
                                    <div class="card-body text-center">
                                        <i class="<?= $document->getIcon() ?> fa-4x mb-3"></i>
                                        <p class="mb-1">
                                            <strong><?= esc($document->file_name) ?></strong>
                                        </p>
                                        <p class="text-muted mb-2">
                                            <?= $document->getFileSizeHuman() ?> • 
                                            <?= strtoupper($document->file_type) ?>
                                        </p>
                                        <p class="mb-2">
                                            Uploaded: <?= date('d M Y', strtotime($document->upload_date)) ?>
                                        </p>
                                        <a href="<?= site_url('documents/download/' . $document->id) ?>" 
                                           class="btn btn-sm btn-primary">
                                            <i class="fas fa-download"></i> Download
                                        </a>
                                    </div>
                                </div>

                                <!-- New File Upload (Optional) -->
                                <div class="form-group mb-3">
                                    <label for="document_file">Replace File (Optional)</label>
                                    <div class="custom-file">
                                        <input type="file" 
                                               name="document_file" 
                                               id="document_file" 
                                               class="custom-file-input" 
                                               accept=".pdf,.doc,.docx,.xls,.xlsx,.ppt,.pptx,.txt,.jpg,.jpeg,.png,.gif">
                                        <!-- <label class="custom-file-label" for="document_file">
                                            Choose new file...
                                        </label> -->
                                    </div>
                                    <small class="form-text text-danger">
                                        Leave empty to keep current file<br>
                                        Max size: 20MB<span class="me-2"></span> • Allowed formats: PDF
                                    </small>
                                </div>
                                    <!-- Access Level -->
                                <div class="form-group mb-3">
                                    <label for="access_level">Access Level</label>
                                    <select name="access_level" 
                                            id="access_level" 
                                            class="form-select">
                                        <option value="public" <?= old('access_level', $document->access_level) == 'public' ? 'selected' : '' ?>>Public (All users)</option>
                                        <option value="department" <?= old('access_level', $document->access_level) == 'department' ? 'selected' : '' ?>>
                                            Department Only
                                        </option>
                                        <option value="confidential" <?= old('access_level', $document->access_level) == 'confidential' ? 'selected' : '' ?>>
                                            Confidential (Managers & Admins only)
                                        </option>
                                    </select>
                                </div>
                            </div>
                        </div>

                        <!-- Metadata Section -->
                        <div class="row mt-3">
                            <div class="col-md-12">
                                <div class="card card-secondary">
                                    <div class="card-header">
                                        <h4 class="h5 fw-bold mb-0">
                                            <i class="fas fa-info-circle"></i>
                                            Document Metadata
                                        </h4>
                                    </div>
                                    <div class="card-body">
                                        <div class="row">
                                            <div class="col-md-3">
                                                <div class="form-group mb-3">
                                                    <label class="form-label">Word Count</label>
                                                    <input 
                                                        type="text" 
                                                        class="form-control" 
                                                        value="<?= $document->word_count ?? 0 ?>" 
                                                        readonly>
                                                </div>
                                            </div>
                                            <div class="col-md-3">
                                                <div class="form-group mb-3">
                                                    <label class="form-label">Uploaded By</label>
                                                    <input 
                                                        type="text" 
                                                        class="form-control" 
                                                        value="<?= $document->uploaded_by_name ?? 'Unknown' ?>" 
                                                        readonly>
                                                </div>
                                            </div>
                                            <div class="col-md-3">
                                                <div class="form-group mb-3">
                                                    <label class="form-label">Upload Date</label>
                                                    <input 
                                                        type="text" 
                                                        class="form-control" 
                                                        value="<?= date('d M Y H:i', strtotime($document->upload_date)) ?>" 
                                                        readonly>
                                                </div>
                                            </div>
                                            <div class="col-md-3">
                                                <div class="form-group mb-3">
                                                    <label class="form-label">Last Updated</label>
                                                    <input 
                                                        type="text" 
                                                        class="form-control" 
                                                        value="<?= date('d M Y H:i', strtotime($document->updated_at ?? $document->upload_date)) ?>" 
                                                        readonly>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card-footer">
                        <button type="submit" class="btn btn-primary">
                            <i class="fas fa-save"></i> Update Document
                        </button>
                        <a href="<?= site_url('documents/view/' . $document->id) ?>" class="btn btn-secondary">
                            <i class="fas fa-times"></i> Cancel
                        </a>
                        <a href="<?= site_url('documents') ?>" class="btn btn-warning">
                            <i class="fas fa-list"></i> Back to List
                        </a>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<?= $this->section('scripts') ?>
<script>
$(document).ready(function() {
    // Initialize Select2
    // $('#category_id').select2({
    //     theme: 'bootstrap4',
    //     placeholder: 'Select a category'
    // });

    // File input preview
    $('#document_file').on('change', function() {
        const file = this.files[0];
        const label = $(this).next('.custom-file-label');
        
        if (file) {
            label.text(file.name);
            
            // Update title if empty
            if (!$('#title').val()) {
                const title = file.name.replace(/\.[^/.]+$/, "")
                    .replace(/[_-]/g, ' ')
                    .replace(/\b\w/g, l => l.toUpperCase());
                $('#title').val(title);
            }
        } else {
            label.text('Choose new file...');
        }
    });

    // Form validation
    $('.needs-validation').on('submit', function(e) {
        if (!this.checkValidity()) {
            e.preventDefault();
            e.stopPropagation();
        }
        $(this).addClass('was-validated');
    });

    // Set minimum date for expiry date
    const today = new Date().toISOString().split('T')[0];
    $('#expiry_date').attr('min', today);

    // Initialize tooltips
    $('[data-toggle="tooltip"]').tooltip();
});
</script>

<style>
.card-info {
    border-color: #17a2b8;
}

.card-info .card-header {
    background-color: #17a2b8;
    color: white;
}

.form-group label {
    font-weight: 500;
}

.custom-file-label::after {
    content: "Browse";
}

.was-validated .form-control:invalid,
.was-validated .form-control.is-invalid {
    border-color: #dc3545;
}

.was-validated .custom-file-input:invalid ~ .custom-file-label,
.custom-file-input.is-invalid ~ .custom-file-label {
    border-color: #dc3545;
}
</style>
<?= $this->endSection() ?>

<?= $this->endSection() ?>