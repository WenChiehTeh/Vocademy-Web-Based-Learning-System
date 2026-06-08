<%@ Page Title="Quiz" Language="C#" MasterPageFile="~/Master/Site-Educator.Master" AutoEventWireup="true" CodeBehind="TakeQuiz.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Quizzes.TakeQuiz" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<%-- 1shot JSON --%>
<asp:HiddenField ID="QuizJson" runat="server" />
<asp:HiddenField ID="AnswersJson" runat="server" />
<asp:Button ID="BtnSubmit" runat="server" CssClass="hidden" OnClick="BtnSubmit_Click" Text="Submit" />

<%-- rating fields --%>
<asp:HiddenField ID="AttemptIdField"  runat="server" />
<asp:HiddenField ID="RatingField"     runat="server" />
<asp:HiddenField ID="RatingDoneField" runat="server" />
<asp:Button      ID="BtnRating"       runat="server" CssClass="hidden" OnClick="BtnRating_Click" Text="Rate" />

<div 
    id="quizShell" 
    class="
        flex flex-col 
        min-h-[calc(100vh-115px)]
        bg-[var(--bg-dark)]
        rounded-[var(--radius)] box-shadow overflow-hidden 
    ">

    <header
        class="
            flex items-center gap-4
            sticky top-0 z-30
            pl-4 pr-5 py-3
            bg-[var(--bg-light)]
            box-shadow
        "
    >

        <div class="flex-1 h-6 px-2 py-1.5 bg-gradient rounded-full overflow-hidden depth-shadow">
                <div id="progressBar"
                        class="h-full w-0 rounded-full bg-[var(--success)] box-shadow transition-all duration-500">
                </div>
        </div>

        <span 
            id="progressLabel"
            class="min-w-[3.5rem] shrink-0 text-right text-xs font-semibold text-[var(--text-muted)]">
        </span>

    </header>

    <div class="px-6 pt-6 pb-2 text-center">
        <p id="quizTitle" class="text-xs font-semibold text-[var(--text-muted)] uppercase tracking-widest"></p>
    </div>

    <main class="flex-1 flex flex-col items-center justify-center px-4 pb-8">

        <div class="min-h-[420px] w-full max-w-xl">
            <div id="questionStage"></div>
        </div>

    </main>

</div>

<template id="cardTemplate">
        <div class="bg-[var(--bg)] rounded-[var(--radius)] box-shadow overflow-hidden">

        <div class="flex items-center gap-2 px-5 py-4 bg-[var(--primary)] box-shadow">
            <i data-lucide="circle-help" width="15" height="15" class="text-[var(--bg-light)]"></i>
            <span class="card-label text-xs font-semibold uppercase tracking-widest text-[var(--bg-light)]"></span>
        </div>

        <div class="card-body p-6 space-y-5"></div>

    </div>
</template>

<template id="textQuestionTemplate">
    <p class="question-text text-xl font-semibold text-[var(--text)]"></p>
</template>

<template id="imageQuestionTemplate">
    <div class="space-y-3">
        <img class="question-image max-h-72 w-full rounded-xl border border-[var(--border)] object-cover" />
        <p class="question-caption hidden text-center text-sm italic text-[var(--text-muted)]"></p>
        <p class="question-text text-lg font-semibold text-[var(--text)]"></p>
    </div>
</template>

<template id="tplAudio">
    <div class="space-y-4">
        <div class="flex items-center gap-4 px-4 py-3 rounded-2xl"
             style="background:var(--bg); border:1px solid var(--border);">
            <button type="button"
                    class="audio-play-btn w-12 h-12 rounded-full flex items-center justify-center shrink-0 transition"
                    style="background:var(--primary); color:var(--bg-light);">
                <i data-lucide="play" width="18" height="18"></i>
            </button>
            <div class="min-w-0">
                <p class="audio-caption hidden text-sm font-medium truncate" style="color:var(--text);"></p>
                <p class="text-xs" style="color:var(--text-muted);">Tap to listen</p>
            </div>
        </div>
        <audio class="audio-el hidden" preload="metadata"></audio>
        <p class="question-text hidden text-lg font-semibold" style="color:var(--text);"></p>
    </div>
</template>

<template id="choiceTemplate">
    <button 
        type="button"
        class="
            choice-btn card 
            flex items-center gap-3 
            w-full
            px-4 py-3
            bg-gradient gradient-hover
            text-left text-[var(--text)]
            rounded-[var(--square)] border-[var(--border)]
            transition-all duration-150">

        <span class="choice-text text-sm font-medium">
        </span>
    </button>
</template>

