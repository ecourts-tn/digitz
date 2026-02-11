<?= $this->extend('layouts/admin') ?>

<?= $this->section('content') ?>
<div class="container-fluid">
    <div class="row">
        <div class="col-md-12">
            <div class="card card-primary">
                <div class="card-header d-flex align-items-center justify-content-between">
                    <h3 class="h5 fw-bold mb-0">
                        <i class="fas fa-file-import"></i>
                        Bulk Document Upload
                    </h3>
                    <a href="<?= site_url(route_to('document.index')) ?>" class="btn btn-primary"><i class="fas fa-arrow-left me-2"></i>Back</a>
                </div>
                
                <form action="<?= site_url('documents/bulk-upload') ?>" method="post" enctype="multipart/form-data" id="bulkUploadForm">
                    <?= csrf_field() ?>
                    
                    <div class="card-body">
                        <div class="row">
                            <div class="col-md-7">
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
                                <!-- Access Level -->
                                <div class="form-group">
                                    <label for="access_level" class="form-label">Access Level</label>
                                    <select name="access_level" 
                                            id="access_level" 
                                            class="form-control">
                                            <option value="public">Public (All users)</option>
                                            <option value="department">Section Only</option>
                                            <option value="confidential">Confidential (Admins only)</option>
                                    </select>
                                </div>
                            </div>

                            <div class="col-md-5">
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
                                <!-- File Upload Area -->
                                <div class="form-group">
                                    <label>Upload Files <span class="text-danger">*</span></label>
                                    <div class="drop-area" id="drop-area">
                                        <i class="fas fa-cloud-upload-alt fa-3x mb-3"></i>
                                        <p>Drag & drop files here or click to browse</p>
                                        <input type="file" 
                                               name="documents[]" 
                                               id="documents" 
                                               class="d-none" 
                                               multiple 
                                               accept=".pdf,.doc,.docx,.xls,.xlsx,.ppt,.pptx,.txt,.jpg,.jpeg,.png,.gif">
                                        <button type="button" class="btn btn-primary mt-3" id="browse-btn">
                                            <i class="fas fa-folder-open"></i> Browse Files
                                        </button>
                                    </div>
                                    <small class="form-text text-danger">
                                        Maximum 20 files at once, 20MB per file
                                    </small>
                                </div>
                            </div>
                        </div>

                        <!-- Selected Files -->
                        <div class="row mt-4">
                            <div class="col-md-12">
                                <div class="card card-secondary">
                                    <div class="card-header">
                                        <h4 class="h5 fw-bold mb-0">
                                            <i class="fas fa-file"></i>
                                            Selected Files
                                            <span class="badge badge-light ml-2" id="file-count">0</span>
                                        </h4>
                                    </div>
                                    <div class="card-body">
                                        <div class="table-responsive">
                                            <table class="table" id="file-list">
                                                <thead>
                                                    <tr>
                                                        <th width="50">#</th>
                                                        <th>File Name</th>
                                                        <th>Size</th>
                                                        <th>Type</th>
                                                        <th>Status</th>
                                                        <th width="100">Action</th>
                                                    </tr>
                                                </thead>
                                                <tbody id="files-tbody">
                                                    <!-- Files will be listed here -->
                                                </tbody>
                                            </table>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Upload Progress -->
                        <div class="row mt-2" id="progress-section" style="display: none;">
                            <div class="col-md-12">
                                <div class="card card-info">
                                    <div class="card-header">
                                        <h4 class="h5 fw-bold mb-0">
                                            <i class="fas fa-tasks"></i>
                                            Upload Progress
                                        </h4>
                                    </div>
                                    <div class="card-body">
                                        <div class="progress-group">
                                            <div class="progress">
                                                <div class="progress-bar progress-bar-striped progress-bar-animated" 
                                                     role="progressbar" 
                                                     id="upload-progress" 
                                                     style="width: 0%">
                                                    0%
                                                </div>
                                            </div>
                                            <div class="progress-text mt-2">
                                                <span id="progress-status">Waiting to start...</span>
                                                <span class="float-right" id="progress-detail">0/0 files</span>
                                            </div>
                                        </div>
                                        <div id="upload-results" class="mt-3"></div>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card-footer">
                        <button type="submit" class="btn btn-primary" id="upload-btn" disabled>
                            <i class="fas fa-upload"></i> Start Upload
                        </button>
                        <button type="reset" class="btn btn-secondary" id="reset-btn">
                            <i class="fas fa-redo"></i> Clear All
                        </button>
                        <a href="<?= site_url('documents') ?>" class="btn btn-default">
                            <i class="fas fa-times"></i> Cancel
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
    $('#category_id').select2({
        theme: 'bootstrap4'
    });

    const dropArea = document.getElementById('drop-area');
    const fileInput = document.getElementById('documents');
    const browseBtn = document.getElementById('browse-btn');
    const uploadBtn = document.getElementById('upload-btn');
    const resetBtn = document.getElementById('reset-btn');
    const filesTbody = document.getElementById('files-tbody');
    const fileCount = document.getElementById('file-count');
    const progressSection = document.getElementById('progress-section');
    const uploadProgress = document.getElementById('upload-progress');
    const progressStatus = document.getElementById('progress-status');
    const progressDetail = document.getElementById('progress-detail');
    const uploadResults = document.getElementById('upload-results');

    let files = [];
    let uploadInProgress = false;

    // Browse button click
    browseBtn.addEventListener('click', () => {
        fileInput.click();
    });

    // File input change
    fileInput.addEventListener('change', handleFiles);

    // Drag and drop functionality
    ['dragenter', 'dragover', 'dragleave', 'drop'].forEach(eventName => {
        dropArea.addEventListener(eventName, preventDefaults, false);
    });

    function preventDefaults(e) {
        e.preventDefault();
        e.stopPropagation();
    }

    ['dragenter', 'dragover'].forEach(eventName => {
        dropArea.addEventListener(eventName, highlight, false);
    });

    ['dragleave', 'drop'].forEach(eventName => {
        dropArea.addEventListener(eventName, unhighlight, false);
    });

    function highlight() {
        dropArea.classList.add('highlight');
    }

    function unhighlight() {
        dropArea.classList.remove('highlight');
    }

    dropArea.addEventListener('drop', handleDrop, false);

    function handleDrop(e) {
        const dt = e.dataTransfer;
        const newFiles = dt.files;
        handleFiles({ target: { files: newFiles } });
    }

    function handleFiles(e) {
        const newFiles = Array.from(e.target.files);
        
        // Filter out duplicates by name
        const existingFileNames = files.map(f => f.name);
        const uniqueNewFiles = newFiles.filter(file => !existingFileNames.includes(file.name));
        
        // Check file size
        const oversizedFiles = uniqueNewFiles.filter(file => file.size > 10 * 1024 * 1024);
        
        if (oversizedFiles.length > 0) {
            alert(`The following files exceed 10MB limit:\n${oversizedFiles.map(f => f.name).join('\n')}`);
            return;
        }
        
        // Add to files array
        files = [...files, ...uniqueNewFiles];
        
        // Update UI
        updateFileList();
        
        // Reset file input
        fileInput.value = '';
    }

    function updateFileList() {
        filesTbody.innerHTML = '';
        
        files.forEach((file, index) => {
            const row = document.createElement('tr');
            row.innerHTML = `
                <td>${index + 1}</td>
                <td>
                    <i class="${getFileIcon(file.name)} mr-2"></i>
                    ${file.name}
                </td>
                <td>${formatFileSize(file.size)}</td>
                <td>${file.type || getFileType(file.name)}</td>
                <td><span class="badge badge-info">Pending</span></td>
                <td>
                    <button type="button" class="btn btn-sm btn-danger" onclick="removeFile(${index})">
                        <i class="fas fa-trash"></i>
                    </button>
                </td>
            `;
            filesTbody.appendChild(row);
        });
        
        // Update file count
        fileCount.textContent = files.length;
        
        // Enable/disable upload button
        uploadBtn.disabled = files.length === 0;
        
        // Show/hide progress section
        if (files.length > 0) {
            progressSection.style.display = 'block';
        } else {
            progressSection.style.display = 'none';
        }
    }

    // Form submission
    $('#bulkUploadForm').on('submit', function(e) {
        e.preventDefault();
        
        if (files.length === 0) {
            alert('Please select files to upload');
            return;
        }
        
        if (uploadInProgress) {
            alert('Upload already in progress');
            return;
        }
        
        // Disable controls
        uploadInProgress = true;
        uploadBtn.disabled = true;
        resetBtn.disabled = true;
        browseBtn.disabled = true;
        
        // Create FormData
        const formData = new FormData(this);
        files.forEach((file, index) => {
            formData.append(`documents[${index}]`, file);
        });
        
        // Initialize progress
        uploadProgress.style.width = '0%';
        uploadProgress.textContent = '0%';
        progressStatus.textContent = 'Starting upload...';
        progressDetail.textContent = `0/${files.length} files`;
        uploadResults.innerHTML = '';
        
        // Perform upload using AJAX
        $.ajax({
            url: $(this).attr('action'),
            type: 'POST',
            data: formData,
            contentType: false,
            processData: false,
            xhr: function() {
                const xhr = new XMLHttpRequest();
                
                // Upload progress
                xhr.upload.addEventListener('progress', function(e) {
                    if (e.lengthComputable) {
                        const percentComplete = Math.round((e.loaded / e.total) * 100);
                        uploadProgress.style.width = percentComplete + '%';
                        uploadProgress.textContent = percentComplete + '%';
                        progressStatus.textContent = 'Uploading files...';
                        progressDetail.textContent = `${e.loaded}/${e.total} bytes`;
                    }
                }, false);
                
                return xhr;
            },
            success: function(response) {
                if (response.success) {
                    // Show success message
                    uploadResults.html(`
                        <div class="alert alert-success">
                            <h5><i class="fas fa-check-circle"></i> Upload Complete!</h5>
                            <p>${response.message}</p>
                            <ul class="mb-0">
                                <li>Successfully uploaded: ${response.success_count} files</li>
                                <li>Failed: ${response.error_count} files</li>
                            </ul>
                        </div>
                    `);
                    
                    if (response.errors && response.errors.length > 0) {
                        const errorList = response.errors.map(err => `<li>${err}</li>`).join('');
                        uploadResults.append(`
                            <div class="alert alert-warning mt-2">
                                <h6>Failed Files:</h6>
                                <ul class="mb-0">${errorList}</ul>
                            </div>
                        `);
                    }
                    
                    // Reset form after 3 seconds
                    setTimeout(() => {
                        resetForm();
                        window.location.href = '<?= site_url('documents') ?>';
                    }, 3000);
                } else {
                    uploadResults.html(`
                        <div class="alert alert-danger">
                            <h5><i class="fas fa-exclamation-circle"></i> Upload Failed!</h5>
                            <p>${response.message}</p>
                        </div>
                    `);
                    
                    // Re-enable controls
                    uploadInProgress = false;
                    uploadBtn.disabled = false;
                    resetBtn.disabled = false;
                    browseBtn.disabled = false;
                }
            },
            error: function(xhr, status, error) {
                uploadResults.html(`
                    <div class="alert alert-danger">
                        <h5><i class="fas fa-exclamation-circle"></i> Upload Error!</h5>
                        <p>An error occurred during upload: ${error}</p>
                    </div>
                `);
                
                // Re-enable controls
                uploadInProgress = false;
                uploadBtn.disabled = false;
                resetBtn.disabled = false;
                browseBtn.disabled = false;
            }
        });
    });

    // Reset button
    resetBtn.addEventListener('click', resetForm);

    function resetForm() {
        files = [];
        updateFileList();
        uploadInProgress = false;
        uploadBtn.disabled = true;
        resetBtn.disabled = false;
        browseBtn.disabled = false;
        progressSection.style.display = 'none';
        uploadResults.innerHTML = '';
        $('#bulkUploadForm')[0].reset();
        $('#category_id').val('').trigger('change');
    }

    // Remove file function (needs to be global for onclick)
    window.removeFile = function(index) {
        if (!uploadInProgress) {
            files.splice(index, 1);
            updateFileList();
        }
    };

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

