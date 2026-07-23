<%@ Page Title="Create Room" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="Room.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.LiveQuiz.Room" %>

<asp:Content
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>

    <asp:Panel
    ID="panelSetup"
    runat="server">

    <div class="max-w-3xl mx-auto">

        <div class="card p-6 rounded-[var(--radius)]">

        <h1 class="text-2xl font-bold text-[var(--text)]">Create a Room</h1>
        <p class="text-sm text-[var(--text-muted)]">Create a room for other participants to join the quiz</p>

            <div class="grid md:grid-cols-2 gap-4 mt-6">

                <div>
                    <label class="text-sm font-medium text-[var(--text)]">Points Per Question</label>

                    <asp:TextBox
                        ID="txtPoints"
                        runat="server"
                        Text="100"
                        CssClass="
                            w-full 
                            px-3 py-2 
                            rounded-[var(--square)] border border-[var(--border)] 
                            bg-[var(--bg-light)] text-[var(--text)] text-sm 
                            input-field transition
                        " 
                    />
                </div>

                <div>
                    <label class="text-sm font-medium text-[var(--text)]">Timer Per Question (Seconds)</label>

                    <asp:TextBox
                        ID="txtTimer"
                        runat="server"
                        Text="20"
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

            <div class="mt-6 flex justify-end">

                <asp:Button
                    ID="Button1"
                    runat="server"
                    Text="Create Room"
                    CssClass="
                        px-6 py-3
                        bg-[var(--primary)] hover:bg-[var(--secondary)]
                        font-semibold text-sm text-[var(--bg-light)]
                        rounded-[var(--radius)] button-shadow
                        cursor-pointer transition duration-200
                   "
                    OnClick="btnCreateRoom_Click" />

            </div>

        </div>

    </div>

</asp:Panel>

<asp:Panel
    ID="panelLobby"
    runat="server">

    <asp:HiddenField
        ID="hiddenRoomCode"
        runat="server" />

    <div class="max-w-5xl mx-auto py-8">

        <div class="card rounded-[var(--radius)] overflow-hidden">

            <!-- Header -->
            <div class="
                    flex items-center justify-between
                    px-6 py-4
                    bg-[var(--primary)]
                    box-shadow
                ">

                <div class="flex items-center gap-3">
                    <i data-lucide="radio" class="w-5 h-5 text-[var(--bg-light)]"></i>

                    <h1 class="
                            text-xl
                            font-semibold
                            text-[var(--bg-light)]
                        ">
                        Live Quiz Lobby
                    </h1>
                </div>

                <div class="
                        px-3 py-1
                        rounded-full
                        bg-white/10
                        text-xs
                        font-semibold
                        text-[var(--bg-light)]
                        uppercase
                    ">
                    Waiting
                </div>

            </div>

            <div class="p-6 space-y-6">

                <!-- Room Information -->
                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">

                    <div class="
                            card
                            p-5
                            rounded-[var(--square)]
                        ">

                        <div class="flex items-center gap-2">
                            <i data-lucide="hash" class="w-4 h-4 text-[var(--primary)]"></i>

                            <span class="
                                    text-xs
                                    uppercase
                                    tracking-widest
                                    font-semibold
                                    text-[var(--text-muted)]
                                ">
                                Room Code
                            </span>
                        </div>

                        <p class="
                                mt-2
                                text-3xl
                                font-bold
                                tracking-wider
                                text-[var(--text)]
                            ">
                            <asp:Literal
                                ID="litRoomCode"
                                runat="server" />
                        </p>

                    </div>

                    <div class="
                            card
                            p-5
                            rounded-[var(--square)]
                        ">

                        <div class="flex items-center gap-2">
                            <i data-lucide="users" class="w-4 h-4 text-[var(--primary)]"></i>

                            <span class="
                                    text-xs
                                    uppercase
                                    tracking-widest
                                    font-semibold
                                    text-[var(--text-muted)]
                                ">
                                Participants
                            </span>
                        </div>

                        <p class="
                                mt-2
                                text-3xl
                                font-bold
                                text-[var(--text)]
                            ">
                            <span
                                id="participantCount"
                                runat="server">
                                0
                            </span>

                            <span class="text-[var(--text-muted)]">
                                / 10
                            </span>
                        </p>

                    </div>

                </div>

                <!-- Participant List -->
                <div class="
                        card
                        rounded-[var(--square)]
                        overflow-hidden
                    ">

                    <div class="
                            flex items-center gap-2
                            px-5 py-4
                            bg-[var(--primary)]
                            box-shadow
                        ">

                        <i data-lucide="users-round"
                           class="w-4 h-4 text-[var(--bg-light)]">
                        </i>

                        <span class="
                                text-sm
                                font-semibold
                                text-[var(--bg-light)]
                            ">
                            Joined Participants
                        </span>

                    </div>

                    <div
                        id="participantList"
                        runat="server"
                        class="p-4 space-y-2">
                    </div>

                </div>

                <!-- Actions -->
                <div class="
                        flex justify-end gap-3
                    ">

                    <asp:Button
                        ID="btnStartQuiz"
                        runat="server"
                        Text="Start Quiz"
                        CssClass="
                            px-6 py-3
                            bg-[var(--primary)]
                            hover:bg-[var(--secondary)]
                            text-[var(--bg-light)]
                            rounded-[var(--radius)]
                            button-shadow
                            font-semibold
                            transition
                            cursor-pointer
                        "
                        OnClick="btnStartQuiz_Click" />

                </div>

            </div>

        </div>

    </div>
</asp:Panel>

<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="/Scripts/jquery.signalR-2.4.3.min.js"></script>
<script src="/signalr/hubs"></script>

<script>

    const roomCode = document.getElementById('<%= hiddenRoomCode.ClientID %>').value;
    const hub = $.connection.quizHub;

    $.connection.hub.start()
        .done(function () {
            console.log("Connected");
            hub.server.joinRoom(roomCode);
        })
        .fail(function (err) {
            console.log("SignalR Error", err);
        });

    hub.client.participantJoined = function (username) {
        const list = document.getElementById('<%= participantList.ClientID %>');
        const countEl = document.getElementById('<%= participantCount.ClientID %>');

        list.insertAdjacentHTML(
            'beforeend',
            `
            <div class="
                card
                flex items-center gap-3
                w-full
                px-4 py-3
                bg-gradient gradient-hover
                text-left text-[var(--text)]
                rounded-[var(--square)] border-[var(--border)]
                transition-all duration-150
            ">
                <i data-lucide="user-round" class="w-4 h-4 text-[var(--primary)]"></i>
                <span>${username}</span>
            </div>
        `
        );

        countEl.textContent = parseInt(countEl.textContent, 10) + 1;

        lucide.createIcons();
    };

    hub.client.quizStarted = function () {
        window.location = '/Pages/LiveQuiz/Live.aspx?roomCode=' + roomCode;
    };

</script>

</asp:Content>
