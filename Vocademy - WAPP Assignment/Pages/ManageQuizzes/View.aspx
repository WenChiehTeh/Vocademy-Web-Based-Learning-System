<%@ Page Title="View Quiz" Language="C#" MasterPageFile="~/Master/Site-Admin.Master" AutoEventWireup="true" CodeBehind="View.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.ManageQuizzes.View" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<%-- 1shot JSON --%>
<asp:HiddenField ID="QuizJson" runat="server" />

<div class="max-w-4xl mx-auto py-10 px-4 space-y-6">

    <div
        class="
            p-6 space-y-1
            bg-[var(--bg-light)]
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow
        "
    >
        <div class="flex items-center justify-between gap-4 flex-wrap">
            <h1 id="title" class="text-3xl font-bold text-[var(--text)]"></h1>
            <div id="difficulty" class="px-2 py-1 text-[var(--bg-dark)] text-sm rounded-[var(--square)]"></div>
        </div>

        <div class="flex items-center gap-2 text-sm text-[var(--text-muted)]">
            <i data-lucide="languages" width="16" height="16"></i>
            <span id="language"></span>
        </div>

        <p id="description" class="text-sm text-[var(--text-muted)]"></p>
    </div>

    <div id="questionsContainer" class="space-y-5"></div>

</div>

<template id="questionCardTemplate">
    <div
        class="
            bg-gradient
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow overflow-hidden
        "
    >

        <div
            class="
                flex justify-between items-center
                px-5 py-4
                bg-[var(--primary)]
                box-shadow
            "
        >
            <div class="
                flex items-center gap-2
                text-sm text-[var(--bg-light)] font-semibold uppercase
                tracking-widest
            ">
                <i data-lucide="circle-help" width="15" height="15"></i>
                <span class="question-number"></span>
            </div>
        </div>

        <div class="question-body p-5 space-y-5"></div>

    </div>
</template>

<template id="textQuestionTemplate">
    <div class="space-y-2">
        <p class="question-text text-lg font-medium text-[var(--text)] leading-relaxed"></p>
    </div>
</template>

<template id="imageQuestionTemplate">
    <div class="space-y-3">

        <img
            class="
                question-image
                w-full
                max-h-[400px]
                object-cover
                rounded-[var(--square)]
                border border-[var(--border)]
            "
        />

        <p class="
            question-caption
            hidden
            text-sm text-[var(--text-muted)] italic text-center
        "></p>

    </div>
</template>

<template id="audioQuestionTemplate">
    <div class="space-y-3">

        <div class="
                flex items-center justify-between gap-3
                px-4 py-3
                bg-[var(--bg-light)]
                border border-[var(--border)]
                rounded-[var(--radius)]
            ">

            <div class="flex items-center gap-3 min-w-0">

                <button
                    type="button"
                    class="
                        audio-play-btn
                        flex items-center justify-center
                        w-9 h-9 shrink-0
                        rounded-full
                        bg-[var(--primary)]
                        hover:bg-[var(--secondary)]
                        text-[var(--bg-dark)]
                        transition
                    "
                >
                    <i data-lucide="play" width="14" height="16"
                    ></i>
                </button>

                <div class="min-w-0">
                    <p class="audio-caption hidden text-sm font-medium text-[var(--text)] truncate"></p>
                </div>

            </div>

        </div>

        <audio class="audio-element hidden"></audio>

    </div>

</template>

<template id="choiceTemplate">
    <div class="
            choice-row
            flex items-center gap-3
            p-3
            bg-[var(--bg-light)]
            rounded-[var(--square)]
            border transition
        ">

        <div class="
                choice-indicator
                flex items-center justify-center
                shrink-0
                w-5 h-5
                rounded-full
            ">
        </div>

        <span class="choice-text text-sm"></span>

    </div>
</template>