// Helper functions
function formatFileSize(bytes) {
    if (bytes === 0) return '0 Bytes';
    const k = 1024;
    const sizes = ['Bytes', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
}

function getFileIcon(filename) {
    const extension = filename.split('.').pop().toLowerCase();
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

function getFileType(filename) {
    const extension = filename.split('.').pop().toLowerCase();
    return extension.toUpperCase() + ' File';
}
</script>
<?= $this->endSection(); ?>
<style>
/* Drag and drop styles */
.drop-area {
    border: 3px dashed #ccc;
    border-radius: 10px;
    padding: 40px 20px;
    text-align: center;
    cursor: pointer;
    transition: all 0.3s;
    background-color: #f8f9fa;
}

.drop-area.highlight {
    border-color: #007bff;
    background-color: rgba(0, 123, 255, 0.05);
}

.drop-area p {
    margin: 0;
    color: #666;
    font-size: 1.1rem;
}

.drop-area i {
    color: #6c757d;
}

/* Progress bar */
.progress {
    height: 25px;
    border-radius: 5px;
}

.progress-bar {
    border-radius: 5px;
}

.progress-text {
    font-size: 0.9rem;
    color: #6c757d;
}

/* File list table */
#file-list th {
    border-top: none;
    background-color: #f8f9fa;
}

#file-list td {
    vertical-align: middle;
}

/* Responsive */
@media (max-width: 768px) {
    .drop-area {
        padding: 20px 10px;
    }
    
    .drop-area p {
        font-size: 1rem;
    }
}
</style>
<?= $this->endSection() ?>