<%@ Page Title="Create Quiz" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="Create.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Quizzes.Create" %>

<%@ Register Src="~/Controls/Components/Select.ascx" TagPrefix="Component" TagName="Select" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<%-- 1shot JSON --%>
<asp:HiddenField ID="QuestionsJson" runat="server" />

<div class="max-w-3xl mx-auto py-10 px-4 space-y-8">

    <%-- ── Page header ── --%>
    <div
        class="
            p-6 space-y-1
            bg-[var(--bg-light)]
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow
        "
    >
        <h1 class="text-2xl font-bold text-[var(--text)]">Create a Quiz</h1>
        <p class="text-sm text-[var(--text-muted)]">Fill in the your questions and answers below to create your quiz.</p>
    </div>

    <%-- ── Server message ── --%>
    <div id="pageErrorBanner" class="hidden items-center gap-2 px-4 py-3 rounded-[var(--square)] text-sm text-[var(--bg-light)] font-semibold bg-[var(--danger)]">
        <i data-lucide="alert-circle" width="15" height="15" class="shrink-0"></i>
        <span id="pageErrorText"></span>
    </div>

    <%-- ── Quiz meta ── --%>
    <div
        class="
            p-6 space-y-4
            bg-gradient
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow
        "
    >

        <h2 class="text-md font-semibold text-[var(--text-muted)] uppercase tracking-widest">Quiz Details</h2>

        <div class="space-y-1">
            <label class="text-sm font-medium text-[var(--text)]">Title <span class="text-[var(--danger)]">*</span></label>
            <asp:TextBox
                runat="server"
                ID="QuizTitle"
                MaxLength="120"
                placeholder="Basic Japanese"
                CssClass="
                    w-full 
                    px-3 py-2 
                    rounded-[var(--square)] border border-[var(--border)] 
                    bg-[var(--bg-light)] text-[var(--text)] text-sm 
                    input-field transition
                " 
            />
        </div>

        <div class="flex flex-row gap-3">
            <div class="flex-1 space-y-1">
                <label class="text-sm font-medium text-[var(--text)]">Language<span class="text-[var(--danger)]">*</span></label>
                <Component:Select
                    runat="server"
                    ID="LanguageInput"
                    CssClass="
                        w-full 
                        px-3 py-2 
                        rounded-[var(--square)] border border-[var(--border)] 
                        bg-[var(--bg-light)] text-[var(--text)] text-sm 
                        input-field transition
                    " 
                />
            </div>

            <div class="flex-1 space-y-1">
                <label class="text-sm font-medium text-[var(--text)]">Difficulty<span class="text-[var(--danger)]">*</span></label>
                <Component:Select
                    runat="server"
                    ID="DifficultyInput"
                    CssClass="
                        w-full 
                        px-3 py-2 
                        rounded-[var(--square)] border border-[var(--border)] 
                        bg-[var(--bg-light)] text-[var(--text)] text-sm 
                        input-field transition
                    " 
                />
            </div>
        </div>

        <div class="space-y-1">
            <label class="text-sm font-medium text-[var(--text)]">Description</label>
            <asp:TextBox
                runat="server"
                ID="QuizDescription"
                TextMode="MultiLine"
                Rows="3"
                placeholder="Test your understanding of common Japanese greetings used in daily conversations."
                CssClass="
                    w-full 
                    px-3 py-2 
                    rounded-[var(--square)] border border-[var(--border)] 
                    bg-[var(--bg-light)] text-[var(--text)] text-sm 
                    input-field transition resize-none
                " 
            />
        </div>

    </div>

    <%-- ── Questions list ── --%>
    <div id="questionsList" class="space-y-4"></div>

    <%-- ── Add question button ── --%>
    <button
        type="button"
        onclick="addQuestion()"
        class="
            flex items-center justify-center gap-2
            w-full
            py-3
            rounded-[var(--radius)] border-2 border-dashed border-[var(--primary)] hover:border-[var(--secondary)] 
            text-[var(--primary)] text-sm font-medium hover:text-[var(--secondary)]
            transition-colors
        ">
        <i data-lucide="plus-circle" width="18" height="18"></i>
        Add Question
    </button>

    <%-- ── Submit ── --%>
    <div class="flex justify-end gap-3 pt-2">
        <asp:LinkButton
            runat="server"
            ID="SubmitBtn"
            OnClick="SubmitBtn_Click"
            OnClientClick="return prepareSubmit()"
            CssClass="
                w-full
                py-3
                inline-flex items-center justify-center gap-2

                bg-[var(--primary)] hover:bg-[var(--secondary)]

                font-semibold text-sm text-[var(--bg-light)]

                shadow-l rounded-[var(--radius)]

                border-0 border-t-1 border-t-[var(--highlight)]

                cursor-pointer transition
            "
        >

            <i data-lucide="plus" width="18" height="18"></i>

            <span>
                Create Quiz
            </span>

        </asp:LinkButton>
    </div>