<template id="feedbackTemplate">
    <div 
        id="feedbackContainer" 
        class="
            hidden flex items-center justify-between gap-4 
            mt-5 px-6 py-5
            transition-all duration-300
        "
    >
        <button 
            id="nextButton"
            type="button"
            class="
                w-full
                px-7 py-3
                font-semibold text-sm tracking-wide
                rounded-[var(--radius)]
                transition-all duration-150 shrink-0 button-shadow
            "
        >
            Continue
        </button>

    </div>
</template>

<%-- Completion card --%>
<template id="completeTemplate">
    <div class="flex flex-col items-center gap-6 py-10 text-center">
        <div class="flex h-24 w-24 items-center justify-center rounded-full bg-[var(--success)] shadow-md">
            <i data-lucide="trophy" width="44" height="44" class="text-[var(--bg-light)]"></i>
        </div>
        <div class="space-y-1">
            <h2 class="text-3xl font-bold text-[var(--text)]">Quiz Complete!</h2>
            <p class="score-summary text-base text-[var(--text-muted)]"></p>
            <p class="text-base text-[var(--text-muted)]">Your results have been saved!</p>
        </div>

        <div class="rating-section w-full max-w-xs space-y-3">

            <p class="text-sm font-semibold text-[var(--text-muted)] uppercase tracking-widest">
                Rate this quiz
            </p>

            <div id="starRow" class="flex justify-center gap-2">
                <button type="button" class="star-btn" data-value="1"><i data-lucide="star" width="36" height="36" class="text-[var(--border)] transition-colors duration-150"></i></button>
                <button type="button" class="star-btn" data-value="2"><i data-lucide="star" width="36" height="36" class="text-[var(--border)] transition-colors duration-150"></i></button>
                <button type="button" class="star-btn" data-value="3"><i data-lucide="star" width="36" height="36" class="text-[var(--border)] transition-colors duration-150"></i></button>
                <button type="button" class="star-btn" data-value="4"><i data-lucide="star" width="36" height="36" class="text-[var(--border)] transition-colors duration-150"></i></button>
                <button type="button" class="star-btn" data-value="5"><i data-lucide="star" width="36" height="36" class="text-[var(--border)] transition-colors duration-150"></i></button>
            </div>

            <div class="flex gap-3">
            <button id="btnSubmitRating"
                    type="button"
                    disabled
                    class="flex-1 rounded-[var(--radius)] bg-[var(--primary)] hover:bg-[var(--secondary)] button-shadow px-5 py-2.5 text-sm font-semibold text-[var(--bg-light)] shadow-md transition-all duration-150 disabled:cursor-not-allowed disabled:opacity-40">
                Submit Rating
            </button>

            <button id="btnSkipRating"
                    type="button"
                    class="rounded-[var(--radius)] bg-[var(--bg-dark)] px-5 py-2.5 text-sm font-semibold text-[var(--text-muted)] transition-all duration-150">
                Skip
            </button>
            </div>

        </div>

        <p id="ratingThanks"
            class="hidden text-sm font-medium text-[var(--success)]">
            Thanks for your feedback!
        </p>

        <a id="btnGoHome"
            href="/Pages/Quizzes/Index.aspx"
            class="hidden rounded-[var(--radius)] bg-[var(--primary)] hover:bg-[var(--secondary)] button-shadow px-7 py-3 text-sm font-semibold text-[var(--bg-light)] shadow-md transition-all duration-150">
            Back to Home
        </a>

    </div>
</template>

