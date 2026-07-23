<%@ Page Title="Join Room" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="Join.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.LiveQuiz.Join" %>

<asp:Content
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>

<div class="flex justify-center py-12">
    <div
        class="
            w-full max-w-2xl
            p-8
            bg-gradient
            rounded-[var(--radius)]
            box-shadow
        "
    >

        <div class="text-center mb-8">

            <h1 class="text-3xl font-bold text-[var(--text)]">
                Join Live Quiz
            </h1>

            <p class="mt-2 text-sm text-[var(--text-muted)]">
                Enter the room code shared by your instructor to participate.
            </p>
        </div>

        <div class="flex gap-4">

            <asp:TextBox
                ID="txtRoomCode"
                runat="server"
                CssClass="
                    flex-1
                    px-5 py-4
                    text-lg
                    tracking-[0.3em]
                    uppercase
                    text-center
                    rounded-[var(--radius)]
                    border border-[var(--border)]
                    bg-[var(--bg-light)]
                    text-[var(--text)]
                    input-field
                    transition
                "
                placeholder="ROOM CODE"
                MaxLength="6"
            />

            <asp:Button
                ID="btnJoin"
                runat="server"
                Text="Join"
                OnClick="btnJoin_Click"
                CssClass="
                    w-[30%]
                    px-4 py-2
                    bg-[var(--primary)]
                    hover:bg-[var(--secondary)]
                    text-white
                    font-semibold
                    rounded-[var(--radius)]
                    button-shadow
                    transition
                    cursor-pointer
                "
            />

        </div>

    </div>
</div>

</asp:Content>