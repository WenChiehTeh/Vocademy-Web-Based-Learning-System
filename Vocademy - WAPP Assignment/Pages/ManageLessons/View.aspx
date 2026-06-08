<%@ Page Title="View Lesson" Language="C#" MasterPageFile="~/Master/Site-Admin.Master" AutoEventWireup="true" CodeBehind="View.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.ManageLessons.View" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<%-- 1shot JSON --%>
<asp:HiddenField ID="LessonJson" runat="server" />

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

    <div id="cardsContainer" class="space-y-5"></div>

</div>

<template id="lessonCardTemplate">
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
                <span class="card-number"></span>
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

<template id="answerTemplate">

    <div class="
        flex items-center gap-3
        p-4
        bg-[var(--bg-light)]
        border border-[var(--success)]
        rounded-[var(--square)]
    ">

        <div class="
            flex items-center justify-center
            w-6 h-6 shrink-0
            rounded-full
            bg-[var(--success)]
            text-[var(--bg-dark)]
        ">
            <i
                data-lucide="check"
                width="14"
                height="14"
            ></i>
        </div>

        <div>
            <p class="
                text-xs uppercase tracking-wide
                text-[var(--text-muted)]
            ">
                Answer
            </p>

            <p class="
                answer-text
                text-[var(--success)]
                font-semibold
            "></p>
        </div>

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

<script>
    (function () {
        const data =document.getElementById('<%= LessonJson.ClientID %>').value;

        if (!data) {
            return;
        }

        const lessonData = JSON.parse(data);

        initializeLessonDetails(lessonData);
        renderCards(lessonData.lessonCards);
        lucide.createIcons();

        function initializeLessonDetails(lessonData) {

            document.getElementById('title').textContent = lessonData.title;
            document.getElementById('difficulty').textContent = lessonData.difficulty;
            document.getElementById('language').textContent = lessonData.languageName;
            document.getElementById('description').textContent = lessonData.description || '';
            const difficulty = document.getElementById('difficulty');

            switch (lessonData.difficulty) {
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

        function renderCards(cards) {
            const container = document.getElementById('cardsContainer');

            for (let i = 0; i < cards.length; i++) {

                const card = cards[i];
                const questionCard = buildQuestionCard(card, i);

                container.appendChild(questionCard);
            }
        }

        function buildQuestionCard(question, index) {

            const template = document.getElementById('lessonCardTemplate');
            const node = template.content.cloneNode(true);
            const card = node.querySelector('div');

            card.querySelector('.card-number').textContent = 'Card ' + (index + 1);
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

            body.appendChild(buildAnswer(question.answer));
            return card;
        }

        function buildTextQuestion(card) {
            const template =document.getElementById('textQuestionTemplate');
            const node = template.content.cloneNode(true);
            node.querySelector('.question-text').textContent = card.content;
            return node;
        }

        function buildImageQuestion(card) {

            const template =document.getElementById('imageQuestionTemplate');
            const node = template.content.cloneNode(true);
            node.querySelector('.question-image').src = card.filePath;

            if (card.caption) {
                const caption = node.querySelector('.question-caption');
                caption.textContent =card.caption;

                caption.classList.remove('hidden');
            }

            return node;
        }

        function buildAudioQuestion(card) {

            const template = document.getElementById('audioQuestionTemplate');
            const node = template.content.cloneNode(true);
            const audio = node.querySelector('.audio-element');

            audio.src = card.filePath;

            if (card.caption) {
                const caption = node.querySelector('.audio-caption');
                caption.textContent = card.caption;
                caption.classList.remove('hidden');
            }

            const button = node.querySelector('.audio-play-btn');

            button.addEventListener('click', function () {

                const icon = button.querySelector('i');
                if (audio.paused) {audio.play();icon.setAttribute('data-lucide', 'pause');
                }
                else {
                    audio.pause();
                    icon.setAttribute('data-lucide','play');
                }

                lucide.createIcons();
            });

            audio.addEventListener('ended', function () {
                const icon = button.querySelector('i');
                icon.setAttribute('data-lucide','play');
                lucide.createIcons();
            });

            return node;
        }

        function buildAnswer(answer) {
            const template =document.getElementById('answerTemplate');
            const node = template.content.cloneNode(true);
            node.querySelector('.answer-text').textContent = answer;
            return node;
        }

    })();
</script>

</asp:Content>