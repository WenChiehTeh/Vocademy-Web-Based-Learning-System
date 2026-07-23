<%@ Page Title="Update Quiz" Language="C#" MasterPageFile="~/Master/Site-Educator.Master" AutoEventWireup="true" CodeBehind="Update.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Quizzes.Update" %>

<%@ Register Src="~/Controls/Components/Select.ascx" TagPrefix="Component" TagName="Select" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<%-- 1shot JSON --%>
<asp:HiddenField ID="QuestionsJson" runat="server" />
<asp:HiddenField ID="QuizJson" runat="server" />

<div class="max-w-3xl mx-auto py-10 px-4 space-y-8">

    <div
        class="
            p-6 space-y-1
            bg-gradient
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow
        "
    >
        <h1 class="text-2xl font-bold text-[var(--text)]">Create a Quiz</h1>
        <p class="text-sm text-[var(--text-muted)]">Fill in the your questions and answers below to create your quiz.</p>
    </div>

    <%-- hidden error msg --%>
    <div id="pageErrorBanner" class="hidden items-center gap-2 px-4 py-3 rounded-[var(--square)] text-sm text-[var(--bg-light)] font-semibold bg-[var(--danger)]">
        <i data-lucide="alert-circle" width="15" height="15" class="shrink-0"></i>
        <span id="pageErrorText"></span>
    </div>

    <div
        class="
            space-y-4
            bg-gradient
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow overflow-hidden
        "
    >
        <div 
            class="
                px-5 py-3
                bg-[var(--primary)]
                box-shadow
            "
        >
            <h2 class="text-md font-semibold text-[var(--bg-light)] uppercase tracking-widest">Quiz Details</h2>
        </div>

        <div class="px-6 pb-6 space-y-2">
            <div class="space-y-2">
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

    </div>

    <%-- question container --%>
    <div id="questionsList" class="space-y-4"></div>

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

            <i data-lucide="edit" width="18" height="18"></i>

            <span>
                Update Quiz
            </span>

        </asp:LinkButton>
    </div>

</div>

<%-- question card template --%>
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

        <div 
            class="
                flex justify-between items-center 
                px-5 py-3 
                bg-[var(--primary)]
                box-shadow
            "
        >
            <div class="flex flex-row gap-2">
                <i data-lucide="circle-help" width="15" height="15" class="text-[var(--bg-light)]"></i>
                <span class="question-label text-xs font-semibold text-[var(--bg-light)] uppercase tracking-widest">Question 1</span>
            </div>
            <div class="flex items-center gap-2">

                <div class="flex rounded-lg overflow-hidden border border-[var(--border)] text-xs font-medium depth-shadow">
                    <button type="button" data-type="text"
                        class="px-3 py-1 type-btn active-type text-[var(--bg-light)] transition"
                        onclick="switchType(this, 'text')">Text</button>
                    <button type="button" data-type="image"
                        class="px-3 py-1 type-btn text-[var(--bg-light)] transition border-l border-[var(--border)]"
                        onclick="switchType(this, 'image')">Image</button>
                    <button type="button" data-type="audio"
                        class="px-3 py-1 type-btn text-[var(--bg-light)] transition border-l border-[var(--border)]"
                        onclick="switchType(this, 'audio')">Audio</button>
                </div>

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

        <div class="p-5 space-y-4">

            <%-- error msg --%>
            <div class="question-error hidden items-center gap-2 px-4 py-3 rounded-[var(--square)] text-sm text-[var(--bg-light)] font-semibold bg-[var(--danger)]">
                <i data-lucide="alert-circle" width="15" height="15" class="shrink-0"></i>
                <span class="question-error-text"></span>
            </div>

            <div class="type-panel" data-panel="text">
                <label class="text-sm font-medium text-[var(--text)] mb-1 block">Question Text <span class="text-[var(--danger)]">*</span></label>
                <textarea
                    rows="2"
                    placeholder="Enter your question..."
                    class="question-text w-full px-3 py-2 rounded-[var(--square)] border border-[var(--border)] bg-[var(--bg-light)] text-[var(--text)] text-sm focus:outline-none focus:border-[var(--primary)] input-field transition resize-none"></textarea>
            </div>

            <div class="type-panel hidden" data-panel="image">
                <div class="image-uploader-wrap"></div>
                <input type="text" placeholder="Caption (optional)"
                    class="image-caption mt-3 w-full px-3 py-2 rounded-[var(--square)] border border-[var(--border)] bg-[var(--bg-light)] text-[var(--text)] text-sm focus:outline-none focus:border-[var(--primary)] input-field transition" />
            </div>

            <div class="type-panel hidden" data-panel="audio">
                <div class="audio-uploader-wrap"></div>
                <input type="text" placeholder="Caption (optional)"
                    class="audio-caption mt-3 w-full px-3 py-2 rounded-[var(--square)] border border-[var(--border)] bg-[var(--bg-light)] text-[var(--text)] text-sm focus:outline-none focus:border-[var(--primary)] input-field transition" />
            </div>

            <%-- choice container --%>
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

