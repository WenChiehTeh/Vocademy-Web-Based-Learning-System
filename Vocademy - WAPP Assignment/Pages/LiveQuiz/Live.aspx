<%@ Page Title="Live Quiz" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="Live.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.LiveQuiz.Live" %>

<asp:Content
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>

<%-- Hidden fields: server → client data bridge --%>
<asp:HiddenField ID="hfRoomJson" runat="server" />

<div class="max-w-3xl mx-auto py-8 px-4">

    <%-- ══════════════════════════════════════
         PHASE 1 — QUESTION
         ══════════════════════════════════════ --%>
    <div id="phaseQuestion" class="hidden">

        <%-- Top bar: progress + timer --%>
        <div class="flex items-center gap-4 mb-6">
            <div class="flex-1 bg-[var(--bg-dark)] rounded-full h-2">
                <div id="progressBar"
                     class="h-2 rounded-full bg-[var(--primary)] transition-all duration-500"
                     style="width:0%"></div>
            </div>
            <div id="timerDisplay"
                 class="text-2xl font-bold tabular-nums text-[var(--primary)] w-10 text-right">
            </div>
        </div>

        <%-- Question card --%>
        <div class="card rounded-[var(--radius)] p-6 mb-4">
            <p class="text-xs font-semibold text-[var(--text-muted)] uppercase tracking-widest mb-3"
               id="questionCounter"></p>
            <div id="questionMedia" class="mb-4"></div>
            <p class="text-xl font-semibold text-[var(--text)] leading-snug"
               id="questionText"></p>
        </div>

        <%-- Choices grid --%>
        <div id="choicesGrid" class="grid grid-cols-1 sm:grid-cols-2 gap-3"></div>

    </div>

    <%-- ══════════════════════════════════════
         PHASE 2 — REVEAL (correct answer shown)
         ══════════════════════════════════════ --%>
    <div id="phaseReveal" class="hidden">

        <div class="card rounded-[var(--radius)] p-6 mb-4">
            <p class="text-xs font-semibold text-[var(--text-muted)] uppercase tracking-widest mb-3"
               id="revealCounter"></p>
            <div id="revealMedia" class="mb-4"></div>
            <p class="text-xl font-semibold text-[var(--text)] leading-snug"
               id="revealQuestionText"></p>
        </div>

        <div id="revealChoicesGrid" class="grid grid-cols-1 sm:grid-cols-2 gap-3 mb-6"></div>

        <%-- Result feedback bar --%>
        <div id="revealBar"
             class="card rounded-[var(--radius)] p-4 flex items-center gap-4 border-t-4">
            <div id="revealIcon"
                 class="w-10 h-10 rounded-full flex items-center justify-center flex-shrink-0">
                <i id="revealIconGlyph" data-lucide="check" class="w-5 h-5 text-white"></i>
            </div>
            <div>
                <p id="revealHeading" class="font-bold text-[var(--text)]"></p>
                <p id="revealSub" class="text-sm text-[var(--text-muted)]"></p>
            </div>
        </div>

    </div>

    <%-- ══════════════════════════════════════
         PHASE 3 — LEADERBOARD (between questions)
         ══════════════════════════════════════ --%>
    <div id="phaseLeaderboard" class="hidden">

        <div class="card rounded-[var(--radius)] p-6">

            <h2 class="text-xl font-bold text-[var(--text)] mb-1">Leaderboard</h2>
            <p id="leaderboardSubtitle"
               class="text-sm text-[var(--text-muted)] mb-5"></p>

            <div id="leaderboardList" class="space-y-2"></div>

        </div>

    </div>

    <%-- ══════════════════════════════════════
         PHASE 4 — FINAL STANDINGS
         ══════════════════════════════════════ --%>
    <div id="phaseFinal" class="hidden">

        <div class="card rounded-[var(--radius)] p-6">

            <div class="flex items-center gap-3 mb-5">
                <div class="w-10 h-10 rounded-full bg-[var(--primary)] flex items-center justify-center">
                    <i data-lucide="trophy" class="w-5 h-5 text-white"></i>
                </div>
                <div>
                    <h2 class="text-xl font-bold text-[var(--text)]">Final Standings</h2>
                    <p class="text-sm text-[var(--text-muted)]">Quiz complete!</p>
                </div>
            </div>

            <div id="finalList" class="space-y-2 mb-6"></div>

            <a href="/Pages/Quizzes/Browse.aspx"
               class="
                    px-6 py-3
                    bg-[var(--primary)] hover:bg-[var(--secondary)]
                    font-semibold text-sm text-[var(--bg-light)]
                    rounded-[var(--radius)] button-shadow
                    cursor-pointer transition duration-200
                ">
                Back to Home
            </a>

        </div>

    </div>