</div>

<%-- Question card template --%>
<template id="questionTemplate">
    <div
        data-index=""
        class="
            question-card
            bg-gradient
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow overflow-hidden
        "
    >

        <%-- Card header --%>
        <div 
            class="
                flex justify-between items-center 
                px-5 py-3 
                bg-[var(--bg-light)]
                box-shadow
            "
        >
            <span 
                class="
                    question-label
                    text-xs font-semibold text-[var(--text-muted)] uppercase tracking-widest 
                "
            >
                Question 1
            </span>
            <div class="flex items-center gap-2">

                <%-- Type switcher --%>
                <div class="flex rounded-lg overflow-hidden border border-[var(--border)] text-xs font-medium depth-shadow">
                    <button type="button" data-type="text"
                        class="px-3 py-1 type-btn active-type transition"
                        onclick="switchType(this, 'text')">Text</button>
                    <button type="button" data-type="image"
                        class="px-3 py-1 type-btn transition border-l border-[var(--border)]"
                        onclick="switchType(this, 'image')">Image</button>
                    <button type="button" data-type="audio"
                        class="px-3 py-1 type-btn transition border-l border-[var(--border)]"
                        onclick="switchType(this, 'audio')">Audio</button>
                </div>

                <%-- Remove question --%>
                <button 
                    type="button"
                    onclick="removeQuestion(this)"
                    class="
                        flex justify-center items-center
                        w-7 h-7
                        hover:border hover:border-dashed hover:border-[var(--danger)]
                        text-[var(--danger)] hover:text-[var(--danger)]
                        rounded-[var(--square)]
                        transition
                    "
                >
                    <i data-lucide="x" width="15" height="15"></i>
                </button>

            </div>
        </div>

        <%-- Card body --%>
        <div class="p-5 space-y-4">

            <%-- Inline error banner — hidden until JS shows it --%>
            <div class="question-error hidden items-center gap-2 px-4 py-3 rounded-[var(--square)] text-sm text-[var(--bg-light)] font-semibold bg-[var(--danger)]">
                <i data-lucide="alert-circle" width="15" height="15" class="shrink-0"></i>
                <span class="question-error-text"></span>
            </div>

            <%-- TEXT input --%>
            <div class="type-panel" data-panel="text">
                <label class="text-sm font-medium text-[var(--text)] mb-1 block">Question Text <span class="text-[var(--danger)]">*</span></label>
                <textarea
                    rows="2"
                    placeholder="Enter your question..."
                    class="question-text w-full px-3 py-2 rounded-[var(--square)] border border-[var(--border)] bg-[var(--bg-light)] text-[var(--text)] text-sm focus:outline-none focus:border-[var(--primary)] input-field transition resize-none"></textarea>
            </div>

            <%-- IMAGE input --%>
            <div class="type-panel hidden" data-panel="image">
                <div class="image-uploader-wrap"></div>
                <input type="text" placeholder="Caption (optional)"
                    class="image-caption mt-3 w-full px-3 py-2 rounded-[var(--square)] border border-[var(--border)] bg-[var(--bg-light)] text-[var(--text)] text-sm focus:outline-none focus:border-[var(--primary)] input-field transition" />
            </div>

            <%-- AUDIO input --%>
            <div class="type-panel hidden" data-panel="audio">
                <div class="audio-uploader-wrap"></div>
                <input type="text" placeholder="Caption (optional)"
                    class="audio-caption mt-3 w-full px-3 py-2 rounded-[var(--square)] border border-[var(--border)] bg-[var(--bg-light)] text-[var(--text)] text-sm focus:outline-none focus:border-[var(--primary)] input-field transition" />
            </div>

            <%-- Choices --%>
            <div class="space-y-4">
                <label class="text-sm font-medium text-[var(--text)] block">Answer Choices <span class="text-[var(--danger)]">*</span></label>
                <div class="choices-list space-y-2"></div>
                <button 
                    type="button"
                    onclick="addChoice(this)"
                    class="
                        flex items-center gap-1
                        mt-1 p-2
                        bg-[var(--primary)] hover:bg-[var(--secondary)]
                        text-xs text-[var(--bg-light)] font-medium
                        box-shadow rounded-[var(--radius)]
                        border-0 border-t-1 border-t-[var(--highlight)] cursor-pointer transition
                    "
                >
                    <i data-lucide="plus" width="13" height="13"></i> Add choice
                </button>
            </div>

        </div>
    </div>