<%-- choice template --%>
<template id="choiceTemplate">
    <div class="choice-row flex items-center gap-2">
        <input 
            type="radio"
            name="correct-placeholder"
            class="correct-radio shrink-0 accent-[var(--primary)] w-4 h-4 cursor-pointer"
            title="Mark as correct answer" 
        />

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
        background: var(--secondary);
        color: var(--bg-light);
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

<script src="/Content/scripts/ImageInput.js"></script>
<script src="/Content/scripts/AudioInput.js"></script>

<script>
(function () {

    var questionCount = 0;

    async function loadComponentTemplates() {
        const imageHtml = await fetch('/controls/components/ImageInput.html').then(response => response.text());
        const audioHtml = await fetch('/controls/components/AudioInput.html').then(response => response.text());

        document.getElementById('templateStorage').innerHTML = imageHtml + audioHtml;
    }

    function loadQuiz() {

        const data = document.getElementById('<%= QuizJson.ClientID %>').value;
        const quiz = JSON.parse(data);
        if (!data) return;

        document.getElementById('<%= QuizTitle.ClientID %>').value = quiz.title;
        document.getElementById('<%= QuizDescription.ClientID %>').value = quiz.description;


        quiz.questions.forEach(function (question) {
            loadQuestion(question);
        });
    }

    function loadQuestion(question) {

        questionCount++;

        var index = questionCount;

        var template =
            document.getElementById('questionTemplate');

        var node =
            template.content.cloneNode(true);

        var card =
            node.querySelector('.question-card');

        card.dataset.index = index;

        document.getElementById('questionsList')
            .appendChild(node);

        // IMPORTANT
        // re-query REAL DOM element
        card = document.querySelector(
            '.question-card[data-index="' + index + '"]'
        );

        card.querySelector('.question-label').textContent =
            'Question ' + index;

        card.querySelectorAll('.correct-radio')
            .forEach(function (radioBtn) {

                radioBtn.name =
                    'correct_' + index;
            });

        var imgWrap =
            card.querySelector('.image-uploader-wrap');

        var audWrap =
            card.querySelector('.audio-uploader-wrap');

        buildImageUploader(imgWrap, index);

        buildAudioUploader(audWrap, index);

        // SWITCH TYPE
        const typeButton =
            card.querySelector(
                '[data-type="' + question.type + '"]'
            );

        switchType(typeButton, question.type);

        // LOAD DATA
        switch (question.type) {

            case 'text':
                card.querySelector('.question-text').value = question.question || '';
                break;

            case 'image':
                card.dataset.filepath = question.filePath || '';   // ← add this
                card.querySelector('.image-caption').value = question.caption || '';
                loadExistingImage(card, question);
                break;

            case 'audio':
                card.dataset.filepath = question.filePath || '';   // ← add this
                card.querySelector('.audio-caption').value = question.caption || '';
                loadExistingAudio(card, question);
                break;
        }

        // LOAD CHOICES
        question.choices.forEach(function (choice) {

            loadChoices(card, choice);
        });

        if (window.lucide) {

            lucide.createIcons();
        }
    }

    function loadChoices(card, choice) {

        var template =
            document.getElementById('choiceTemplate');

        var node =
            template.content.cloneNode(true);

        var row =
            node.querySelector('.choice-row');

        var index =
            card.dataset.index;

        row.querySelector('.choice-text').value =
            choice.text;

        row.querySelector('.correct-radio').name =
            'correct_' + index;

        row.querySelector('.correct-radio').checked =
            choice.correct;

        card.querySelector('.choices-list')
            .appendChild(node);

        if (window.lucide) {
            lucide.createIcons();
        }
    }

    function loadExistingImage(card, question) {

        const preview =
            card.querySelector('img[id^="imgPreview_"]');

        const empty =
            card.querySelector('[id^="imgEmpty_"]');

        const overlay =
            card.querySelector('[id^="imgOverlay_"]');

        preview.src =
            question.filePath;

        preview.classList.remove('hidden');

        empty.classList.add('hidden');

        overlay.classList.add('flex');
    }

    function loadExistingAudio(card, question) {

        const audio =
            card.querySelector('audio[id^="audEl_"]');

        audio.src =
            question.filePath;

        card.querySelector('[id^="audIdle_"]')
            .classList.add('hidden');

        const chosen =
            card.querySelector('[id^="audChosen_"]');

        chosen.classList.remove('hidden');
        chosen.classList.add('flex');

        card.querySelector('[id^="audName_"]')
            .textContent =
            question.caption || 'Existing audio';

        const overlay =
            card.querySelector('[id^="audOverlay_"]');

        overlay.classList.remove('hidden');
        overlay.classList.add('flex');

        const player =
            card.querySelector('[id^="audPlayer_"]');

        player.classList.remove('hidden');
        player.classList.add('flex');
    }

    function buildImageUploader(wrap, index) {
        const imageUploader = document.getElementById('imageUploaderTemplate');
        wrap.innerHTML = imageUploader.innerHTML.replaceAll('__IDX__', index);
        initializeImageUploader(index);
    }

    function buildAudioUploader(wrap, index) {
        const audioUploader = document.getElementById('audioUploaderTemplate');
        wrap.innerHTML = audioUploader.innerHTML.replaceAll('__IDX__', index);
        initializeAudioUploader(index);
    }

    function renumberQuestions() {
        const questions = document.querySelectorAll('.question-card');
        for (let i = 0; i < cards.length; i++) {
            const card = cards[i];
            card.querySelector('.question-label').textContent ='Question ' + (i + 1);
        }
    }

    window.addQuestion = function () {
        questionCount++;
        var index  = questionCount;
        var template = document.getElementById('questionTemplate');
        var node = template.content.cloneNode(true);
        var card = node.querySelector('.question-card');

        card.dataset.index = index;
        card.querySelector('.question-label').textContent = 'Question ' + index;
        card.querySelectorAll('.correct-radio').forEach(function (radioBtn) {
            radioBtn.name = 'correct_' + index;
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

    window.removeQuestion = function (button) {
        button.closest('.question-card').remove();
        renumberQuestions();
    };

    window.switchType = function (button, type) {
        var card = button.closest('.question-card');

        card.querySelectorAll('.type-btn').forEach(function (allButtons) {
            allButtons.classList.remove('active-type');
            allButtons.classList.add('text-[var(--bg-light)]');
        });

        button.classList.add('active-type');
        button.classList.remove('text-[var((--bg-light)]');

        card.querySelectorAll('.type-panel').forEach(function (questionPanel) {
            questionPanel.classList.add('hidden');
        });

        card.querySelector('[data-panel="' + type + '"]').classList.remove('hidden');
        card.dataset.type = type;

        clearCardError(card);
    };

    function addChoiceToCard(card) {
        var template = document.getElementById('choiceTemplate');
        var node = template.content.cloneNode(true);
        var row = node.querySelector('.choice-row');
        var index = card.dataset.index;

        row.querySelector('.correct-radio').name = 'correct_' + index;
        card.querySelector('.choices-list').appendChild(node);

        if (window.lucide) {
            lucide.createIcons();
        }
    }

    window.addChoice = function (btn) {
        addChoiceToCard(btn.closest('.question-card'));
    };

    window.removeChoice = function (btn) {
        var list = btn.closest('.choices-list');
        if (list.querySelectorAll('.choice-row').length <= 1) {
            alert('A question must have at least one choice.');
            return;
        }
        btn.closest('.choice-row').remove();
    };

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

    // submission
    window.prepareSubmit = function () {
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
                correctIndex: correctIndex,
                filePath: card.dataset.filepath || null
            });
        });

        if (firstErrorCard) return false;

        console.log(JSON.stringify(questions));
        document.getElementById('<%= QuestionsJson.ClientID %>').value = JSON.stringify(questions);
        return;
    };

    window.addEventListener('DOMContentLoaded', async function () {
        await loadComponentTemplates();
        loadQuiz();

    });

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
