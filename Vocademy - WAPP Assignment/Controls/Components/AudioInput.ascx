<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="AudioInput.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Components.AudioInput" %>

<div class="audio-uploader" data-index="<%= Index %>">

    <input 
        type="file"
        id="fileAud_<%= Index %>"
        class="audio-input hidden"
        accept="audio/mpeg,audio/wav,audio/ogg" />

    <div class="audio-dropzone">
        <div class="audio-idle">
            <i data-lucide="music"></i>
            <p>Click to upload audio</p>
        </div>

        <div class="audio-selected hidden">
            <p class="audio-file-name"></p>
        </div>
    </div>

    <audio class="audio-player hidden"></audio>

</div>