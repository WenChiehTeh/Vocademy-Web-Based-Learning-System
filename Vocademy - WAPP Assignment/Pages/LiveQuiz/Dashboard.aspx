<%@ Page Title="Quiz Dashboard" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.LiveQuiz.Dashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<asp:HiddenField ID="hfRoomJson" runat="server" />

<div class="max-w-3xl mx-auto py-8 px-4">

    <%-- ══════════════════════════════════════
         PHASE 1 — QUESTION (live % breakdown)
         ══════════════════════════════════════ --%>
    <div id="phaseQuestion" class="hidden">

        <div class="flex items-center gap-4 mb-6">
            <div class="flex-1 bg-[var(--bg-dark)] rounded-full h-2">
                <div id="progressBar"
                     class="h-2 rounded-full bg-[var(--primary)] transition-all duration-500"
                     style="width:0%"></div>
            </div>
            <div id="timerDisplay"
                 class="text-2xl font-bold tabular-nums text-[var(--primary)] w-10 text-right"></div>
        </div>

        <div class="card rounded-[var(--radius)] p-6 mb-4">
            <p class="text-xs font-semibold text-[var(--text-muted)] uppercase tracking-widest mb-3"
               id="questionCounter"></p>
            <p class="text-xl font-semibold text-[var(--text)] leading-snug"
               id="questionText"></p>
        </div>

        <%-- live answer % bars, one row per choice --%>
        <div id="breakdownList" class="space-y-3"></div>

        <p class="text-sm text-[var(--text-muted)] mt-4 text-center" id="answeredCount"></p>

    </div>

    <%-- ══════════════════════════════════════
         PHASE 2 — REVEAL (final % breakdown, correct one marked)
         ══════════════════════════════════════ --%>
    <div id="phaseReveal" class="hidden">

        <div class="card rounded-[var(--radius)] p-6 mb-4">
            <p class="text-xs font-semibold text-[var(--text-muted)] uppercase tracking-widest mb-3"
               id="revealCounter"></p>
            <p class="text-xl font-semibold text-[var(--text)] leading-snug"
               id="revealQuestionText"></p>
        </div>

        <div id="revealBreakdownList" class="space-y-3"></div>

    </div>

    <%-- ══════════════════════════════════════
         PHASE 3 — LEADERBOARD (between questions)
         ══════════════════════════════════════ --%>
    <div id="phaseLeaderboard" class="hidden">

        <div class="card rounded-[var(--radius)] p-6">
            <h2 class="text-xl font-bold text-[var(--text)] mb-1">Leaderboard</h2>
            <p id="leaderboardSubtitle" class="text-sm text-[var(--text-muted)] mb-5"></p>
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

            <a href="/Pages/Quiz/Browse.aspx"
               class="inline-block px-6 py-2 rounded-[var(--radius)] font-semibold text-white bg-[var(--primary)]">
                Back to Home
            </a>

        </div>

    </div>

</div>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="/Scripts/jquery.signalR-2.4.3.min.js"></script>
<script src="/signalr/hubs"></script>

<script>
var ROOM = JSON.parse(document.getElementById('<%= hfRoomJson.ClientID %>').value);
/*
  ROOM = {
    roomCode, quizTitle, currentQuestionIndex,
    questionTimerSeconds, totalParticipants,
    questions: [{ questionId, questionText, orderIndex,
                  choices: [{ choiceId, choiceText, isCorrect }] }]
  }
*/

    var hub = $.connection.quizHub;
    var timerHandle = null;
    var pendingTimeout = null;   // tracks the reveal->leaderboard->next chain
    var revealedForIndex = -1;     // guards against double-reveal for same question


function showOnly(phaseId) {
    ['phaseQuestion','phaseReveal','phaseLeaderboard','phaseFinal']
        .forEach(function(id) {
            document.getElementById(id).classList.add('hidden');
        });
    document.getElementById(phaseId).classList.remove('hidden');
}

/* ── PHASE 1: Question (live breakdown) ── */
function renderQuestion() {
    var idx = ROOM.currentQuestionIndex;
    if (idx >= ROOM.questions.length) return;

    var q = ROOM.questions[idx];

    document.getElementById('progressBar').style.width =
        Math.round((idx / ROOM.questions.length) * 100) + '%';

    document.getElementById('questionCounter').textContent =
        'Question ' + (idx + 1) + ' of ' + ROOM.questions.length;

    document.getElementById('questionText').textContent = q.questionText;

    renderBreakdown('breakdownList', q.choices, {}, 0, false);
    document.getElementById('answeredCount').textContent = '0 of ' + ROOM.totalParticipants + ' answered';

    showOnly('phaseQuestion');
    startTimer();
    lucide.createIcons();
}

/* renders a list of choice rows with % fill bars
   counts: { choiceId: count }
   total: total responses so far (for % calc) — pass 0 to show all-zero bars
   markCorrect: whether to highlight the correct choice green (reveal phase) */
