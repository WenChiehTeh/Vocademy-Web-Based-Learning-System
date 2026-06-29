<%@ Page Title="View All Educators" Language="C#" MasterPageFile="~/Master/Site-Admin.Master" AutoEventWireup="true" CodeBehind="ViewAll.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Educators.ViewAll" %>

<%@ Register Src="~/Controls/Components/Table.ascx" TagPrefix="Component" TagName="DataTable" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="Title" runat="server"></asp:Content>

<asp:Content ID="Breadcrumbs" ContentPlaceHolderID="Breadcrumbs" runat="server">

    <a href="#" class="text-[var(--text)] text-sm">
        Accounts
    </a>

    <span class="text-[var(--text)]">/</span>

    <a href="#" class="text-[var(--text)] text-sm font-medium">
        Educators
    </a>

    <span class="text-[var(--text)] font-medium">/</span>

</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div
        class="
            mt-6 px-6 py-3
            box-shadow bg-gradient rounded-[var(--square)]
            overflow-hidden
        "
    >
        <h1 class="text-lg font-semibold">Educators</h1>
        <p class="text-sm font-normal">Showing all educators</p>

        <Component:DataTable runat="server" ID="UserTable" />
    </div>
</asp:Content>