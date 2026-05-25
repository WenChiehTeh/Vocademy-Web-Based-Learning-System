function buildAudioUploader(wrap, index) {

    const audioUploader = document.getElementById('audioUploaderTemplate');
    wrap.innerHTML =audioUploader.innerHTML.replaceAll('__IDX__', index);

    initializeAudioUploader(index);
}

function initializeAudioUploader(index) {

    const input = document.getElementById(`fileAud_${index}`);
    const container = input.closest('.audio-uploader-container');
    const uploadBox = container.querySelector('.audio-upload-box');
    const playButton = document.getElementById(`audPlayBtn_${index}`);
    const audioElement = document.getElementById(`audEl_${index}`);

    uploadBox.addEventListener('click', function () {
        input.click();
    });

    input.addEventListener('change', function () {

        const file = this.files[0];
        if (!file) return;

        const validTypes = [
            'audio/mpeg',
            'audio/mp3',
            'audio/wav',
            'audio/x-wav',
            'audio/ogg',
            'audio/aac',
            'audio/x-aac',
            'audio/mp4',
            'audio/flac',
            'audio/x-flac'
        ];

        const validExts = [
            'mp3',
            'wav',
            'ogg',
            'aac',
            'flac',
            'm4a'
        ];

        const ext =
            file.name.split('.').pop().toLowerCase();

        if (validTypes.indexOf(file.type) < 0 && validExts.indexOf(ext) < 0) {
            alert('Please upload MP3, WAV, OGG, AAC and FLAC files only.');
            this.value = '';
            return;
        }

        if (file.size > 10485760) {
            alert('Maximum file size is 10 MB');
            this.value = '';
            return;
        }

        const audioUrl = URL.createObjectURL(file);
        audioElement.src = audioUrl;

        const chosen = document.getElementById(`audChosen_${index}`);
        const overlay = document.getElementById(`audOverlay_${index}`);
        const player = document.getElementById(`audPlayer_${index}`);

        document.getElementById(`audName_${index}`).textContent = file.name;
        document.getElementById(`audIdle_${index}`).classList.add('hidden');
        document.getElementById(`audPlayerName_${index}`).textContent = file.name;
        chosen.classList.remove('hidden');
        chosen.classList.add('flex');
        player.classList.remove('hidden');
        player.classList.add('flex');
        overlay.classList.remove('hidden');
        overlay.classList.add('flex');

        lucide.createIcons();
    });

    playButton.addEventListener('click', function (event) {
        event.stopPropagation();
        toggleAudPlay(index);
    });
}

function toggleAudPlay(index) {

    const audio = document.getElementById(`audEl_${index}`);
    const icon = document.getElementById(`audPlayIcon_${index}`);

    if (audio.paused) {
        audio.play();
        icon.setAttribute('data-lucide', 'pause');
    }
    else {
        audio.pause();
        icon.setAttribute('data-lucide', 'play');
    }

    lucide.createIcons();
}