function renderBreakdown(containerId, choices, counts, total, markCorrect) {
    var container = document.getElementById(containerId);
    container.innerHTML = '';

    choices.forEach(function(c) {
        var count = counts[c.choiceId] || 0;
        var pct   = total > 0 ? Math.round((count / total) * 100) : 0;

        var row = document.createElement('div');

        var barColor = markCorrect && c.isCorrect ? 'var(--success)' : 'var(--primary)';
        var textColor = markCorrect && c.isCorrect ? 'var(--success)' : 'var(--text)';

        row.innerHTML =
            '<div class="flex justify-between items-center mb-1">' +
                '<span class="text-sm font-medium" style="color:' + textColor + '">' + escHtml(c.choiceText) + '</span>' +
                '<span class="text-sm font-bold tabular-nums" style="color:' + textColor + '">' + pct + '%</span>' +
            '</div>' +
            '<div class="w-full bg-[var(--bg-dark)] rounded-full h-3 overflow-hidden">' +
                '<div class="h-3 rounded-full transition-all duration-500" ' +
                     'style="width:' + pct + '%; background:' + barColor + '"></div>' +
            '</div>';

        container.appendChild(row);
    });
}

function startTimer() {
    clearInterval(timerHandle);
    var seconds = ROOM.questionTimerSeconds;
    document.getElementById('timerDisplay').textContent = seconds;

    timerHandle = setInterval(function() {
        seconds--;
        document.getElementById('timerDisplay').textContent = seconds;
        if (seconds <= 0) {
            clearInterval(timerHandle);
        }
    }, 1000);
}

/* ── PHASE 2: Reveal ── */
function renderReveal(breakdown) {
    clearInterval(timerHandle);

    var idx = ROOM.currentQuestionIndex;
    var q   = ROOM.questions[idx];

    document.getElementById('revealCounter').textContent =
        'Question ' + (idx + 1) + ' of ' + ROOM.questions.length;
    document.getElementById('revealQuestionText').textContent = q.questionText;

    var counts = {};
    var total  = 0;
    breakdown.forEach(function(b) {
        counts[b.choiceId] = b.count;
        total += b.count;
    });

    renderBreakdown('revealBreakdownList', q.choices, counts, total, true);

    showOnly('phaseReveal');
    lucide.createIcons();
}

/* ── PHASE 3: Leaderboard ── */
function renderLeaderboard(participants, isFinal) {
    var subtitle = isFinal
        ? 'Final results'
        : 'After question ' + (ROOM.currentQuestionIndex + 1) + ' of ' + ROOM.questions.length;

    document.getElementById('leaderboardSubtitle').textContent = subtitle;

    var list = document.getElementById('leaderboardList');
    list.innerHTML = '';

    var medals = ['🥇','🥈','🥉'];

    participants.forEach(function(p, i) {
        var row = document.createElement('div');
        row.className = 'flex items-center gap-3 p-3 rounded-[var(--square)] bg-[var(--bg-dark)]';

        var rank = i < 3 ? medals[i] : (i + 1) + '.';

        row.innerHTML =
            '<span class="w-8 text-center font-bold text-lg">' + rank + '</span>' +
            '<span class="flex-1 font-medium text-[var(--text)]">' + escHtml(p.username) + '</span>' +
            '<span class="font-bold tabular-nums text-[var(--primary)]">' + p.score + ' pts</span>';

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
   SIGNALR CALLBACKS
   ════════════════════════════════════════════════════════════ */

// Fired every time a participant submits an answer (live tally update)
hub.client.updateAnswerBreakdown = function(breakdownJson, answeredCount) {
    var breakdown = typeof breakdownJson === 'string' ? JSON.parse(breakdownJson) : breakdownJson;

    var counts = {};
    var total  = 0;
    breakdown.forEach(function(b) {
        counts[b.choiceId] = b.count;
        total += b.count;
    });

    var idx = ROOM.currentQuestionIndex;
    var q   = ROOM.questions[idx];
    renderBreakdown('breakdownList', q.choices, counts, total, false);

    document.getElementById('answeredCount').textContent =
        answeredCount + ' of ' + ROOM.totalParticipants + ' answered';
};

    hub.client.showReveal = function (correctChoiceId, breakdownJson) {
        if (revealedForIndex === ROOM.currentQuestionIndex) return;
        revealedForIndex = ROOM.currentQuestionIndex;

        var breakdown = typeof breakdownJson === 'string' ? JSON.parse(breakdownJson) : breakdownJson;
        renderReveal(breakdown);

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
        revealedForIndex = -1;
        renderQuestion();
    };

/* ════════════════════════════════════════════════════════════
   CONNECT & START
   ════════════════════════════════════════════════════════════ */
$.connection.hub.start().done(function() {
    hub.server.joinDashboard(ROOM.roomCode);
    renderQuestion();
}).fail(function(err) {
    console.error('SignalR connection failed:', err);
});

function escHtml(str) {
    return str.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
}
</script>

</asp:Content>
