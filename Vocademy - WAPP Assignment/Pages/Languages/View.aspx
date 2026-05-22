<%@ Page Title="View Language" Language="C#" MasterPageFile="~/Master/Site-Admin.Master" AutoEventWireup="true" CodeBehind="View.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Languages.View" %>

<%@ Register Src="~/Controls/Components/Badge.ascx" TagPrefix="uc" TagName="Badge" %>

    <asp:Content ID="Breadcrumbs" ContentPlaceHolderID="Breadcrumbs" runat="server">

        <a href='<%= ResolveUrl("~/Pages/Languages/ViewAll.aspx") %>'  class="text-[var(--text)] text-sm">
            Languages
        </a>

        <span class="text-[var(--text)] font-medium">/</span>

        <a href="#" class="text-[var(--text)] text-sm font-medium">
            <asp:Label ID="breadcrumbLanguage" runat="server" />
        </a>

        <span class="text-[var(--text)] font-medium">/</span>

    </asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="mt-6 grid grid-cols-1 gap-6">
    <div class="space-y-6">
        <div class="
                p-6
                rounded-[var(--square)]
                bg-gradient
                box-shadow
            "
        >
            <div class="flex items-center gap-4 mb-6">
                <div>
                    <h1 class="text-2xl font-bold">
                        <asp:Label ID="nameLabel" runat="server" CssClass="text-[var(--text)] break-all" />
                    </h1>

                    <p class="text-[var(--text-muted)]">
                        <asp:Label ID="codeLabel" runat="server" CssClass="text-[var(--text)] break-all" />
                    </p>
                </div>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">

                <div class="bg-[var(bg-light)]">
                    <p class="mb-1 tracking-widest text-[var(--text-muted)] text-xs uppercase">Language Name</p>
                    <p class="font-medium">
                        <asp:Label ID="nameDisplayLabel" runat="server" CssClass="text-[var(--text)] break-all" />
                    </p>
                </div>

                <div>
                    <p class="mb-1 tracking-widest text-[var(--text-muted)] text-xs uppercase">Language Code</p>
                    <p class="font-medium">
                        <asp:Label ID="codeDisplayLabel" runat="server" CssClass="text-[var(--text)] break-all" />
                    </p>
                </div>

                <div>
                    <p class="mb-1 tracking-widest text-[var(--text-muted)] text-xs uppercase">Native Name</p>
                    <p class="font-medium">
                        <asp:Label ID="nativeNameLabel" runat="server" CssClass="text-[var(--text)] break-all" />
                    </p>
                </div>

            </div>
        </div>
    </div>

    <div class="space-y-6">
        <div class="
            p-6
            rounded-[var(--square)]
            bg-gradient
            box-shadow
        ">

            <h2 class="text-lg font-semibold mb-4">Language Metadata</h2>

            <div class="space-y-4">

                <div>
                    <p class="mb-1 tracking-widest text-[var(--text-muted)] text-xs uppercase">Status</p>
                    <uc:Badge ID="statusBadge" runat="server" CssClass="text-[var(--text)] break-all" />
                </div>

                <div>
                    <p class="mb-1 tracking-widest text-[var(--text-muted)] text-xs uppercase">Created At</p>
                    <p class="font-medium break-words">
                        <asp:Label ID="createdAtLabel" runat="server" CssClass="text-[var(--text)] break-all" />
                    </p>
                </div>

                <div>
                    <p class="mb-1 tracking-widest text-[var(--text-muted)] text-xs uppercase">Updated At</p>
                    <p class="font-medium break-words">
                        <asp:Label ID="updatedAtLabel" runat="server" CssClass="text-[var(--text)] break-all" />
                    </p>
                </div>

                <div>
                    <p class="mb-1 tracking-widest text-[var(--text-muted)] text-xs uppercase">Created By</p>
                    <p class="font-medium">
                        <asp:Label ID="createdByLabel" runat="server" CssClass="text-[var(--text)] break-all" />
                    </p>
                </div>

            </div>
        </div>
    </div>
</div>

</asp:Content>