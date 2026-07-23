<%@ Page Title="Take Lesson" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="TakeLesson.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Lessons.TakeLesson" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<asp:HiddenField ID="LessonJson"     runat="server" />
<asp:HiddenField ID="RatingField"    runat="server" />
<asp:HiddenField ID="RatingDoneField" runat="server" />
<asp:Button      ID="BtnRating"      runat="server" CssClass="hidden" OnClick="BtnRating_Click" Text="Rate" />

<div
    id="lessonShell"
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
                 class="h-full w-0 rounded-full bg-[var(--primary)] box-shadow transition-all duration-500">
            </div>
        </div>
        <span
            id="progressLabel"
            class="min-w-[3.5rem] shrink-0 text-right text-xs font-semibold text-[var(--text-muted)]">
        </span>
    </header>

    <div class="px-6 pt-6 pb-2 text-center">
        <p id="lessonTitle" class="text-xs font-semibold text-[var(--text-muted)] uppercase tracking-widest"></p>
    </div>

    <main class="flex-1 flex flex-col items-center justify-center px-4 pb-4">

        <div class="w-full max-w-xl">
            <div id="cardStage" class="min-h-[340px]"></div>
        </div>

        <div class="flex items-center gap-6 mt-6">

            <button
                id="prevBtn"
                type="button"
                disabled
                class="
                    flex items-center justify-center
                    w-11 h-11 rounded-full
                    bg-[var(--primary)] hover:bg-[var(--secondary)]
                    text-sm font-semibold text-[var(--bg-light)]
                    rounded-[var(--radius)] button-shadow
                    transition-all duration-150
                    disabled:opacity-30 disabled:cursor-not-allowed
                ">
                <i data-lucide="chevron-left" width="20" height="20"></i>
            </button>

            <span id="cardCounter" class="text-sm font-semibold text-[var(--text-muted)] min-w-[4rem] text-center"></span>

            <button
                id="nextBtn"
                type="button"
                class="
                    flex items-center justify-center
                    w-11 h-11 rounded-full
                    bg-[var(--primary)] hover:bg-[var(--secondary)]
                    text-sm font-semibold text-[var(--bg-light)]
                    rounded-[var(--radius)] button-shadow
                    transition-all duration-150
                    disabled:opacity-30 disabled:cursor-not-allowed
                ">
                <i data-lucide="chevron-right" width="20" height="20"></i>
            </button>

        </div>

    </main>

</div>

<template id="tplCardShell">
    <div class="flashcard-wrapper" style="perspective: 1000px;">
        <div
            class="flashcard flex relative w-full"
            style="
                transform-style: preserve-3d;
                transition: transform 0.55s cubic-bezier(0.4,0,0.2,1);
                min-height: 340px;
            ">

            <div
                class="
                    flashcard-front
                    flex flex-col
                    absolute h-[100%] inset-0
                    bg-[var(--bg)] 
                    rounded-[var(--radius)] box-shadow overflow-hidden
                "
                style="
                    backface-visibility: hidden;
                    -webkit-backface-visibility: hidden;
                "
            >

                <div class="flex items-center gap-2 px-5 py-4 bg-[var(--primary)] box-shadow">
                    <i class="card-icon text-[var(--bg-light)]"></i>
                    <span class="card-label text-xs font-semibold uppercase tracking-widest text-[var(--bg-light)]"></span>
                    <span class="ml-auto text-xs text-[var(--bg-light)] opacity-60 italic">Tap to flip</span>
                </div>

                <div class="card-front-body p-6 flex-grow flex flex-col justify-center space-y-4"></div>

            </div>

            <div
                class="
                    flashcard-back
                    flex flex-col
                    absolute h-[100%] inset-0
                    bg-[var(--bg)]
                    rounded-[var(--radius)] box-shadow overflow-hidden
                "
                style="
                    backface-visibility: hidden;
                    -webkit-backface-visibility: hidden;
                    transform: rotateX(180deg);
                "
            >

                <div class="flex items-center gap-2 px-5 py-4 bg-[var(--success)] box-shadow">
                    <i data-lucide="lightbulb" width="15" height="15" class="text-[var(--bg-light)]"></i>
                    <span class="text-xs font-semibold uppercase tracking-widest text-[var(--bg-light)]">Answer</span>
                    <span class="ml-auto text-xs text-[var(--bg-light)] opacity-60 italic">Tap to flip back</span>
                </div>

                <div class="card-front-body p-6 flex-grow flex flex-col justify-center space-y-4">
                    <p class="answer-text text-base font-medium text-[var(--text)] text-center"></p>
                </div>

            </div>

        </div>
    </div>