<script>
    (function () {
        const data =document.getElementById('<%= QuizJson.ClientID %>').value;

        if (!data) {
            return;
        }

        const quizData = JSON.parse(data);

        initializeQuizDetails(quizData);
        renderQuestions(quizData.questions);
        lucide.createIcons();

        function initializeQuizDetails(quizData) {

            document.getElementById('title').textContent = quizData.title;
            document.getElementById('difficulty').textContent = quizData.difficulty;
            document.getElementById('language').textContent = quizData.languageName;
            document.getElementById('description').textContent = quizData.description || '';
            const difficulty = document.getElementById('difficulty');

            switch (quizData.difficulty) {
                case 'Beginner':
                    difficulty.style.backgroundColor = 'var(--success)';
                    break;
                case 'Intermediate':
                    difficulty.style.backgroundColor ='var(--warning)';
                    break;
                case 'Hard':
                    difficulty.style.backgroundColor = 'var(--danger)';
                    break;
            }
        }

        function renderQuestions(questions) {
            const container = document.getElementById('questionsContainer');

            for (let i = 0; i < questions.length; i++) {

                const question = questions[i];
                const card = buildQuestionCard(question, i);

                container.appendChild(card);
            }
        }

        function buildQuestionCard(question, index) {

            const template = document.getElementById('questionCardTemplate');
            const node = template.content.cloneNode(true);
            const card = node.querySelector('div');

            card.querySelector('.question-number').textContent = 'Question ' + (index + 1);
            const body = card.querySelector('.question-body');

            switch (question.type) {
                case 'text':
                    body.appendChild(buildTextQuestion(question));
                    break;
                case 'image':
                    body.appendChild(buildImageQuestion(question));
                    break;
                case 'audio':
                    body.appendChild(buildAudioQuestion(question));
                    break;
            }

            body.appendChild(buildChoices(question.choices));

            return card;
        }

        function buildTextQuestion(question) {
            
            const template = document.getElementById('textQuestionTemplate');
            const node = template.content.cloneNode(true);

            node.querySelector('.question-text').textContent = question.question;

            return node;
        }

        function buildImageQuestion(question) {

            const template = document.getElementById('imageQuestionTemplate');
            const node = template.content.cloneNode(true);

            node.querySelector('.question-image').src = question.filePath;

            if (question.caption) {
                const caption = node.querySelector('.question-caption');
                caption.textContent = question.caption;
                caption.classList.remove('hidden');
            }

            return node;
        }

        function buildAudioQuestion(question) {

            const template = document.getElementById('audioQuestionTemplate');
            const node = template.content.cloneNode(true);
            const audio = node.querySelector('.audio-element');

            audio.src = question.filePath;

            if (question.caption) {
                const caption = node.querySelector('.audio-caption');
                caption.textContent = question.caption;
                caption.classList.remove('hidden');
            }

            const button = node.querySelector('.audio-play-btn');

            button.addEventListener('click', function () {

                const icon = button.querySelector('i');

                if (audio.paused) {
                    audio.play();
                    icon.setAttribute(
                        'data-lucide',
                        'pause'
                    );
                }
                else {
                    audio.pause();
                    icon.setAttribute(
                        'data-lucide',
                        'play'
                    );
                }

                lucide.createIcons();
            });

            audio.addEventListener('ended', function () {

                const icon = button.querySelector('i');

                icon.setAttribute(
                    'data-lucide',
                    'play'
                );

                lucide.createIcons();
            });

            return node;
        }

        function buildChoices(choices) {

            const wrapper = document.createElement('div');
            wrapper.className = 'space-y-3';

            for (let i = 0; i < choices.length; i++) {

                const choice = choices[i];
                const template = document.getElementById('choiceTemplate');
                const node = template.content.cloneNode(true);
                const row = node.querySelector('.choice-row');
                const indicator = node.querySelector('.choice-indicator');
                const text = node.querySelector('.choice-text');

                text.textContent = choice.text;

                if (choice.correct) {

                    row.classList.add('border-[var(--success)]');
                    indicator.classList.add('bg-[var(--success)]','text-[var(--bg-dark)]');
                    indicator.innerHTML = '<i data-lucide="check" width="12" height="12"></i>';
                    text.classList.add('text-[var(--success)]', 'font-medium');

                } else {

                    row.classList.add('border-[var(--border)]');
                    indicator.classList.add('border','border-[var(--border)]');
                    text.classList.add('text-[var(--text)]');
                }

                wrapper.appendChild(node);
            }

            return wrapper;
        }

    })();
</script>

</asp:Content>
