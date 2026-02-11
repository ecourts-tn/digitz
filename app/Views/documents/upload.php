<?= $this->extend('layouts/admin') ?>

<?= $this->section('content') ?>
<div class="container-fluid">
    <div class="row">
        <div class="col-md-12">
            <div class="card card-primary">
                <div class="card-header">
                    <h3 class="h5 fw-bold mb-0">
                        <i class="fas fa-upload"></i>
                        Upload Document
                    </h3>
                </div>
                
                <form action="<?= site_url(route_to('document.upload_single')) ?>" method="post" enctype="multipart/form-data" class="needs-validation" novalidate>
                    <?= csrf_field() ?>
                    
                    <div class="card-body">
                        <!-- Document Details -->
                        <div class="row">
                            <div class="col-md-8">
                                <!-- Title -->
                                <div class="form-group mb-3">
                                    <label for="title" class="form-label">Document Title <span class="text-danger">*</span></label>
                                    <input 
                                        type="text" 
                                        name="title" 
                                        id="title" 
                                        class="form-control <?= session('errors.title') ? 'is-invalid' : '' ?>" 
                                        value="<?= old('title') ?>" 
                                        required
                                        placeholder="Enter document title"
                                    >
                                    <?php if (session('errors.title')): ?>
                                        <div class="invalid-feedback">
                                            <?= session('errors.title') ?>
                                        </div>
                                    <?php else: ?>
                                        <small class="form-text text-muted">
                                            Enter a descriptive title for the document
                                        </small>
                                    <?php endif; ?>
                                </div>

                                <!-- Description -->
                                <div class="form-group mb-3">
                                    <label for="description" class="form-label">Description</label>
                                    <textarea 
                                        name="description" 
                                        id="description" 
                                        class="form-control" 
                                        rows="3" 
                                        placeholder="Enter document description"><?= old('description') ?></textarea>
                                    <small class="form-text text-muted">
                                        Provide a brief description of the document
                                    </small>
                                </div>

                                
                                <!-- Tags -->
                                <div class="form-group mb-3">
                                    <label for="tags" class="form-label">Tags</label>
                                    <input 
                                        type="text" 
                                        name="tags" 
                                        id="tags" 
                                        class="form-control" 
                                        value="<?= old('tags') ?>" 
                                        placeholder="Enter tags separated by commas">
                                    <small class="form-text text-muted">
                                        Add relevant keywords separated by commas (e.g., Circular, Government Order, ROC, etc.)
                                    </small>
                                </div>
                                
                            </div>

                            <div class="col-md-4">
                                <!-- Category -->
                                <div class="form-group mb-3">
                                    <label for="category" class="form-label">Category <span class="text-danger">*</span></label>
                                    <select name="category" 
                                            id="category" 
                                            class="form-control select2 <?= session('errors.category') ? 'is-invalid' : '' ?>" 
                                            required>
                                        <option value="">Select Category</option>

                                    </select>
                                    <?php if (session('errors.category_id')): ?>
                                        <div class="invalid-feedback">
                                            <?= session('errors.category_id') ?>
                                        </div>
                                    <?php endif; ?>
                                </div>
                                <div class="form-group mb-3">
                                    <label for="sub_category" class="form-label">Sub Category <span class="text-danger">*</span></label>
                                    <select name="sub_category" 
                                            id="sub_category" 
                                            class="form-control select2 <?= session('errors.sub_category') ? 'is-invalid' : '' ?>" 
                                            required>
                                        <option value="">Select Category</option>

                                    </select>
                                    <?php if (session('errors.category_id')): ?>
                                        <div class="invalid-feedback">
                                            <?= session('errors.category_id') ?>
                                        </div>
                                    <?php endif; ?>
                                </div>
                                <!-- Access Level -->
                                <div class="form-group mb-3">
                                    <label for="access_level" class="form-label">Access Level</label>
                                    <select name="access_level" 
                                            id="access_level" 
                                            class="form-control">
                                        <option value="public" <?= old('access_level') == 'public' ? 'selected' : '' ?>>Public (All users)</option>
                                        <option value="section" <?= old('access_level') == 'section' || !old('access_level') ? 'selected' : '' ?>>
                                            Section Only
                                        </option>
                                        <option value="confidential" <?= old('access_level') == 'confidential' ? 'selected' : '' ?>>
                                            Confidential (Admins only)
                                        </option>
                                    </select>
                                    <small class="form-text text-muted">
                                        Control who can access this document
                                    </small>
                                </div>
                                
                                <!-- File Upload -->
                                <div class="form-group mb-3">
                                    <label for="document_file" class="form-label">Document File <span class="text-danger">*</span></label>
                                    <div class="custom-file">
                                        <input type="file" 
                                               name="document_file" 
                                               id="document_file" 
                                               class="custom-file-input <?= session('errors.document_file') ? 'is-invalid' : '' ?>" 
                                               required
                                               accept=".pdf">
                                        <!-- <label class="custom-file-label" for="document_file" id="file-label">
                                            Choose file...
                                        </label> -->
                                        <?php if (session('errors.document_file')): ?>
                                            <div class="invalid-feedback">
                                                <?= session('errors.document_file') ?>
                                            </div>
                                        <?php endif; ?>
                                    </div>
                                    <small class="form-text text-danger">
                                        Maximum file size: 20MB<span class="ms-3"></span>Allowed formats: PDF
                                    </small>
                                </div>

                                <!-- File Preview -->
                                <div class="form-group" id="file-preview" style="display: none;">
                                    <label>File Preview</label>
                                    <div class="text-center p-3 border rounded">
                                        <i class="fas fa-file fa-4x mb-2" id="file-icon"></i>
                                        <p class="mb-1" id="file-name"></p>
                                        <small class="text-muted" id="file-size"></small>
                                    </div>
                                </div>
                                
                            </div>
                        </div>

                        <!-- Additional Options -->
                        <div class="row mt-3">
                            <div class="col-md-12">
                                <div class="card card-secondary">
                                    <div class="card-header">
                                        <h3 class="h6 fw-bold mb-0">Additional Options</h3>
                                    </div>
                                    <div class="card-body">
                                        <div class="row">
                                            <div class="col-md-4">
                                                <div class="form-check">
                                                    <input type="checkbox" 
                                                           name="enable_versioning" 
                                                           id="enable_versioning" 
                                                           class="form-check-input" 
                                                           value="1" 
                                                           <?= old('enable_versioning') ? 'checked' : '' ?>>
                                                    <label class="form-check-label" for="enable_versioning">
                                                        Enable Version Control
                                                    </label>
                                                </div>
                                            </div>
                                            <div class="col-md-4">
                                                <div class="form-check">
                                                    <input type="checkbox" 
                                                           name="requires_approval" 
                                                           id="requires_approval" 
                                                           class="form-check-input" 
                                                           value="1"
                                                           <?= old('requires_approval') ? 'checked' : '' ?>>
                                                    <label class="form-check-label" for="requires_approval">
                                                        Requires Approval
                                                    </label>
                                                </div>
                                            </div>
                                            <div class="col-md-4">
                                                <div class="form-check">
                                                    <input type="checkbox" 
                                                           name="send_notification" 
                                                           id="send_notification" 
                                                           class="form-check-input" 
                                                           value="1" 
                                                           <?= old('send_notification') ? 'checked' : '' ?>>
                                                    <label class="form-check-label" for="send_notification">
                                                        Send Notification
                                                    </label>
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
                            <i class="fas fa-upload"></i> Upload Document
                        </button>
                        <button type="reset" class="btn btn-secondary">
                            <i class="fas fa-redo"></i> Reset
                        </button>
                        <a href="<?= site_url('documents') ?>" class="btn btn-warning">
                            <i class="fas fa-times"></i> Cancel
                        </a>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- Quick Upload Modal -->
