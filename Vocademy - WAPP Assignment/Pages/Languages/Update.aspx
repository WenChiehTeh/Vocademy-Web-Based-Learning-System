<%@ Page Title="Update Language" Language="C#" MasterPageFile="~/Master/Site-Admin.Master" AutoEventWireup="true" CodeBehind="Update.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Languages.Update" %>

<%@ Register Src="~/Controls/Components/Select.ascx" TagPrefix="Component" TagName="Select" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="Title" runat="server"></asp:Content>

<asp:Content ID="Breadcrumbs" ContentPlaceHolderID="Breadcrumbs" runat="server">

    <a href='<%= ResolveUrl("~/Pages/Languages/ViewAll.aspx") %>' class="text-[var(--text-muted)] text-sm hover:text-[var(--text)] transition">
        Languages
    </a>

    <span class="text-[var(--text-muted)]">/</span>

    <a href="#" class="text-[var(--text)] text-sm font-medium">
        <asp:Label ID="breadcrumbLanguage" runat="server" />
    </a>

    <span class="text-[var(--text)] font-medium">/</span>

</asp:Content>

<asp:Content ID="Content" ContentPlaceHolderID="MainContent" runat="server">

<div class="w-full mt-8">
    <div class="grid grid-cols-1 xl:grid-cols-4 gap-6 items-start">
        <div class="xl:col-span-2">
            <div class="bg-[var(--bg)] rounded-[var(--radius)] box-shadow overflow-hidden">

                <div class="px-6 py-4 bg-[var(--bg-light)] box-shadow">

                    <h1 class="text-2xl font-semibold tracking-tight text-[var(--text)]">Update Language</h1>
                    <p class="text-sm text-[var(--text-muted)] mt-1">Updating a language</p>

                </div>

                <div class="p-6">

                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">

                        <div class="space-y-1">
                            <label class="block text-[var(--text-muted)] text-xs font-medium uppercase tracking-wide">Language Name</label>
                            <asp:TextBox ID="nameInput" runat="server" placeholder="Enter language name" CssClass="input-field w-full h-9 px-3 py-1 bg-[var(--bg-light)] text-sm rounded-[var(--square)] border border-[var(--border)] transition"/>
                            <asp:Label ID="nameError" runat="server" CssClass="block text-[var(--danger)] text-sm font-medium" Visible="false"/>
                        </div>

                        <div class="space-y-1">
                            <label class="block text-[var(--text-muted)] text-xs font-medium uppercase tracking-wide">Language Code</label>
                            <asp:TextBox ID="codeInput" runat="server" placeholder="Enter language code" CssClass="input-field w-full h-9 px-3 py-1 bg-[var(--bg-light)] text-sm rounded-[var(--square)] border border-[var(--border)] transition"/>
                            <asp:Label ID="codeError" runat="server" CssClass="block text-[var(--danger)] text-sm font-medium" Visible="false"/>
                        </div>

                        <div class="space-y-1">
                            <label class="block text-[var(--text-muted)] text-xs font-medium uppercase tracking-wide">Native Name</label>
                            <asp:TextBox ID="nativeInput" runat="server" placeholder="Enter language native name" CssClass="input-field w-full h-9 px-3 py-1 bg-[var(--bg-light)] text-sm rounded-[var(--square)] border border-[var(--border)] transition"/>
                            <asp:Label ID="nativeError" runat="server" CssClass="block text-[var(--danger)] text-sm font-medium" Visible="false"/>
                        </div>

                        <div class="space-y-1">
                            <label class="block text-[var(--text-muted)] text-xs font-medium uppercase tracking-wide">Status</label>
                            <Component:Select ID="statusInput" runat="server" Placeholder="Select Status"/>
                            <asp:Label ID="statusError" runat="server" CssClass="block text-[var(--danger)] text-sm font-medium" Visible="false"/>
                        </div>

                    </div>

                    <div class="
                        flex items-center justify-end gap-4
                        mt-8 pt-6
                        border-t border-[var(--border)]
                    ">

                        <a
                            href='<%= ResolveUrl("~/Pages/Languages/ViewAll.aspx") %>'
                            class="
                                flex flex-column gap-1
                                h-10
                                px-3 py-2
                                inline-flex items-center gap-2
                                hover:bg-[var(--primary)]
                                font-semibold text-sm text-[var(--primary)] hover:text-[var(--bg-light)]
                                rounded-[var(--radius)] border border-[var(--primary)]
                                transition cursor-pointer
                            "
                        >
                                <i data-lucide="x" width="18" height="18"></i>
                                <span>
                                    Cancel
                                </span>
                        </a>

                        <asp:LinkButton
                            ID="submitBtn"
                            runat="server"
                            OnClick="updateLanguage"
                            CssClass="
                                h-10
                                px-5 py-2
                                inline-flex items-center gap-2
                                bg-[var(--primary)] hover:bg-[var(--secondary)]
                                font-semibold text-sm text-[var(--bg-light)]
                                shadow-l rounded-[var(--radius)]
                                transition border-0 border-t-1 border-t-[var(--highlight)] cursor-pointer
                            "
                        >

                            <i data-lucide="edit" width="20" height="20"></i>
                            <span>
                                Update Language
                            </span>

                        </asp:LinkButton>

                    </div>
                </div>
            </div>
        </div>
        
        <div class="space-y-6">
            <div class="bg-gradient rounded-[var(--radius)] box-shadow overflow-hidden">

                <div class="flex items-center gap-2 px-5 py-3 mb-4 bg-[var(--primary)] box-shadow">
                    <i data-lucide="languages" class="text-[var(--bg-light)]" width="18" height="18"></i>
                    <h2 class="text-sm font-semibold text-[var(--bg-light)]">Language Guidelines</h2>
                </div>

                <div class="m-5 space-y-4 text-sm text-[var(--text-muted)]">

                    <div>
                        <p class="font-medium text-[var(--text)] mb-1">
                            Language Name
                        </p>

                        <p>
                            Use the language spelled in English.
                        </p>
                    </div>

                    <div>
                        <p class="font-medium text-[var(--text)] mb-1">
                            Language Code
                        </p>

                        <p>
                            Use standard ISO language codes. (e.g. EN, BM, or ZH)
                        </p>
                    </div>

                    <div>
                        <p class="font-medium text-[var(--text)] mb-1">
                            Native Name
                        </p>

                        <p>
                            Use the language’s original writing system.
                        </p>
                    </div>

                    <div>
                        <p class="font-medium text-[var(--text)] mb-1">
                            Status
                        </p>

                        <p>
                            Controls the status for quizzes and lessons in that languages.
                        </p>
                    </div>

                </div>

            </div>
        </div>
    </div>
</div>

</asp:Content>