<%@ Page Title="Update Lesson" Language="C#" MasterPageFile="~/Master/Site-Educator.Master" AutoEventWireup="true" CodeBehind="Update.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Lessons.Update" %>

<%@ Register Src="~/Controls/Components/Select.ascx" TagPrefix="Component" TagName="Select" %>

<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<%-- 1shot JSON --%>
<asp:HiddenField ID="FlashcardsJson" runat="server" />
<asp:HiddenField ID="LessonJson" runat="server" />

<div class="max-w-3xl mx-auto py-10 px-4 space-y-8">

    <div
        class="
            p-6 space-y-1
            bg-gradient
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow
        "
    >
        <h1 class="text-2xl font-bold text-[var(--text)]">Update Lesson</h1>
        <p class="text-sm text-[var(--text-muted)]">Fill in the your flashcards below to update your lesson.</p>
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
            <h2 class="text-md font-semibold text-[var(--bg-light)] uppercase tracking-widest">Lesson Details</h2>
        </div>

        <div class="px-6 pb-6 space-y-2">
            <div class="space-y-1">
                <label class="text-sm font-medium text-[var(--text)]">Title <span class="text-[var(--danger)]">*</span></label>
                <asp:TextBox
                    runat="server"
                    ID="LessonTitle"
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
                    ID="LessonDescription"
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

    <%-- flashcard container --%>
    <div id="flashcardsList" class="space-y-4"></div>

    <button
        type="button"
        onclick="addFlashcard()"
        class="
            flex items-center justify-center gap-2
            w-full
            py-3
            rounded-[var(--radius)] border-2 border-dashed border-[var(--primary)] hover:border-[var(--secondary)] 
            text-[var(--primary)] text-sm font-medium hover:text-[var(--secondary)]
            transition-colors
        ">
        <i data-lucide="plus-circle" width="18" height="18"></i>
        Add Flashcard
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

            <i data-lucide="plus" width="18" height="18"></i>

            <span>
                Update Lesson
            </span>

        </asp:LinkButton>
    </div>

</div>

<%-- flashcard template --%>
<template id="flashcardTemplate">
    <div
        data-index=""
        class="
            flashcard-card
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
                <span class="flashcard-label text-xs font-semibold text-[var(--bg-light)] uppercase tracking-widest">Flashcard 1</span>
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
                    onclick="removeFlashcard(this)"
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

        <div class="p-5 pt-0 space-y-4">

            <%-- error msg --%>
            <div class="flashcard-error hidden items-center gap-2 px-4 py-3 rounded-[var(--square)] text-sm text-[var(--bg-light)] font-semibold bg-[var(--danger)]">
                <i data-lucide="alert-circle" width="15" height="15" class="shrink-0"></i>
                <span class="flashcard-error-text"></span>
            </div>

            <div class="type-panel" data-panel="text">
                <label class="text-sm font-medium text-[var(--text)] mb-1 block">Lesson content <span class="text-[var(--danger)]">*</span></label>
                <textarea
                    rows="2"
                    placeholder="Enter your word..."
                    class="flashcard-text w-full px-3 py-2 rounded-[var(--square)] border border-[var(--border)] bg-[var(--bg-light)] text-[var(--text)] text-sm focus:outline-none focus:border-[var(--primary)] input-field transition resize-none"></textarea>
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
                <label class="text-sm font-medium text-[var(--text)] block">Word<span class="text-[var(--danger)]">*</span></label>
                    <div class="choice-row flex items-center gap-2">

                        <input
                            type="text"
                            placeholder="Option..."
                            class="
                                answer-text
                                flex-1 
                                px-3 py-2 
                                bg-[var(--bg-light)] text-[var(--text)] 
                                border border-[var(--border)]
                                text-sm focus:outline-none focus:border-[var(--primary)]
                                rounded-[var(--square)]
                                input-field transition
                            "
                        />

                    </div>
            </div>

        </div>
    </div>
</template>