<script>
(function () {

    var quiz = null;
    var questions = [];
    var current = 0;
    var answers = [];
    var selected = null;
    var confirmed = false;
    var hoveredStar = 0;
    var chosenStar = 0;

    var raw = document.getElementById('<%= QuizJson.ClientID %>').value;
    if (!raw) { console.warn('No quiz data.'); return; }
    quiz = JSON.parse(raw);
    questions = quiz.questions;

    document.getElementById('quizTitle').textContent = quiz.title;
    renderQuestion(current);
    lucide.createIcons();

    var savedAttemptId = document.getElementById('<%= AttemptIdField.ClientID %>').value;

    if (savedAttemptId) {
        document.getElementById('progressBar').style.width   = '100%';
        document.getElementById('progressLabel').textContent = questions.length + ' / ' + questions.length;

        var correct = 0;
        var storedAnswers = document.getElementById('<%= AnswersJson.ClientID %>').value;
        if (storedAnswers) {
            var parsed = JSON.parse(storedAnswers);
            for (var i = 0; i < parsed.length; i++)
                if (parsed[i].isCorrect) correct++;
        }

        showCompletionScreen(correct);
    }

    function renderQuestion(index) {

        selected  = null;
        confirmed = false;

        updateProgress(index);

        var question = questions[index];
        var stage = document.getElementById('questionStage');

        stage.style.transition = 'opacity 150ms ease, transform 150ms ease';
        stage.style.opacity = '0';
        stage.style.transform = 'translateX(-24px)';

        setTimeout(function () {

            stage.innerHTML = '';

            var cardTemplate = document.getElementById('cardTemplate');
            var cardNode = cardTemplate.content.cloneNode(true);
            var card = cardNode.querySelector('div');
            card.querySelector('.card-label').textContent = 'Question ' + (index + 1);

            var body = card.querySelector('.card-body');

            switch (question.type) {
                case 'text':
                    body.appendChild(getTextTemplate(question));
                    break;
                case 'image':
                    body.appendChild(getImageTemplate(question));
                    break;
                case 'audio':
                    body.appendChild(buildAudio(question));
                    break;
            }

            body.appendChild(buildChoices(question.choices));
            body.appendChild(document.getElementById('feedbackTemplate').content.cloneNode(true));

            stage.appendChild(card);
            lucide.createIcons();

            stage.style.transform  = 'translateX(24px)';
            stage.style.opacity    = '0';
            requestAnimationFrame(function () {
                stage.style.transition = 'opacity 220ms ease, transform 220ms ease';
                stage.style.opacity    = '1';
                stage.style.transform  = 'translateX(0)';
            });

        }, 160);
    }

    function getTextTemplate(question) {
        var template  = document.getElementById('textQuestionTemplate');
        var node = template.content.cloneNode(true);
        node.querySelector('.question-text').textContent = question.questionText || '';
        return node;
    }

    function getImageTemplate(question) {
        var template = document.getElementById('imageQuestionTemplate');
        var node = template.content.cloneNode(true);
        node.querySelector('.question-image').src = question.filePath || '';

        if (question.caption) {
            var caption = node.querySelector('.question-caption');
            caption.textContent = question.caption;
            caption.classList.remove('hidden');
        }
        if (question.questionText) {
            var questionText = node.querySelector('.question-text');
            questionText.textContent = question.questionText;
        }
        return node;
    }

    function buildAudio(question) {
        var template = document.getElementById('tplAudio');
        var node = template.content.cloneNode(true);
        var audio = node.querySelector('.audio-el');
        var button = node.querySelector('.audio-play-btn');

        audio.src = question.filePath || '';

        if (question.caption) {
            var caption = node.querySelector('.audio-caption');
            caption.textContent = question.caption;
            caption.classList.remove('hidden');
        }
        if (question.questionText) {
            var questionText = node.querySelector('.question-text');
            questionText.textContent = question.questionText;
            questionText.classList.remove('hidden');
        }

        button.addEventListener('click', function () {
            var icon = button.querySelector('i');
            if (audio.paused) {
                audio.play();
                icon.setAttribute('data-lucide', 'pause');
            } else {
                audio.pause();
                icon.setAttribute('data-lucide', 'play');
            }
            lucide.createIcons();
        });

        audio.addEventListener('ended', function () {
            button.querySelector('i').setAttribute('data-lucide', 'play');
            lucide.createIcons();
        });

        return node;
    }

    function buildChoices(choices) {

        var wrap = document.createElement('div');
        wrap.className = 'space-y-3 choices-wrap';

        for (var i = 0; i < choices.length; i++) {

            var choice = choices[i];
            var template = document.getElementById('choiceTemplate');
            var node = template.content.cloneNode(true);
            var button  = node.querySelector('.choice-btn');

            button.querySelector('.choice-text').textContent = choice.text;
            button.dataset.choiceId = choice.choiceId;
            button.dataset.isCorrect = choice.isCorrect ? '1' : '0';

            button.addEventListener('click', onChoiceClick);
            wrap.appendChild(node);
        }

        return wrap;
    }

    function onChoiceClick(event) {

        if (confirmed) return;

        var button = event.currentTarget;

        var all = document.querySelectorAll('.choice-btn');
        for (var i = 0; i < all.length; i++) {
            all[i].style.borderColor = 'var(--border)';
            all[i].style.background = 'var(--bg)';
        }

        selected = button.dataset.choiceId;
        button.style.background = "var(--gradient-hover)";

        showCheckButton();
    }

    function showCheckButton() {

        var container = document.getElementById('feedbackContainer');
        var button = document.getElementById('nextButton');

        button.textContent = 'Confirm';
        button.classList.add('text-[var(--bg-light)]');
        button.classList.add('bg-[var(--primary)]');
        button.classList.add('hover:bg-[var(--secondary)]');
        button.onclick = onCheck;

        container.classList.remove('hidden');
        lucide.createIcons();
    }

    function showResultBar(isCorrect, correctText) {

        var container = document.getElementById('feedbackContainer');
        var button = document.getElementById('nextButton');

        button.classList.remove('bg-[var(--primary)]');
        button.classList.remove('hover:bg-[var(--secondary)]');
        if (isCorrect) {
            button.classList.add('bg-[var(--success)]');
            button.classList.add('hover:bg-[var(--success-hover)]');
        } else {
            button.classList.add('bg-[var(--danger)]');
            button.classList.add('hover:bg-[var(--danger-hover)]');
        }

        button.textContent  = current + 1 < questions.length ? 'Continue' : 'Finish';
        button.onclick = onContinue;

        lucide.createIcons();
    }

    function hideFeedback() {
        document.getElementById('feedbackContainer').classList.add('hidden');
    }

    function onCheck() {

        if (!selected) return;

        confirmed = true;

        var question = questions[current];
        var all = document.querySelectorAll('.choice-btn');
        var correctText = '';

        for (var i = 0; i < all.length; i++) {

            var button = all[i];
            var buttonCorrect = button.dataset.isCorrect === '1';
            var buttonSelected = button.dataset.choiceId  === selected;

            button.style.cursor = 'default';

            if (buttonCorrect) {
                correctText = button.querySelector('.choice-text').textContent;
                button.style.borderColor   = 'var(--success)';
                button.style.background    = 'color-mix(in oklch, var(--success) 10%, var(--bg))';
            } else if (buttonSelected) {
                button.style.borderColor   = 'var(--danger)';
                button.style.background    = 'color-mix(in oklch, var(--danger) 10%, var(--bg))';
            } else {
                button.style.opacity = '0.45';
            }
        }

        var chosenBtn = document.querySelector('.choice-btn[data-choice-id="' + selected + '"]');
        var isCorrect = chosenBtn && chosenBtn.dataset.isCorrect === '1';

        answers.push({
            questionId: question.questionId,
            choiceId   : parseInt(selected, 10),
            isCorrect  : isCorrect
        });

        showResultBar(isCorrect, correctText);
    }

    function onContinue() {

        current++;

        if (current < questions.length) {
            renderQuestion(current);
        } else {
            showCompletion();
        }
    }

    function showCompletion() {

        document.getElementById('progressBar').style.width = '100%';
        document.getElementById('progressLabel').textContent = questions.length + ' / ' + questions.length;

        document.getElementById('<%= AnswersJson.ClientID %>').value = JSON.stringify(answers);
        document.getElementById('<%= BtnSubmit.ClientID %>').click();
    }

    function updateProgress(index) {
        var progress = Math.round((index / questions.length) * 100);
        document.getElementById('progressBar').style.width = progress + '%';
        document.getElementById('progressLabel').textContent = (index + 1) + ' / ' + questions.length;
    }

    function showCompletionScreen(correct) {

        var stage = document.getElementById('questionStage');
        stage.style.opacity = '0';

        setTimeout(function () {

            stage.innerHTML = '';
            var node = document.getElementById('completeTemplate').content.cloneNode(true);
            node.querySelector('.score-summary').textContent =
                'You got ' + correct + ' out of ' + questions.length + ' correct!';

            stage.appendChild(node);
            lucide.createIcons();

            stage.style.transition = 'opacity 300ms ease';
            stage.style.opacity = '1';

            var ratingDone = document.getElementById('<%= RatingDoneField.ClientID %>').value;
            if (ratingDone === '1') {
                document.querySelector('.rating-section').classList.add('hidden');
                var thanks = document.getElementById('ratingThanks');
                thanks.classList.remove('hidden');
                document.getElementById('btnGoHome').classList.remove('hidden');
            } else {
                initStars();
            }

        }, 160);
    }

    function initStars() {

        var stars = document.querySelectorAll('.star-btn');
        var submitBtn = document.getElementById('btnSubmitRating');
        var skipBtn = document.getElementById('btnSkipRating');

        function paintStars(upTo) {
            for (var i = 0; i < stars.length; i++) {
                var icon = stars[i].querySelector('i') || stars[i].querySelector('svg');
                if (icon) {
                    if (i < upTo) {
                        icon.style.color = '#facc15';
                        icon.style.fill = '#facc15';
                        icon.style.stroke = '#facc15';
                    } else {
                        icon.style.color = 'var(--border)';
                        icon.style.fill = 'none';
                        icon.style.stroke = 'var(--border)';
                    }
                }
            }
        }

        for (var s = 0; s < stars.length; s++) {
            (function (star, val) {
                star.addEventListener('mouseenter', function () { paintStars(val); });
                star.addEventListener('mouseleave', function () { paintStars(chosenStar); });
                star.addEventListener('click', function () {
                    chosenStar = val;
                    paintStars(chosenStar);
                    submitBtn.disabled = false;
                });
            })(stars[s], parseInt(stars[s].dataset.value, 10));
        }

        submitBtn.addEventListener('click', function () {
            if (!chosenStar) return;
            document.getElementById('<%= RatingField.ClientID %>').value = chosenStar;
        document.getElementById('<%= BtnRating.ClientID %>').click();
    });

        skipBtn.addEventListener('click', function () {
            window.location.href = '/Pages/Quizzes/Index.aspx';
        });
    }

})();
</script>

</asp:Content>