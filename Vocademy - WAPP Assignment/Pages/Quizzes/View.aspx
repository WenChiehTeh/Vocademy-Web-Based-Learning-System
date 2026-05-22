<%@ Page Title="View Quiz" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="View.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Quizzes.View" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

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

<script>
(function () {

    const data = document.getElementById('<%= QuizJson.ClientID %>').value;

    if (!data) {
        return;
    }

    const quizData = JSON.parse(data);

    console.log(quizData);

    document.getElementById('title').textContent = quizData.title;
    document.getElementById('difficulty').textContent = quizData.difficulty;
    document.getElementById('language').textContent = quizData.languageName;
    document.getElementById('description').textContent = quizData.description || '';

    const difficulty = document.getElementById('difficulty');
    switch (quizData.difficulty) {
        case "Beginner":
            difficulty.style.backgroundColor = "var(--success)";
            break;

        case "Intermediate":
            difficulty.style.backgroundColor = "var(--warning)";
            break;

        case "Hard":
            difficulty.style.backgroundColor = "var(--danger)";
            break;
    }

    const container = document.getElementById('questionsContainer');
    quizData.questions.forEach(function (question, index) {
        const card = document.createElement('div');
        card.className = `
            bg-gradient
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow overflow-hidden
            overflow-hidden
        `;

        let mediaHtml = '';

        // TEXT
        if (question.type === 'text') {

            mediaHtml = `
                <div class="space-y-2">
                    <p class="
                        text-lg
                        font-medium
                        text-[var(--text)]
                        leading-relaxed
                    ">
                        ${escapeHtml(question.question || '')}
                    </p>
                </div>
            `;
        }

        // IMAGE
        else if (question.type === 'image') {

            mediaHtml = `
                <div class="space-y-3">
                    
                    <img
                        src="${question.filePath}"
                        alt="Question Image"
                        class="
                            w-full
                            max-h-[400px]
                            object-cover
                            rounded-[var(--square)]
                            border border-[var(--border)]
                        "
                    />

                    ${
                        question.caption
                        ? `
                            <p class="
                                text-sm
                                italic
                                text-[var(--text-muted)] text-center
                            ">
                                ${escapeHtml(question.caption)}
                            </p>
                        `
                        : ''
                    }

                </div>
            `;
        }

        // AUDIO
        else if (question.type === 'audio') {

            const fileName = question.filePath.split('/').pop();

            mediaHtml = `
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
                                onclick="
                                    const audio = document.getElementById('audio_${index}');
                                    
                                    if (!audio) {
                                        return;
                                    }

                                    if (audio.paused) {
                                        audio.play();
                                        this.innerHTML = '<i data-lucide=\\'pause\\' width=\\'16\\' height=\\'16\\'></i>';
                                    } else {
                                        audio.pause();
                                        this.innerHTML = '<i data-lucide=\\'play\\' width=\\'16\\' height=\\'16\\'></i>';
                                    }
                                "
                                class="
                                    flex items-center justify-center
                                    w-9 h-9 shrink-0
                                    rounded-full
                                    bg-[var(--primary)] hover:bg-[var(--secondary)]
                                    text-[var(--bg-dark)]
                                    transition
                                "
                            >
                                <i data-lucide="play" width="14" height="16"></i>
                            </button>

                            <div class="min-w-0">
                                ${question.caption
                                    ?
                                    `
                                        <p class="
                                            text-sm font-medium
                                            text-[var(--text)]
                                            truncate
                                        ">
                                            ${escapeHtml(question.caption)}
                                        </p>
                                    `
                                    : ''
                                }
                            </div>
                        </div>
                    </div>
                    <audio id="audio_${index}" style="display:none;">
                        <source src="${question.filePath}" />
                    </audio>
                </div>
            `;
        }

        let choicesHtml = '';

        question.choices.forEach(function (choice, choiceIndex) {

            const isCorrect = choice.correct;

            choicesHtml += `
                <div
                    class="
                        flex items-center gap-3
                        p-3
                        bg-[var(--bg-light)]
                        rounded-[var(--square)]
                        border
                        transition
                        ${isCorrect
                            ?
                                `border-[var(--success)]`
                            :
                                `border-[var(--border)]`
                        }
                    "
                >

                    <div
                        class="
                            flex items-center justify-center
                            shrink-0
                            w-5 h-5
                            rounded-full
                            ${isCorrect
                                ?
                                    `
                                        bg-[var(--success)]
                                        text-[var(--bg-dark)]
                                    `
                                :
                                    `
                                        border border-[var(--border)]
                                    `
                            }
                        "
                    >

                        ${isCorrect
                            ?
                                `
                                    <i data-lucide="check" width="12" height="12"></i>
                                `
                            : ''
                        }

                    </div>

                    <span
                        class="
                            text-sm
                            ${isCorrect
                                ?
                                    `
                                        text-[var(--success)]
                                        font-medium
                                    `
                                :
                                    `
                                        text-[var(--text)]
                                    `
                            }
                        "
                    >
                        ${escapeHtml(choice.text)}
                    </span>

                </div>
            `;
        });

        card.innerHTML = `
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
                    <i
                        data-lucide="circle-help"
                        width="14"
                        height="14"
                    ></i>

                    <span>
                        Question ${index + 1}
                    </span>
                </div>
            </div>

            <div class="p-5 space-y-5">

                ${mediaHtml}

                <div class="space-y-3">
                    ${choicesHtml}
                </div>

            </div>
        `;

        container.appendChild(card);
    });

    function escapeHtml(value) {

        if (!value) return '';

        return value
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#039;');
    }

})();
</script>

</asp:Content>