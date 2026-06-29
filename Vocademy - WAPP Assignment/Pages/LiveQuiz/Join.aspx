<%@ Page Title="Join Room" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="Join.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.LiveQuiz.Join" %>

<asp:Content
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>

<asp:TextBox
    ID="txtRoomCode"
    runat="server" />

<asp:Button
    ID="btnJoin"
    runat="server"
    Text="Join Room"
    OnClick="btnJoin_Click" />

</asp:Content>