</div>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="/Scripts/jquery.signalR-2.4.3.min.js"></script>
<script src="/signalr/hubs"></script>

<script>
    /* ════════════════════════════════════════════════════════════
       BOOT — parse server data
       ════════════════════════════════════════════════════════════ */
    var ROOM = JSON.parse(document.getElementById('<%= hfRoomJson.ClientID %>').value);
    /*
      ROOM = {
        roomCode, quizTitle, currentUserId, currentUsername,
        pointsPerQuestion, questionTimerSeconds, currentQuestionIndex,
        questions: [{ questionId, questionText, orderIndex,
                      choices: [{ choiceId, choiceText, isCorrect }] }]
      }
      Note: there is no isHost here — the host never visits this page.
      They use Dashboard.aspx instead.
    */

    var hub = $.connection.quizHub;
    var myChoiceId = null;
    var timerHandle = null;
    var pendingTimeout = null;   // tracks the reveal->leaderboard->next chain
    var revealedForIndex = -1;   // guards against double-reveal for same question

    /* ════════════════════════════════════════════════════════════
       PHASES
       ════════════════════════════════════════════════════════════ */
    function showOnly(phaseId) {
        ['phaseQuestion', 'phaseReveal', 'phaseLeaderboard', 'phaseFinal']
            .forEach(function (id) {
                document.getElementById(id).classList.add('hidden');
            });
        document.getElementById(phaseId).classList.remove('hidden');
    }

    /* ── PHASE 1: Question ── */
    function renderQuestion() {
        myChoiceId = null;
        var idx = ROOM.currentQuestionIndex;
        if (idx >= ROOM.questions.length) return;

        var q = ROOM.questions[idx];

        document.getElementById('progressBar').style.width =
            Math.round((idx / ROOM.questions.length) * 100) + '%';

        document.getElementById('questionCounter').textContent =
            'Question ' + (idx + 1) + ' of ' + ROOM.questions.length;

        document.getElementById('questionText').textContent = q.questionText;

        renderQuestionMedia('questionMedia', q);

        var grid = document.getElementById('choicesGrid');
        grid.innerHTML = '';
        q.choices.forEach(function (c) {
            var btn = document.createElement('button');
            btn.className = 'choice-btn card p-4 rounded-[var(--square)] text-left ' +
                'transition-colors duration-150 font-medium text-[var(--text)] gradient-hover';
            btn.dataset.choiceId = c.choiceId;
            btn.textContent = c.choiceText;
            btn.addEventListener('click', onChoiceClick);
            grid.appendChild(btn);
        });

        showOnly('phaseQuestion');
        startTimer();
        lucide.createIcons();
    }

    function onChoiceClick(e) {
        if (myChoiceId !== null) return;

        myChoiceId = parseInt(e.currentTarget.dataset.choiceId);
        console.log('Choice clicked:', myChoiceId, 'roomCode:', ROOM.roomCode);

        document.querySelectorAll('.choice-btn').forEach(function (b) {
            b.disabled = true;
            if (parseInt(b.dataset.choiceId) === myChoiceId) {
                b.style.borderColor = 'var(--primary)';
                b.style.background = 'color-mix(in oklch, var(--primary) 10%, var(--bg))';
            }
        });

        console.log('Calling hub.server.submitAnswer...');
        hub.server.submitAnswer(ROOM.roomCode, myChoiceId, ROOM.currentUserId)
            .done(function () { console.log('submitAnswer call succeeded'); })
            .fail(function (err) { console.error('submitAnswer call FAILED:', err); });
    }

    /* timer — any client may signal time-up; the hub call is idempotent */
    function startTimer() {
        clearInterval(timerHandle);
        var seconds = ROOM.questionTimerSeconds;
        var thisIndex = ROOM.currentQuestionIndex; // remember which question this countdown belongs to
        document.getElementById('timerDisplay').textContent = seconds;

        timerHandle = setInterval(function () {
            seconds--;
            document.getElementById('timerDisplay').textContent = seconds;
            if (seconds <= 0) {
                clearInterval(timerHandle);
                hub.server.timeUp(ROOM.roomCode, thisIndex);
            }
        }, 1000);
    }

    function renderQuestionMedia(containerId, q) {
        var container = document.getElementById(containerId);

        // stop any audio that's mid-playback before we tear it down
        var oldAudio = container.querySelector('audio');
        if (oldAudio) oldAudio.pause();

        container.innerHTML = '';

        if (q.type === 'image' && q.filePath) {
            var wrap = document.createElement('div');
            wrap.className = 'space-y-3';

            var img = document.createElement('img');
            img.src = q.filePath;
            img.className = 'max-h-72 w-full rounded-xl border border-[var(--border)] object-cover';
            wrap.appendChild(img);

            if (q.caption) {
                var caption = document.createElement('p');
                caption.className = 'text-center text-sm italic text-[var(--text-muted)]';
                caption.textContent = q.caption;
                wrap.appendChild(caption);
            }

            container.appendChild(wrap);

        } else if (q.type === 'audio' && q.filePath) {
            var row = document.createElement('div');
            row.className = 'flex items-center gap-4 px-4 py-3 rounded-2xl bg-[var(--bg)] border border-[var(--border)]';

            var audio = document.createElement('audio');
            audio.src = q.filePath;
            audio.className = 'hidden';

            var btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'audio-play-btn w-12 h-12 rounded-full flex items-center justify-center shrink-0 transition bg-[var(--primary)] text-[var(--bg-light)]';
            btn.innerHTML = '<i data-lucide="play" class="w-[18px] h-[18px]"></i>';

            btn.addEventListener('click', function () {
                var icon = btn.querySelector('i');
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
                btn.querySelector('i').setAttribute('data-lucide', 'play');
                lucide.createIcons();
            });

            var textWrap = document.createElement('div');
            textWrap.className = 'min-w-0';

            if (q.caption) {
                var audioCaption = document.createElement('p');
                audioCaption.className = 'text-sm font-medium truncate text-[var(--text)]';
                audioCaption.textContent = q.caption;
                textWrap.appendChild(audioCaption);
            }

            var tapLabel = document.createElement('p');
            tapLabel.className = 'text-xs text-[var(--text-muted)]';
            tapLabel.textContent = 'Tap to listen';
            textWrap.appendChild(tapLabel);

            row.appendChild(audio);
            row.appendChild(btn);
            row.appendChild(textWrap);
            container.appendChild(row);
        }
    }

    /* ── PHASE 2: Reveal ── */
    function renderReveal(correctChoiceId, myWasCorrect) {
        clearInterval(timerHandle);

        var idx = ROOM.currentQuestionIndex;
        var q = ROOM.questions[idx];

        document.getElementById('revealCounter').textContent =
            'Question ' + (idx + 1) + ' of ' + ROOM.questions.length;
        document.getElementById('revealQuestionText').textContent = q.questionText;

        renderQuestionMedia('revealMedia', q);

        var grid = document.getElementById('revealChoicesGrid');
        grid.innerHTML = '';

        q.choices.forEach(function (c) {
            var btn = document.createElement('button');
            btn.disabled = true;
            btn.className = 'card p-4 rounded-[var(--square)] text-left font-medium ' +
                'border transition-colors duration-150';
            btn.textContent = c.choiceText;

            var isCorrect = c.choiceId === correctChoiceId;
            var isSelected = myChoiceId !== null && c.choiceId === myChoiceId;

            if (isCorrect) {
                btn.style.borderColor = 'var(--success)';
                btn.style.background = 'color-mix(in oklch, var(--success) 12%, var(--bg))';
                btn.style.color = 'var(--success)';
            } else if (isSelected) {
                btn.style.borderColor = 'var(--danger)';
                btn.style.background = 'color-mix(in oklch, var(--danger) 10%, var(--bg))';
                btn.style.color = 'var(--danger)';
            } else {
                btn.style.opacity = '0.45';
            }

            grid.appendChild(btn);
        });

        var bar = document.getElementById('revealBar');
        var icon = document.getElementById('revealIcon');
        var glyph = document.getElementById('revealIconGlyph');
        var heading = document.getElementById('revealHeading');
        var sub = document.getElementById('revealSub');

        var didAnswer = myChoiceId !== null;

        if (!didAnswer) {
            bar.style.borderTopColor = 'var(--border)';
            bar.style.background = 'var(--bg-light)';
            icon.style.background = 'var(--text-muted)';
            glyph.setAttribute('data-lucide', 'clock');
            heading.textContent = 'Time\'s up!';
            heading.style.color = 'var(--text)';
            sub.textContent = 'You didn\'t answer in time.';
        } else if (myWasCorrect) {
            bar.style.borderTopColor = 'var(--success)';
            bar.style.background = 'color-mix(in oklch, var(--success) 10%, var(--bg-light))';
            icon.style.background = 'var(--success)';
            glyph.setAttribute('data-lucide', 'check');
            heading.textContent = 'Correct!';
            heading.style.color = 'var(--success)';
            sub.textContent = '+' + ROOM.pointsPerQuestion + ' points';
        } else {
            bar.style.borderTopColor = 'var(--danger)';
            bar.style.background = 'color-mix(in oklch, var(--danger) 10%, var(--bg-light))';
            icon.style.background = 'var(--danger)';
            glyph.setAttribute('data-lucide', 'x');
            heading.textContent = 'Wrong!';
            heading.style.color = 'var(--danger)';
            sub.textContent = 'Better luck next time.';
        }

        showOnly('phaseReveal');
        lucide.createIcons();
    }

    function renderLeaderboard(participants, isFinal) {
        var subtitle = isFinal
            ? 'Final results'
            : 'After question ' + (ROOM.currentQuestionIndex + 1) + ' of ' + ROOM.questions.length;

        document.getElementById('leaderboardSubtitle').textContent = subtitle;

        var list = document.getElementById('leaderboardList');
        list.innerHTML = '';

        participants.forEach(function (p, i) {
            var row = document.createElement('div');
            row.className = 'flex items-center gap-3 p-3 rounded-[var(--square)] card';

            var rankClass = '';
            if (i === 0) rankClass = 'text-yellow-500';
            else if (i === 1) rankClass = 'text-gray-400';
            else if (i === 2) rankClass = 'text-amber-700';

            var isYou = p.userId === ROOM.currentUserId
                ? ' <span class="text-xs text-[var(--primary)] font-semibold">(you)</span>'
                : '';

            row.innerHTML =
                '<span class="w-8 text-center font-bold text-lg ' + rankClass + '">' +
                (i + 1) +
                '</span>' +
                '<span class="flex-1 font-medium text-[var(--text)]">' +
                escHtml(p.username) +
                isYou +
                '</span>' +
                '<span class="font-bold tabular-nums text-[var(--primary)]">' +
                p.score +
                ' pts</span>';

            list.appendChild(row);
        });

        if (isFinal) {
            document.getElementById('finalList').innerHTML = list.innerHTML;
            showOnly('phaseFinal');
        } else {
            showOnly('phaseLeaderboard');
        }

        lucide.createIcons();
    }

    /* ════════════════════════════════════════════════════════════
       SIGNALR CALLBACKS  (server → clients)
       ════════════════════════════════════════════════════════════ */

    hub.client.showReveal = function (correctChoiceId) {
        if (revealedForIndex === ROOM.currentQuestionIndex) return;
        revealedForIndex = ROOM.currentQuestionIndex;

        var myWasCorrect = (myChoiceId !== null && myChoiceId === correctChoiceId);
        renderReveal(correctChoiceId, myWasCorrect);

        clearTimeout(pendingTimeout);
        pendingTimeout = setTimeout(function () {
            hub.server.requestLeaderboard(ROOM.roomCode, false);
        }, 3000);
    };

    hub.client.showLeaderboard = function (participantsJson, isFinal) {
        var participants = typeof participantsJson === 'string'
            ? JSON.parse(participantsJson) : participantsJson;
        renderLeaderboard(participants, isFinal);

        if (!isFinal) {
            clearTimeout(pendingTimeout);
            pendingTimeout = setTimeout(function () {
                hub.server.advanceQuestion(ROOM.roomCode, ROOM.currentQuestionIndex);
            }, 3000);
        }
    };

    hub.client.loadNextQuestion = function (newIndex) {
        clearTimeout(pendingTimeout);
        ROOM.currentQuestionIndex = newIndex;
        revealedForIndex = -1;   // reset guard for the new question
        renderQuestion();
    };

    /* ════════════════════════════════════════════════════════════
       CONNECT & START
       ════════════════════════════════════════════════════════════ */
    $.connection.hub.start().done(function () {
        hub.server.joinRoom(ROOM.roomCode);
        renderQuestion();
    }).fail(function (err) {
        console.error('SignalR connection failed:', err);
    });

    /* ════════════════════════════════════════════════════════════
       UTILS
       ════════════════════════════════════════════════════════════ */
    function escHtml(str) {
        return str.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
    }
</script>

</asp:Content>