</template>

    <div id="templateStorage" class="hidden"></div>

<%-- ── Choice row template ── --%>
<template id="choiceTemplate">
    <div class="choice-row flex items-center gap-2">
        <%-- Radio button to choose correct answer --%>
        <input 
            type="radio"
            name="correct-placeholder"
            class="correct-radio shrink-0 accent-[var(--primary)] w-4 h-4 cursor-pointer"
            title="Mark as correct answer" 
        />
        <%-- Actual choice text --%>
        <input
            type="text"
            placeholder="Option..."
            class="
                choice-text
                flex-1 
                px-3 py-2 
                bg-[var(--bg-light)] text-[var(--text)] 
                border border-[var(--border)]
                text-sm focus:outline-none focus:border-[var(--primary)]
                rounded-[var(--square)]
                input-field transition
            "
        />
        <button 
            type="button"
            onclick="removeChoice(this)"
            class="
                flex justify-center items-center shrink-0 
                w-6 h-6
                hover:border hover:border-dashed hover:border-[var(--danger)]
                text-[var(--danger)] hover:text-[var(--danger)]
                rounded-[var(--square)]
                transition
            "
        >
            <i data-lucide="x" width="13" height="13"></i>
        </button>
    </div>
</template>

<style>
    .active-type {
        background: var(--primary);
        color: var(--bg-dark);
    }
    .type-btn:not(.active-type):hover {
        background: var(--bg-light);
        color: var(--text);
    }

    .image-uploader-wrap .aspect-video,
    .audio-uploader-wrap > div > div:first-of-type {
        max-height: 180px;
    }
</style>