</template>

<template id="templateTextContent">
    <p class="content-text leading-relaxed text-[var(--text)] text-center"></p>
</template>

<template id="templateImageContent">
    <div class="space-y-3">
        <img class="content-image max-h-52 w-full rounded-xl border border-[var(--border)] object-cover" alt="" />
        <p class="content-caption hidden text-center text-sm italic text-[var(--text-muted)]"></p>
        <p class="content-text hidden text-base text-[var(--text)] leading-relaxed"></p>
    </div>
</template>

<template id="temlateAudioContent">
    <div class="space-y-3">
        <div class="flex items-center gap-4 px-4 py-3 rounded-2xl bg-[var(--bg-dark)] border border-[var(--border)]">
            <button
                type="button"
                class="audio-play-btn w-12 h-12 rounded-full flex items-center justify-center shrink-0 transition bg-[var(--primary)] text-[var(--bg-light)]"
            >
                <i data-lucide="play" class="w-[18px] h-[18px]"></i>
            </button>
            <div class="min-w-0">
                <p class="audio-caption hidden text-sm font-medium truncate text-[var(--text)]"></p>
                <p class="text-xs text-[var(--text-muted)]">Tap to listen</p>
            </div>
        </div>
        <p class="content-text hidden text-base text-[var(--text)] leading-relaxed"></p>
        <audio class="audio-el hidden"></audio>
    </div>
</template>

<template id="tplComplete">
    <div class="flex flex-col items-center gap-6 py-10 text-center">

        <div class="flex h-24 w-24 items-center justify-center rounded-full bg-[var(--primary)] shadow-md">
            <i data-lucide="book-open-check" width="44" height="44" class="text-[var(--bg-light)]"></i>
        </div>

        <div class="space-y-1">
            <h2 class="text-3xl font-bold text-[var(--text)]">Lesson Complete!</h2>
            <p class="text-base text-[var(--text-muted)]">You've reviewed all the cards.</p>
        </div>

        <div class="rating-section w-full max-w-xs space-y-3">

            <p class="text-sm font-semibold text-[var(--text-muted)] uppercase tracking-widest">
                Rate this lesson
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
                        class="
                            flex-1
                            px-5 py-2.5
                            bg-[var(--primary)] hover:bg-[var(--secondary)]
                            text-sm font-semibold text-[var(--bg-light)]
                            rounded-[var(--radius)] button-shadow 
                            transition-all duration-150 disabled:cursor-not-allowed disabled:opacity-40
                        ">
                    Submit Rating
                </button>
                <button id="btnSkipRating"
                        type="button"
                        class="rounded-[var(--radius)] bg-[var(--bg-dark)] px-5 py-2.5 text-sm font-semibold text-[var(--text-muted)] transition-all duration-150">
                    Skip
                </button>
            </div>

        </div>

        <p id="ratingThanks" class="hidden text-sm font-medium text-[var(--success)]">
            Thanks for your feedback!
        </p>

        <a id="btnGoHome"
           href="/Pages/Lessons/Browse.aspx"
           class="hidden rounded-[var(--radius)] bg-[var(--primary)] hover:bg-[var(--secondary)] button-shadow px-7 py-3 text-sm font-semibold text-[var(--bg-light)] shadow-md transition-all duration-150">
            Back to Lessons
        </a>

    </div>
</template>

