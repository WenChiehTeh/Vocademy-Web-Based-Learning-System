<%@ Page Title="View All Quizzes" Language="C#" MasterPageFile="~/Master/Site-Educator.Master" AutoEventWireup="true" CodeBehind="ViewAll.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Quizzes.ViewAll" %>

<%@ Register Src="~/Controls/Components/CardTable.ascx" TagPrefix="component" TagName="CardTable" %>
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
            <h1 class="text-3xl font-bold text-[var(--text)]">My Quizzes</h1>
            <p class="text-[var(--text-muted)]">View and manage your created quizzes.</p>
        </div>

        <div class="px-6 py-4 rounded-[var(--square)] bg-[var(--bg)] box-shadow">

            <component:CardTable ID="QuizCardTable" runat="server">

                    <ItemTemplate>
                        <div 
                            class="
                                flex flex-row justify-between
                                -m-6 mb-4 px-6 py-3
                                bg-[var(--primary)]
                                box-shadow
                            "
                        >
                                <h2 class="text-md font-semibold text-[var(--bg-light)] uppercase tracking-widest">
                                    <%# Eval("Title") %>
                                </h2>

                                <component:Badge
                                    runat="server"
                                    Text='<%#
                                        Eval("IsApproved") == DBNull.Value
                                            ? "Pending"
                                            : Convert.ToBoolean(Eval("IsApproved"))
                                                ? "Approved"
                                                : "Rejected"
                                    %>'
                                    Variant='<%#
                                        Eval("IsApproved") == DBNull.Value
                                            ? "warning"
                                            : Convert.ToBoolean(Eval("IsApproved"))
                                                ? "success"
                                                : "danger"
                                    %>'
                                />
                        </div>
                        <div class="flex flex-col justify-between items-start gap-2">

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

                        </div>
                    
                        <div class="
                            flex justify-between items-center flex-wrap
                            mt-5 px-4 py-2
                            bg-gradient
                            depth-shadow rounded-[var(--square)]
                        ">

                            <div class="flex items-center gap-4">

                                <div class="flex items-center gap-1 text-sm text-[var(--text-muted)]">
                                    <i data-lucide="star" width="16" height="16" class="text-yellow-400 fill-yellow-400"></i>
                                    <span>
                                        <%# Convert.ToInt32(Eval("TotalRatings")) > 0
                                                ? Eval("AverageRating", "{0:0.0}")
                                                : "No Ratings" %>
                                    </span>
                                </div>

                                <div class="flex items-center gap-1 text-sm text-[var(--text-muted)]">
                                    <i data-lucide="users" width="16" height="16"></i>
                                    <span><%# Eval("AttemptCount") %> Attempts</span>
                                </div>

                            </div>

                            <div class="flex items-center gap-2">

                                <div class="flex items-center gap-1 text-sm text-[var(--text-muted)]">
                                    <i data-lucide="calendar-days" width="16" height="16"></i>
                                    <span><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></span>
                                </div>

                            </div>
                        </div>
                    </ItemTemplate>

            </component:CardTable>

        </div>

    </div>

</asp:Content>