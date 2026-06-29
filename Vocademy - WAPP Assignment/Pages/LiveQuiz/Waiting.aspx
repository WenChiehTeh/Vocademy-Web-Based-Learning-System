<%@ Page Title="Waiting Room" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="WaitingRoom.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.LiveQuiz.Waiting" %>

<asp:Content
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>

    <asp:HiddenField
        ID="hiddenRoomCode"
        runat="server" />

    <div class="p-6 max-w-3xl mx-auto py-12 space-y-6">

        <div
            class="
                p-6 space-y-1
                bg-gradient
                border-[var(--border-card)] border-t border-t-[var(--highlight)]
                rounded-[var(--radius)] box-shadow
            "
        >
            <h1 class="text-3xl font-bold text-[var(--text)]">Waiting Room</h1>
            <p class="text-[var(--text-muted)]">Waiting for the host to start the quiz...</p>
        </div>

        <div class="px-8">
            
            <div class="">
                <div 
                    class="
                        flex flex-col
                        p-6
                        card
                        box-shadow rounded-[var(--radius)] 
                    "
                >
                    <p class="mb-2 text-center font-semibold text-2xl text-[var(--text)]">Room Code</p>
                    <p class="text-center font-bold text-5xl tracking-widest text-[var(--primary)]">
                        <asp:Literal
                            ID="litRoomCode"
                            runat="server" />
                    </p>
                </div>
            </div>
        </div>

        <div class="flex flex-row gap-4 justify-center">
            <div class="p-6 card rounded-[var(--radius)] box-shadow">

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <p class="text-xs uppercase tracking-widest font-semibold text-[var(--text-muted)]">Host</p>

                        <div class="flex flex-row items-center gap-2 mt-1">

                            <i data-lucide="clipboard-check" class="w-4 h-4 text-[var(--primary)]"></i>
                            <p class="text-xl font-semibold text-[var(--text)]">
                                <asp:Literal
                                    ID="litQuizTitle"
                                    runat="server" 
                                />
                            </p>

                        </div>
                    </div>

                </div>

            </div>

            <div class="p-6 card rounded-[var(--radius)] box-shadow">

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div>
                        <p class="text-xs uppercase tracking-widest font-semibold text-[var(--text-muted)]">Host</p>

                        <div class="flex flex-row items-center gap-2 mt-1">

                            <i data-lucide="user-round" class="w-4 h-4 text-[var(--primary)]"></i>
                            <p class="text-xl font-semibold text-[var(--text)]">
                                <asp:Literal
                                    ID="litHostName"
                                    runat="server"
                                />
                            </p>

                        </div>
                    </div>

                </div>

            </div>
        </div>

        <div 
            class="
                p-6 mt-8
                bg-[var(--bg)]
                rounded-[var(--radius)] box-shadow overflow-hidden
            "
        >

            <div 
                class="
                    flex items-center gap-3
                    -m-6 mb-6 px-5 py-4
                    bg-[var(--primary)] box-shadow
                "
            >
                <i data-lucide="users" class="w-4 h-4 text-[var(--bg-light)]"></i>
                <span class="text-xs font-semibold text-[var(--bg-light)] uppercase tracking-widest">Participants</span>
            </div>

            <div
                id="participantList"
                runat="server"
                class="mt-4 space-y-2">
            </div>
        </div>

    </div>

    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="/Scripts/jquery.signalR-2.4.3.min.js"></script>
    <script src="/signalr/hubs"></script>

    <script>

        const roomCode = document.getElementById('<%= hiddenRoomCode.ClientID %>').value;
        const hub = $.connection.quizHub;

        hub.client.participantJoined = function(username) {
            const list = document.getElementById('<%= participantList.ClientID %>');

                list.insertAdjacentHTML(
                    'beforeend',

                    `
                    <div class="
                        flex items-center gap-3
                        p-3
                        card
                        rounded-[var(--square)]
                    ">
                        <span>${username}</span>
                    </div>
                `
                );

                lucide.createIcons();
            };

            hub.client.quizStarted = function () {
                window.location = '/Pages/LiveQuiz/Live.aspx?roomCode=' + roomCode;
            };

            $.connection.hub.start().done(function () {
                hub.server.joinRoom(roomCode);
            });

            $.connection.hub.start().done(function () {
                hub.server.joinRoom(roomCode);
            });

    </script>

</asp:Content>