<div class="modal fade" id="quickUploadModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">Quick Upload</h5>
                <button type="button" class="close" data-dismiss="modal">
                    <span>&times;</span>
                </button>
            </div>
            <form action="<?= site_url('documents/quick-upload') ?>" method="post" enctype="multipart/form-data">
                <?= csrf_field() ?>
                <div class="modal-body">
                    <div class="form-group">
                        <label for="quick_file">Select File</label>
                        <input type="file" name="quick_file" id="quick_file" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="quick_category">Category</label>
                        <select name="quick_category" id="quick_category" class="form-control">
                            <option value="">Default Category</option>
                            <?php foreach ($categories as $category): ?>
                                <option value="<?= $category->id ?>"><?= esc($category->name) ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-primary">Upload</button>
                </div>
            </form>
        </div>
    </div>
</div>

<?= $this->section('scripts') ?>
<script>
    $(document).ready(function() {
        // Initialize Select2
        $('#category_id').select2({
            theme: 'bootstrap4',
            placeholder: 'Select a category'
        });

        // File upload preview
        $('#document_file').on('change', function() {
            const file = this.files[0];
            const fileLabel = $('#file-label');
            const filePreview = $('#file-preview');
            const fileName = $('#file-name');
            const fileSize = $('#file-size');
            const fileIcon = $('#file-icon');
            
            if (file) {
                // Update file label
                fileLabel.text(file.name);
                
                // Show preview
                filePreview.show();
                fileName.text(file.name);
                fileSize.text(formatFileSize(file.size));
                
                // Set icon based on file type
                const extension = file.name.split('.').pop().toLowerCase();
                const icon = getFileIcon(extension);
                fileIcon.removeClass().addClass(icon);
            } else {
                filePreview.hide();
                fileLabel.text('Choose file...');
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

        // Auto-generate title from filename
        $('#document_file').on('change', function() {
            if (!$('#title').val()) {
                const fileName = this.files[0]?.name;
                if (fileName) {
                    // Remove extension and convert to title case
                    const title = fileName.replace(/\.[^/.]+$/, "")
                        .replace(/[_-]/g, ' ')
                        .replace(/\b\w/g, l => l.toUpperCase());
                    $('#title').val(title);
                }
            }
        });

        // Quick upload button
        $('#quickUploadBtn').on('click', function() {
            $('#quickUploadModal').modal('show');
        });

        // Set minimum date for expiry date
        const today = new Date().toISOString().split('T')[0];
        $('#expiry_date').attr('min', today);

        // Initialize tooltips
        $('[data-toggle="tooltip"]').tooltip();
    });

    // Helper functions
    function formatFileSize(bytes) {
        if (bytes === 0) return '0 Bytes';
        const k = 1024;
        const sizes = ['Bytes', 'KB', 'MB', 'GB'];
        const i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
    }

    function getFileIcon(extension) {
        const icons = {
            'pdf': 'fas fa-file-pdf text-danger',
            'doc': 'fas fa-file-word text-primary',
            'docx': 'fas fa-file-word text-primary',
            'xls': 'fas fa-file-excel text-success',
            'xlsx': 'fas fa-file-excel text-success',
            'ppt': 'fas fa-file-powerpoint text-warning',
            'pptx': 'fas fa-file-powerpoint text-warning',
            'txt': 'fas fa-file-alt text-secondary',
            'jpg': 'fas fa-file-image text-info',
            'jpeg': 'fas fa-file-image text-info',
            'png': 'fas fa-file-image text-info',
            'gif': 'fas fa-file-image text-info'
        };
        return icons[extension] || 'fas fa-file text-secondary';
    }

    // Drag and drop functionality
    let dropArea = document.getElementById('drop-area');

    ['dragenter', 'dragover', 'dragleave', 'drop'].forEach(eventName => {
        dropArea?.addEventListener(eventName, preventDefaults, false);
    });

    function preventDefaults(e) {
        e.preventDefault();
        e.stopPropagation();
    }

    ['dragenter', 'dragover'].forEach(eventName => {
        dropArea?.addEventListener(eventName, highlight, false);
    });

    ['dragleave', 'drop'].forEach(eventName => {
        dropArea?.addEventListener(eventName, unhighlight, false);
    });

    function highlight(e) {
        dropArea.classList.add('highlight');
    }

    function unhighlight(e) {
        dropArea.classList.remove('highlight');
    }

    dropArea?.addEventListener('drop', handleDrop, false);

    function handleDrop(e) {
        const dt = e.dataTransfer;
        const files = dt.files;
        handleFiles(files);
    }

    function handleFiles(files) {
        if (files.length > 0) {
            const fileInput = document.getElementById('document_file');
            const dataTransfer = new DataTransfer();
            dataTransfer.items.add(files[0]);
            fileInput.files = dataTransfer.files;
            
            // Trigger change event
            const event = new Event('change', { bubbles: true });
            fileInput.dispatchEvent(event);
        }
    }
</script>

<script>
$(document).ready(function(){
    $.ajax({
        url: "<?= site_url(route_to('api.categories')) ?>",
        type: "GET",
        dataType: "json",
        success:function(categories){
            $('#category').html('<option value="">Select categories</option>');
            $.each(categories, function(i, category){
                $('#category').append(`<option value="${category.id}">${category.name}</option>`);
            });
        }
    });
    $('#category').change(function(){
        var category = $(this).val();
        if(category){
            $.ajax({
                url: "<?= site_url(route_to('api.subcategories', 0)) ?>".replace('/0', '/' + category),
                type: "GET",
                dataType: "json",
                success:function(categories){
                    $('#sub_category').html('<option value="">Select sub-category</option>');
                    $.each(categories, function(i, category){
                        $('#sub_category').append(`<option value="${category.id}">${category.name}</option>`);
                    });
                }
            });
        }
    });
});
</script>
<?= $this->endSection() ?>

<style>
/* Drag and drop styles */
#drop-area {
    border: 2px dashed #ccc;
    border-radius: 5px;
    padding: 40px 20px;
    text-align: center;
    cursor: pointer;
    transition: all 0.3s;
}

#drop-area.highlight {
    border-color: #007bff;
    background-color: rgba(0, 123, 255, 0.05);
}

#drop-area p {
    margin: 0;
    color: #666;
}

#drop-area i {
    font-size: 48px;
    color: #ccc;
    margin-bottom: 15px;
}

/* File preview styles */
#file-preview .fa-file {
    font-size: 48px;
}

/* Validation styles */
.was-validated .form-control:invalid,
.was-validated .form-control.is-invalid {
    border-color: #dc3545;
}

.was-validated .custom-file-input:invalid ~ .custom-file-label,
.custom-file-input.is-invalid ~ .custom-file-label {
    border-color: #dc3545;
}

/* Select2 custom styles */
.select2-container--bootstrap4 .select2-selection--single {
    height: calc(2.25rem + 2px);
    padding: 0.375rem 0.75rem;
}

.select2-container--bootstrap4 .select2-selection--single .select2-selection__rendered {
    line-height: 1.5;
}

/* Responsive adjustments */
@media (max-width: 768px) {
    .card-header .card-title {
        font-size: 1.1rem;
    }
    
    .btn {
        margin-bottom: 5px;
        width: 100%;
    }
}
</style>

<?= $this->endSection() ?>