<script>
(function () {

    var lesson    = null;
    var cards     = [];
    var current   = 0;
    var isFlipped = false;
    var chosenStar = 0;

    var raw = document.getElementById('<%= LessonJson.ClientID %>').value;
    if (!raw) { console.warn('No lesson data.'); return; }
    lesson = JSON.parse(raw);
    cards  = lesson.cards;

    document.getElementById('lessonTitle').textContent = lesson.title;

    renderCard(current);
    lucide.createIcons();

    document.getElementById('prevBtn').addEventListener('click', function () {
        if (current > 0) { current--; renderCard(current); }
    });

    document.getElementById('nextBtn').addEventListener('click', function () {
        if (current < cards.length - 1) {
            current++;
            renderCard(current);
        } else {
            showCompletion();
        }
    });

    function renderCard(index) {

        isFlipped = false;
        updateProgress(index);
        updateNav(index);

        var card  = cards[index];
        var stage = document.getElementById('cardStage');

        stage.style.transition = 'opacity 150ms ease, transform 150ms ease';
        stage.style.opacity    = '0';
        stage.style.transform  = 'translateX(-24px)';

        setTimeout(function () {

            stage.innerHTML = '';

            var shell = document.getElementById('tplCardShell').content.cloneNode(true);
            var wrapper = shell.querySelector('.flashcard-wrapper');
            var flashcard = shell.querySelector('.flashcard');

            var label = shell.querySelector('.card-label');
            var iconEl = shell.querySelector('.card-icon');

            switch (card.cardType) {
                case 'text':
                    label.textContent = 'Text';
                    iconEl.setAttribute('data-lucide', 'file-text');
                    break;
                case 'image':
                    label.textContent = 'Image';
                    iconEl.setAttribute('data-lucide', 'image');
                    break;
                case 'audio':
                    label.textContent = 'Audio';
                    iconEl.setAttribute('data-lucide', 'volume-2');
                    break;
                default:
                    label.textContent = card.title || 'Card';
                    iconEl.setAttribute('data-lucide', 'layers');
            }

            var frontBody = shell.querySelector('.card-front-body');

            // Optional title on card
            if (card.title) {
                var titleEl = document.createElement('p');
                titleEl.className = 'text-sm font-semibold uppercase tracking-widest text-[var(--text-muted)]';
                titleEl.textContent = card.title;
                frontBody.appendChild(titleEl);
            }

            switch (card.cardType) {
                case 'text':  frontBody.appendChild(buildTextContent(card));  break;
                case 'image': frontBody.appendChild(buildImageContent(card)); break;
                case 'audio': frontBody.appendChild(buildAudioContent(card)); break;
            }

            // ── Back ──
            var answerEl = shell.querySelector('.answer-text');
            answerEl.textContent = card.answer || '—';

            // ── Hide back tab when no answer ──
            if (!card.answer) {
                shell.querySelector('.flashcard-back')
                     .querySelector('.flex')
                     .querySelector('span.ml-auto').style.display = 'none';
                shell.querySelector('.flashcard-front')
                     .querySelector('.ml-auto').style.display = 'none';
            }

            // ── Flip on click (only if has answer) ──
            wrapper.addEventListener('click', function () {
                if (!card.answer) return;
                isFlipped = !isFlipped;
                flashcard.style.transform = isFlipped ? 'rotateX(180deg)' : 'rotateX(0deg)';
            });

            stage.appendChild(shell);
            lucide.createIcons();

            // Animate in
            stage.style.transform  = 'translateX(24px)';
            stage.style.opacity    = '0';
            requestAnimationFrame(function () {
                stage.style.transition = 'opacity 220ms ease, transform 220ms ease';
                stage.style.opacity    = '1';
                stage.style.transform  = 'translateX(0)';
            });

        }, 160);
    }

    // ── Content builders ──────────────────────────────────────

    function buildTextContent(card) {
        var node = document.getElementById('templateTextContent').content.cloneNode(true);
        node.querySelector('.content-text').textContent = card.content || '';
        return node;
    }

    function buildImageContent(card) {
        var node = document.getElementById('templateImageContent').content.cloneNode(true);
        node.querySelector('.content-image').src = card.filePath || '';
        node.querySelector('.content-image').alt = card.caption || '';

        if (card.caption) {
            var cap = node.querySelector('.content-caption');
            cap.textContent = card.caption;
            cap.classList.remove('hidden');
        }
        if (card.content) {
            var txt = node.querySelector('.content-text');
            txt.textContent = card.content;
            txt.classList.remove('hidden');
        }
        return node;
    }

    function buildAudioContent(card) {
        var node = document.getElementById('temlateAudioContent').content.cloneNode(true);
        var audio  = node.querySelector('.audio-el');
        var button = node.querySelector('.audio-play-btn');

        audio.src = card.filePath || '';

        if (card.caption) {
            var cap = node.querySelector('.audio-caption');
            cap.textContent = card.caption;
            cap.classList.remove('hidden');
        }
        if (card.content) {
            var txt = node.querySelector('.content-text');
            txt.textContent = card.content;
            txt.classList.remove('hidden');
        }

        button.addEventListener('click', function (e) {
            e.stopPropagation();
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

    function updateProgress(index) {
        var progress = Math.round(((index + 1) / cards.length) * 100);
        document.getElementById('progressBar').style.width = progress + '%';
        document.getElementById('progressLabel').textContent = (index + 1) + ' / ' + cards.length;
        document.getElementById('cardCounter').textContent   = (index + 1) + ' / ' + cards.length;
    }

    function updateNav(index) {
        document.getElementById('prevBtn').disabled = index === 0;

        var nextBtn = document.getElementById('nextBtn');
        if (index === cards.length - 1) {
            nextBtn.innerHTML = '<i data-lucide="check" width="20" height="20"></i>';
            nextBtn.classList.remove('bg-[var(--primary)]', 'hover:bg-[var(--secondary)]');
            nextBtn.classList.add('bg-[var(--success)]');
            nextBtn.classList.add('hover:bg-[var(--success-hover)]');
        } else {
            nextBtn.innerHTML = '<i data-lucide="chevron-right" width="20" height="20"></i>';
            nextBtn.classList.add('bg-[var(--primary)]', 'hover:bg-[var(--secondary)]');
            nextBtn.classList.remove('bg-[var(--success)]');
            nextBtn.classList.remove('hover:bg-[var(--success-hover)]');
        }
        lucide.createIcons();
    }

    function showCompletion() {

        document.getElementById('progressBar').style.width    = '100%';
        document.getElementById('progressLabel').textContent  = cards.length + ' / ' + cards.length;

        document.getElementById('prevBtn').parentElement.style.display = 'none';

        var stage = document.getElementById('cardStage');
        stage.style.opacity = '0';

        setTimeout(function () {

            stage.innerHTML = '';
            var node = document.getElementById('tplComplete').content.cloneNode(true);
            stage.appendChild(node);
            lucide.createIcons();

            stage.style.transition = 'opacity 300ms ease';
            stage.style.opacity    = '1';

            var ratingDone = document.getElementById('<%= RatingDoneField.ClientID %>').value;
            if (ratingDone === '1') {
                document.querySelector('.rating-section').classList.add('hidden');
                document.getElementById('ratingThanks').classList.remove('hidden');
                document.getElementById('btnGoHome').classList.remove('hidden');
            } else {
                initStars();
            }

        }, 160);
    }

    function initStars() {

        var stars     = document.querySelectorAll('.star-btn');
        var submitBtn = document.getElementById('btnSubmitRating');
        var skipBtn   = document.getElementById('btnSkipRating');

        function paintStars(upTo) {
            for (var i = 0; i < stars.length; i++) {
                var icon = stars[i].querySelector('i') || stars[i].querySelector('svg');
                if (icon) {
                    if (i < upTo) {
                        icon.style.color  = '#facc15';
                        icon.style.fill   = '#facc15';
                        icon.style.stroke = '#facc15';
                    } else {
                        icon.style.color  = 'var(--border)';
                        icon.style.fill   = 'none';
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
            window.location.href = '/Pages/Lessons/Browse.aspx';
        });
    }

})();
</script>

</asp:Content>