<script>
(function () {

    var questionCount = 0;

    // ── Inline mini image uploader ────────────────────────────────────
    async function loadComponentTemplates() {

        const html = await fetch('/controls/components/htmlpage1.html')
            .then(r => r.text());

        document.getElementById('templateStorage')
            .innerHTML = html;
    }

    function buildImageUploader(wrap, idx) {

        var template =
            document.getElementById('imageUploaderTemplate');

        wrap.innerHTML =
            template.innerHTML.replaceAll('__IDX__', idx);

        if (window.lucide) {
            lucide.createIcons();
        }
    }


    // ── Inline mini audio uploader ────────────────────────────────────
    function buildAudioUploader(wrap, idx) {
        var uid = 'audUp_' + idx;
        wrap.innerHTML = [
            '<input type="file" name="fileAud_' + idx + '" id="fileAud_' + idx + '" accept="audio/mpeg,audio/wav,audio/ogg,audio/aac,audio/flac" class="hidden" />',

            '<div onclick="document.getElementById(\'fileAud_' + idx + '\').click()"',
            '     class="relative w-full rounded-xl border-2 border-dashed border-[var(--border)] bg-[var(--bg-light)] flex flex-col items-center justify-center gap-2 py-6 cursor-pointer group hover:border-[var(--primary)] transition">',
            '  <div id="audIdle_' + idx + '" class="flex flex-col items-center gap-1 text-[var(--text-muted)] select-none pointer-events-none">',
            '    <i data-lucide="music" width="34" height="34" class="opacity-40"></i>',
            '    <p class="text-xs">Click to upload audio</p>',
            '  </div>',
            '  <div id="audChosen_' + idx + '" class="hidden flex-col items-center gap-1 pointer-events-none">',
            '    <i data-lucide="file-audio" width="30" height="30" class="text-[var(--primary)]"></i>',
            '    <p id="audName_' + idx + '" class="text-xs font-medium text-[var(--text)] max-w-[200px] truncate"></p>',
            '  </div>',
            '  <div id="audOverlay_' + idx + '" class="hidden absolute inset-0 rounded-xl bg-black/40 items-center justify-center gap-1 text-white text-xs font-semibold opacity-0 group-hover:opacity-100 transition pointer-events-none">',
            '    <i data-lucide="pencil" width="14" height="14"></i><span>Change</span>',
            '  </div>',
            '</div>',

            // Simple audio player (shown after file chosen)
            '<div id="audPlayer_' + idx + '" class="hidden items-center justify-between gap-3 mt-3 rounded-xl border border-[var(--border)] bg-[var(--bg-light)] px-4 py-3">',
            '  <div class="flex items-center gap-3 min-w-0">',
            '    <div class="w-9 h-9 rounded-full bg-[var(--primary)] flex items-center justify-center shrink-0">',
            '      <button type="button" id="audPlayBtn_' + idx + '" onclick="toggleAudPlay(' + idx + ')" class="flex items-center justify-center text-[var(--bg-dark)]">',
            '        <i data-lucide="play" id="audPlayIcon_' + idx + '" width="16" height="16"></i>',
            '      </button>',
            '    </div>',
            '    <div class="min-w-0">',
            '      <p id="audPlayerName_' + idx + '" class="text-sm font-medium text-[var(--text)] truncate max-w-[220px]"></p>',
            '      <p class="text-xs text-[var(--text-muted)]">Audio file</p>',
            '    </div>',
            '  </div>',
            '</div>',
            '<audio id="audEl_' + idx + '" class="hidden" preload="metadata"></audio>'
        ].join('');

        // Wire up file input after DOM insertion
        setTimeout(function () {
            var input = document.getElementById('fileAud_' + idx);
            if (!input) return;
            input.addEventListener('change', function () {
                var file = this.files[0];
                if (!file) return;
                var allowedTypes = ['audio/mpeg','audio/mp3','audio/wav','audio/x-wav','audio/ogg','audio/aac','audio/x-aac','audio/mp4','audio/flac','audio/x-flac'];
                var allowedExts  = ['mp3','wav','ogg','aac','flac','m4a'];
                var ext = file.name.split('.').pop().toLowerCase();
                if (allowedTypes.indexOf(file.type) < 0 && allowedExts.indexOf(ext) < 0) {
                    alert('Only MP3, WAV, OGG, AAC and FLAC files are allowed.');
                    this.value = '';
                    return;
                }
                if (file.size > 10485760) { alert('Max 10 MB'); this.value = ''; return; }

                var i   = idx;
                var url = URL.createObjectURL(file);
                var el  = document.getElementById('audEl_' + i);
                el.src  = url;

                document.getElementById('audIdle_' + i).classList.add('hidden');
                var cs = document.getElementById('audChosen_' + i);
                cs.classList.remove('hidden'); cs.classList.add('flex');
                document.getElementById('audName_' + i).textContent = file.name;
                var ov = document.getElementById('audOverlay_' + i);
                ov.classList.remove('hidden'); ov.classList.add('flex');

                document.getElementById('audPlayerName_' + i).textContent = file.name;
                var pw = document.getElementById('audPlayer_' + i);
                pw.classList.remove('hidden'); pw.classList.add('flex');

                el.addEventListener('loadedmetadata', function () {
                    document.getElementById('audDuration_' + i).textContent = fmtTime(el.duration);
                });
                el.addEventListener('timeupdate', function () {
                    if (!el.duration) return;
                    document.getElementById('audScrub_' + i).value = (el.currentTime / el.duration) * 100;
                    document.getElementById('audElapsed_' + i).textContent = fmtTime(el.currentTime);
                });
                el.addEventListener('ended', function () {
                    document.getElementById('audPlayIcon_' + i).setAttribute('data-lucide', 'play');
                    document.getElementById('audScrub_' + i).value = 0;
                    document.getElementById('audElapsed_' + i).textContent = '0:00';
                });

            });
        }, 0);
    }

    // ── Play toggle (global so inline onclick can reach it) ───────────
    window.toggleAudPlay = function (i) {
        var el   = document.getElementById('audEl_' + i);
        var icon = document.getElementById('audPlayIcon_' + i);
        if (el.paused) { el.play(); icon.setAttribute('data-lucide', 'pause'); }
        else           { el.pause(); icon.setAttribute('data-lucide', 'play'); }
        if (window.lucide) lucide.createIcons();
    };

    // ── Add question ──────────────────────────────────────────────────
    window.addQuestion = function () {
        questionCount++;
        var index  = questionCount;
        var template = document.getElementById('questionTemplate');
        var node = template.content.cloneNode(true);
        var card = node.querySelector('.question-card');

        card.dataset.index = index;
        card.querySelector('.question-label').textContent = 'Question ' + index;
        card.querySelectorAll('.correct-radio').forEach(function (r) {
            r.name = 'correct_' + index;
        });

        document.getElementById('questionsList').appendChild(node);

        var imgWrap = document.querySelector('.question-card[data-index="' + index + '"] .image-uploader-wrap');
        var audWrap = document.querySelector('.question-card[data-index="' + index + '"] .audio-uploader-wrap');
        buildImageUploader(imgWrap, index);
        buildAudioUploader(audWrap, index);

        var card2 = document.querySelector('.question-card[data-index="' + index + '"]');
        addChoiceToCard(card2);
        addChoiceToCard(card2);

        clearCardError(card);
        renumberQuestions();

        if (window.lucide) {
            lucide.createIcons();
        }
    };

    // ── Remove question ───────────────────────────────────────────────
    window.removeQuestion = function (button) {
        button.closest('.question-card').remove();
        renumberQuestions();
    };

    function renumberQuestions() {
        document.querySelectorAll('.question-card').forEach(function (card, index) {
            card.querySelector('.question-label').textContent = 'Question ' + (index + 1);
        });
    }

    // ── Switch question type ──────────────────────────────────────────
    window.switchType = function (button, type) {
        var card = button.closest('.question-card');

        // Update tab styling
        card.querySelectorAll('.type-btn').forEach(function (allButtons) {
            allButtons.classList.remove('active-type');
            allButtons.classList.add('text-[var(--text-muted)]');
        });

        button.classList.add('active-type');
        button.classList.remove('text-[var(--text-muted)]');

        // Show correct panel
        card.querySelectorAll('.type-panel').forEach(function (questionPanel) {
            questionPanel.classList.add('hidden');
        });

        card.querySelector('[data-panel="' + type + '"]').classList.remove('hidden');
        card.dataset.type = type;

        clearCardError(card);
    };

    // ── Add choice ────────────────────────────────────────────────────
    window.addChoice = function (btn) {
        addChoiceToCard(btn.closest('.question-card'));
    };

    function addChoiceToCard(card) {
        var template = document.getElementById('choiceTemplate');
        var node = template.content.cloneNode(true);
        var row  = node.querySelector('.choice-row');
        var index  = card.dataset.index;

        // Give radios the right group name
        row.querySelector('.correct-radio').name = 'correct_' + index;

        card.querySelector('.choices-list').appendChild(node);

        if (window.lucide) {
            lucide.createIcons();
        }
    }

    // ── Remove choice ─────────────────────────────────────────────────
    window.removeChoice = function (btn) {
        var list = btn.closest('.choices-list');
        if (list.querySelectorAll('.choice-row').length <= 1) {
            alert('A question must have at least one choice.');
            return;
        }
        btn.closest('.choice-row').remove();
    };

    // ── Helpers ───────────────────────────────────────────────────────
    function fmtTime(s) {
        if (isNaN(s)) return '0:00';
        var m = Math.floor(s / 60), sec = Math.floor(s % 60);
        return m + ':' + (sec < 10 ? '0' : '') + sec;
    }

    // ── Error banner helpers ───────────────────────────────────────────
    function showCardError(card, message) {
        var banner = card.querySelector('.question-error');
        var text = card.querySelector('.question-error-text');
        text.textContent = message;
        banner.classList.remove('hidden');
        banner.classList.add('flex');
        // Scroll the card into view so the user sees it
        card.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        if (window.lucide) lucide.createIcons();
    }

    function clearCardError(card) {
        var banner = card.querySelector('.question-error');
        banner.classList.add('hidden');
        banner.classList.remove('flex');
    }

    // ── prepareSubmit — serialize everything into the hidden field ─────
    window.prepareSubmit = function () {
        // ── Title check ───────────────────────────────────────────────
        var titleInput = document.getElementById('<%= QuizTitle.ClientID %>');
        var titleBanner = document.getElementById('pageErrorBanner');
        var titleText = document.getElementById('pageErrorText');

        if (!titleInput.value.trim()) {
            titleText.textContent = 'Please enter a quiz title';
            titleBanner.classList.remove('hidden');
            titleBanner.classList.add('flex');
            titleInput.focus();
            titleBanner.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
            return false;
        }

        titleBanner.classList.add('hidden');
        titleBanner.classList.remove('flex');

        var cards = document.querySelectorAll('.question-card');

        cards.forEach(function (card) {
            clearCardError(card);
        });

        if (cards.length === 0) {
            return false;
        }

        var questions = [];
        var firstErrorCard = null;

        cards.forEach(function (card, index) {
            var type = card.dataset.type || 'text';
            var question = '';
            var caption = '';

            if (type === 'text') {
                question = card.querySelector('.question-text').value.trim();
                if (!question) {
                    showCardError(card, 'Question ' + (index + 1) + ': question text is required.');
                    if (!firstErrorCard) firstErrorCard = card;
                    return;
                }
            } else if (type === 'image') {
                caption = card.querySelector('.image-caption').value.trim();
            } else if (type === 'audio') {
                caption = card.querySelector('.audio-caption').value.trim();
            }

            var choices = [];
            var correctIndex = -1;

            card.querySelectorAll('.choice-row').forEach(function (row, choiceIndex) {
                var text = row.querySelector('.choice-text').value.trim();
                var radio = row.querySelector('.correct-radio');
                choices.push({ text: text, correct: radio.checked });
                if (radio.checked) correctIndex = choiceIndex;
            });

            if (choices.length < 2) {
                showCardError(card, 'Question ' + (index + 1) + ': add at least 2 answer choices.');
                if (!firstErrorCard) firstErrorCard = card;
                return;
            }

            if (choices.some(function (c) { return !c.text; })) {
                showCardError(card, 'Question ' + (index + 1) + ': all choices must have text.');
                if (!firstErrorCard) firstErrorCard = card;
                return;
            }

            if (correctIndex < 0) {
                showCardError(card, 'Question ' + (index + 1) + ': select the correct answer.');
                if (!firstErrorCard) firstErrorCard = card;
                return;
            }

            questions.push({
                index: card.dataset.index,
                type: type,
                question: question,
                caption: caption,
                choices: choices,
                correctIndex: correctIndex
            });
        });

        // If any card has an error banner visible, block the submit
        if (firstErrorCard) return false;

        console.log(JSON.stringify(questions));
        document.getElementById('<%= QuestionsJson.ClientID %>').value = JSON.stringify(questions);
        return;
    };

    window.addEventListener('DOMContentLoaded', async function () {

        await loadComponentTemplates();

        addQuestion();

    });

    // Clear card error as soon as user starts editing anything inside it
    document.getElementById('questionsList').addEventListener('input', function (e) {
        var card = e.target.closest('.question-card');
        if (card) clearCardError(card);
    });

    document.getElementById('questionsList').addEventListener('change', function (e) {
        var card = e.target.closest('.question-card');
        if (card) clearCardError(card);
    });

    document.getElementById('<%= QuizTitle.ClientID %>').addEventListener('input', function () {
        var banner = document.getElementById('pageErrorBanner');
        if (this.value.trim()) {
            banner.classList.add('hidden');
            banner.classList.remove('flex');
        }
    });

})();
</script>

</asp:Content>
