function initializeImageUploader(index) {

    const input = document.getElementById(`fileImg_${index}`);
    const container = input.closest('.image-uploader-container');
    const uploadBox = container.querySelector('.image-upload-box');

    uploadBox.addEventListener('click', function () {
        input.click();
    });

    input.addEventListener('change', function () {
        const file = this.files[0];

        if (!file) return;

        if (!validateImage(file)) {
            this.value = '';
            return;
        }

        previewImage(file, index);
    });
}

function validateImage(file) {

    const validTypes = [
        'image/jpeg',
        'image/png',
        'image/gif'
    ];

    const isValid = validTypes.includes(file.type);

    if (!isValid) {
        alert('Please upload JPG, PNG or GIF files only');
        return isValid;
    }

    if (file.size > 10485760) {
        alert('Maximum file size is 10 MB');
        return false;
    }

    return true;
}

function previewImage(file, index) {

    const reader = new FileReader();

    reader.onload = function (event) {
        const preview = document.getElementById(`imgPreview_${index}`);
        const empty = document.getElementById(`imgEmpty_${index}`);

        preview.src = event.target.result;
        preview.classList.remove('hidden');
        empty.classList.add('hidden');
    };

    reader.readAsDataURL(file);
}