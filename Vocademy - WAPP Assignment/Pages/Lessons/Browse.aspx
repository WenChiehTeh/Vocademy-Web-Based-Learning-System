<%@ Page Title="Browse Lessons" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="Browse.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Lessons.Browse" %>

<%@ Register Src="~/Controls/Components/ButtonTable.ascx" TagPrefix="component" TagName="ButtonTable" %>
<%@ Register Src="~/Controls/Components/Badge.ascx" TagPrefix="component" TagName="Badge"
%>

<asp:Content
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>

    <div class="p-6 space-y-6">
        <div
            class="
                p-6 space-y-1
                bg-gradient
                border-[var(--border-card)] border-t border-t-[var(--highlight)]
                rounded-[var(--radius)] box-shadow
            "
        >
            <h1 class="text-3xl font-bold text-[var(--text)]">Browse Lessons</h1>
            <p class="text-[var(--text-muted)]">Browse all available lessons</p>
        </div>

        <div class="px-6 py-4">

            <component:ButtonTable
                ID="LessonCardTable"
                runat="server"
                EntityName="lesson"
                EntityNameSingular="lesson"
                KeyField="LessonID"
                NavigateUrl="/Pages/Lessons/TakeLesson.aspx?lessonId={0}"
                LanguageColumn="LanguageName"
                PageSize="6"
            >

                    <ItemTemplate>
                        <div class="flex flex-col justify-between items-start gap-2">

                                <h2 class="text-md font-semibold text-[var(--text)] uppercase tracking-widest">
                                    <%# Eval("Title") %>
                                </h2>

                                <div class="flex flex-row gap-2">                           

                                    <component:Badge runat="server" Text='<%# Eval("LanguageName") %>' Variant="primary"/>

                                    <component:Badge runat="server" Text='<%# Eval("Difficulty") %>'
                                        Variant='<%#
                                            Eval("Difficulty").ToString() == "Beginner"
                                                ? "success"
                                                : Eval("Difficulty").ToString() == "Intermediate"
                                                    ? "warning"
                                                    : "danger"
                                        %>'
                                    />

                                </div>

                                <p class="text-[var(--text-muted)] line-clamp-2">
                                    <%# Eval("Description") %>
                                </p>

                                <div class="flex gap-4">

                                <div class="flex items-center gap-1 text-sm text-[var(--text-muted)]">
                                    <i data-lucide="star" width="16" height="16" class="text-yellow-400 fill-yellow-400"></i>
                                    <span>4.8</span>
                                </div>

                                <div class="flex items-center gap-1 text-sm text-[var(--text-muted)]">
                                    <i data-lucide="users" width="16" height="16"></i>
                                    <span>12 Attempts</span>
                                </div>

                            </div>

                        </div>
                    </ItemTemplate>

            </component:ButtonTable>

        </div>

    </div>

</asp:Content>