<div id="templateStorage" class="hidden"></div>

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

    var flashcardCount = 0;

    async function loadComponentTemplates() {
        const imageHtml = await fetch('/controls/components/ImageInput.html').then(response => response.text());
        const audioHtml = await fetch('/controls/components/AudioInput.html').then(response => response.text());

        document.getElementById('templateStorage').innerHTML = imageHtml + audioHtml;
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

    function renumberFlashcards() {
        const flashcards = document.querySelectorAll('.flashcard-card');
        for (let i = 0; i < flashcards.length; i++) {
            const card = flashcards[i];
            card.querySelector('.flashcard-label').textContent ='Flashcard ' + (i + 1);
        }
    }

    window.addFlashcard = function () {

        flashcardCount++;
        var index = flashcardCount;
        var template = document.getElementById('flashcardTemplate');
        var node = template.content.cloneNode(true);
        var card = node.querySelector('.flashcard-card');
        card.dataset.index = index;

        card.querySelector('.flashcard-label').textContent = 'Flashcard ' + index;
        document.getElementById('flashcardsList').appendChild(node);

        var currentCard = document.querySelector( '.flashcard-card[data-index="' + index + '"]');
        var imgWrap = currentCard.querySelector('.image-uploader-wrap');
        var audWrap = currentCard.querySelector('.audio-uploader-wrap');

        buildImageUploader(imgWrap, index);
        buildAudioUploader(audWrap, index);
        clearCardError(currentCard);
        renumberFlashcards();

        if (window.lucide) {
            lucide.createIcons();
        }

        return currentCard;
    };

    window.removeFlashcard = function (button) {
        button.closest('.flashcard-card').remove();
        renumberFlashcards();
    };

    window.switchType = function (button, type) {
        var card = button.closest('.flashcard-card');

        card.querySelectorAll('.type-btn').forEach(function (allButtons) {
            allButtons.classList.remove('active-type');
            allButtons.classList.add('text-[var(--bg-light)]');
        });

        button.classList.add('active-type');
        button.classList.remove('text-[var(--bg-light)]');

        card.querySelectorAll('.type-panel').forEach(function (flashcardPanel) {
            flashcardPanel.classList.add('hidden');
        });

        card.querySelector('[data-panel="' + type + '"]').classList.remove('hidden');
        card.dataset.type = type;

        clearCardError(card);
    };

    function showCardError(card, message) {
        var banner = card.querySelector('.flashcard-error');
        var text = card.querySelector('.flashcard-error-text');
        text.textContent = message;
        banner.classList.remove('hidden');
        banner.classList.add('flex');

        card.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        if (window.lucide) lucide.createIcons();
    }

    function clearCardError(card) {
        var banner = card.querySelector('.flashcard-error');
        banner.classList.add('hidden');
        banner.classList.remove('flex');
    }

    function loadExistingLesson(lessonData) {

        document.getElementById('<%= LessonTitle.ClientID %>').value = lessonData.title || '';
    document.getElementById('<%= LessonDescription.ClientID %>').value = lessonData.description || '';

    setCustomSelectValue('<%= LanguageInput.ClientID %>_selectedValue', lessonData.languageId);
    setCustomSelectValue('<%= DifficultyInput.ClientID %>_selectedValue', lessonData.difficulty);

    lessonData.lessonCards.forEach(function (card) {
        try {

            var flashcard = addFlashcard();

            switchType(flashcard.querySelector('[data-type="' + card.type + '"]'), card.type);

            if (card.type === 'text') {
                flashcard.querySelector('.flashcard-text').value = card.content || '';
            }

            flashcard.querySelector('.answer-text').value = card.answer || '';

            if (card.type === 'image') {
                flashcard.dataset.filepath = card.filePath || '';
                flashcard.querySelector('.image-caption').value = card.caption || '';
                loadExistingImagePreview(flashcard, card, flashcard.dataset.index);
            }

            if (card.type === 'audio') {
                flashcard.dataset.filepath = card.filePath || '';
                flashcard.querySelector('.audio-caption').value = card.caption || '';
                loadExistingAudioPreview(flashcard, card, flashcard.dataset.index);
            }
        } catch (err) {
            console.error('Failed to load flashcard:', card, err);
        }
    });
}

    function setCustomSelectValue(hiddenFieldId, value) {
        if (value === null || value === undefined || value === '') return;

        var hiddenInput = document.getElementById(hiddenFieldId);
        if (!hiddenInput) return;

        var wrapper = hiddenInput.closest('.custom-select-wrapper');
        if (!wrapper) return;

        var option = wrapper.querySelector('.custom-select-option[data-value="' + value + '"]');
        if (option) option.click();
    }

    function loadExistingImagePreview(flashcard, card, index) {
        if (!card.filePath) return;

        var preview = flashcard.querySelector('#imgPreview_' + index);
        var empty = flashcard.querySelector('#imgEmpty_' + index);

        if (!preview || !empty) return;

        preview.src = card.filePath;
        preview.classList.remove('hidden');
        empty.classList.add('hidden');
    }

    function loadExistingAudioPreview(flashcard, card, index) {
        if (!card.filePath) return;

        var audio = flashcard.querySelector('#audEl_' + index);
        var idle = flashcard.querySelector('#audIdle_' + index);
        var chosen = flashcard.querySelector('#audChosen_' + index);
        var name = flashcard.querySelector('#audName_' + index);
        var player = flashcard.querySelector('#audPlayer_' + index);
        var playerName = flashcard.querySelector('#audPlayerName_' + index);

        if (!audio) return;

        audio.src = card.filePath;

        if (idle) idle.classList.add('hidden');
        if (chosen) {
            chosen.classList.remove('hidden');
            chosen.classList.add('flex');
        }
        if (name) name.textContent = card.caption || 'Existing audio';

        if (player) {
            player.classList.remove('hidden');
            player.classList.add('flex');
        }
        if (playerName) playerName.textContent = card.caption || 'Existing audio';
    }

    // submission
    window.prepareSubmit = function () {
        var titleInput = document.getElementById('<%= LessonTitle.ClientID %>');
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

        var cards = document.querySelectorAll('.flashcard-card');

        cards.forEach(function (card) {
            clearCardError(card);
        });

        if (cards.length === 0) {
            return false;
        }

        var flashcards = [];
        var firstErrorCard = null;

        cards.forEach(function (card, index) {
            var type = card.dataset.type || 'text';
            var question = '';
            var caption = '';

            if (type === 'text') {
                question = card.querySelector('.flashcard-text').value.trim();
                if (!question) {
                    showCardError(card, 'Flashcard ' + (index + 1) + ': flashcard text is required.');
                    if (!firstErrorCard) firstErrorCard = card;
                    return;
                }
            } else if (type === 'image') {
                caption = card.querySelector('.image-caption').value.trim();
            } else if (type === 'audio') {
                caption = card.querySelector('.audio-caption').value.trim();
            }

            const answer = card.querySelector('.answer-text').value.trim();

            if (!answer) {
                showCardError(card,'Flashcard ' + (index + 1) + ': answer is required.');
                if (!firstErrorCard) {
                    firstErrorCard = card;
                }
                return;
            }

            flashcards.push({
                index: card.dataset.index,
                type: type,
                content: question,
                answer: answer,
                caption: caption,
                filePath: card.dataset.filepath || null
            });
        });

        if (firstErrorCard) return false;

        console.log(JSON.stringify(flashcards));
        document.getElementById('<%= FlashcardsJson.ClientID %>').value = JSON.stringify(flashcards);
        return true;
    };

    window.addEventListener('DOMContentLoaded', async function () {
            await loadComponentTemplates();

            const lessonData = JSON.parse(document.getElementById('<%= LessonJson.ClientID %>').value || '{}');

            if (lessonData.lessonCards && lessonData.lessonCards.length) {
                loadExistingLesson(lessonData);
            }
            else {
                addFlashcard();
            }
        }
    );

    document.getElementById('flashcardsList').addEventListener('input', function (e) {
        var card = e.target.closest('.flashcard-card');
        if (card) clearCardError(card);
    });

    document.getElementById('flashcardsList').addEventListener('change', function (e) {
        var card = e.target.closest('.flashcard-card');
        if (card) clearCardError(card);
    });

    document.getElementById('<%= LessonTitle.ClientID %>').addEventListener('input', function () {
        var banner = document.getElementById('pageErrorBanner');
        if (this.value.trim()) {
            banner.classList.add('hidden');
            banner.classList.remove('flex');
        }
    });

})();
</script>

</asp:Content>
