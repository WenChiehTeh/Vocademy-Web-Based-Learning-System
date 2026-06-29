<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Master/Site-Admin.Master" AutoEventWireup="true" CodeBehind="Admin.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Home.Admin" %>

<asp:Content ID="Breadcrumbs" ContentPlaceHolderID="Breadcrumbs" runat="server">

    <a href="#" class="text-[var(--text)] text-sm font-medium">
        Dashboard
    </a>

   <span class="text-[var(--text)] font-medium">/</span>

</asp:Content>

<asp:Content
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>

    <asp:HiddenField ID="hfRegistrationDates" runat="server" />
    <asp:HiddenField ID="hfRegistrationCounts" runat="server" />

    <asp:HiddenField ID="hfRoleLabels" runat="server" />
    <asp:HiddenField ID="hfRoleCounts" runat="server" />

    <div class="mt-4 flex flex-col gap-4">

        <div
            class="
                p-6 space-y-1
                bg-gradient
                border-[var(--border-card)]
                border-t border-t-[var(--highlight)]
                rounded-[var(--radius)]
                box-shadow
            "
        >
            <h1 class="text-3xl font-bold text-[var(--text)]">
                Welcome Back, <%= Username %>
            </h1>

            <p class="text-[var(--text-muted)]">
                Manage users, languages, quizzes and lessons.
            </p>
        </div>

        <div class="grid grid-cols-2 lg:grid-cols-4 gap-4">

            <div class="card p-4 rounded-[var(--radius)]">
                <div class="flex items-center gap-2 mb-2">
                    <i data-lucide="users" class="w-5 h-5 text-[var(--text-muted)]"></i>
                    <p class="text-sm text-[var(--text-muted)]">Users</p>
                </div>

                <p class="text-3xl font-bold text-[var(--text)]">
                    <asp:Literal ID="totalUsers" runat="server" />
                </p>
            </div>

            <div class="card p-4 rounded-[var(--radius)]">
                <div class="flex items-center gap-2 mb-2">
                    <i data-lucide="languages" class="w-5 h-5 text-[var(--text-muted)]"></i>
                    <p class="text-sm text-[var(--text-muted)]">Languages</p>
                </div>

                <p class="text-3xl font-bold text-[var(--text)]">
                    <asp:Literal ID="totalLanguages" runat="server" />
                </p>
            </div>

            <div class="card box-shadow p-4 rounded-[var(--radius)]">
                <div class="flex items-center gap-2 mb-2">
                    <i data-lucide="clipboard-check" class="w-5 h-5 text-[var(--text-muted)]"></i>
                    <p class="text-sm text-[var(--text-muted)]">Pending Quizzes</p>
                </div>

                <p class="text-3xl font-bold text-[var(--text)]">
                    <asp:Literal ID="pendingQuizzes" runat="server" />
                </p>
            </div>

            <div class="card p-4 rounded-[var(--radius)]">
                <div class="flex items-center gap-2 mb-2">
                    <i data-lucide="book-check" class="w-5 h-5 text-[var(--text-muted)]"></i>
                    <p class="text-sm text-[var(--text-muted)]">Pending Lessons</p>
                </div>

                <p class="text-3xl font-bold text-[var(--text)]">
                    <asp:Literal ID="pendingLessons" runat="server" />
                </p>
            </div>

        </div>

        <div class="grid grid-cols-1 lg:grid-cols-2 gap-4">

            <div class="card p-4 rounded-[var(--radius)] overflow-hidden">

                <div
                    class="
                        flex items-center gap-2
                        -mt-4 -mx-4 px-4 py-3 mb-4
                        bg-[var(--primary)] box-shadow
                    "
                >
                    <i data-lucide="users" class="w-4 h-4 text-[var(--bg-light)]"></i>
                    <h2 class="text-[var(--bg-light)] font-semibold">
                        User Registrations
                    </h2>
                </div>

                <div class="h-72">
                    <canvas id="registrationChart"></canvas>
                </div>

            </div>

            <div class="card p-4 rounded-[var(--radius)] overflow-hidden">

                <div
                    class="
                        flex items-center gap-2
                        -mt-4 -mx-4 px-4 py-3 mb-4
                        bg-[var(--primary)] box-shadow
                    "
                >
                    <i data-lucide="pie-chart" class="w-4 h-4 text-[var(--bg-light)]"></i>
                    <h2 class="text-[var(--bg-light)] font-semibold">
                        Role Distribution
                    </h2>
                </div>

                <div class="h-72">
                    <canvas id="roleChart"></canvas>
                </div>

            </div>

        </div>

        <div class="grid grid-cols-1 lg:grid-cols-2 gap-4">

            <div class="card rounded-[var(--radius)] overflow-hidden">

                <div class="px-4 py-3 bg-[var(--primary)] box-shadow">
                    <h2 class="flex items-center gap-2 text-[var(--bg-light)] font-semibold">
                        <i data-lucide="clipboard-check" class="w-5 h-5"></i>
                        Pending Quizzes
                    </h2>
                </div>

                <div class="p-2 overflow-hidden">

                    <table class="w-full depth-shadow rounded-[var(--radius)]">

                        <thead>
                            <tr>
                                <th>Title</th>
                                <th>Author</th>
                                <th>Language</th>
                            </tr>
                        </thead>

                        <tbody>
                            <asp:Repeater ID="rptPendingQuizzes" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td><%# Eval("Title") %></td>
                                        <td><%# Eval("Username") %></td>
                                        <td><%# Eval("Language") %></td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>

                    </table>

                </div>

            </div>

            <div class="card rounded-[var(--radius)] overflow-hidden">

                <div class="px-4 py-3 bg-[var(--primary)] box-shadow">
                    <h2 class="flex items-center gap-2 text-[var(--bg-light)] font-semibold">
                        <i data-lucide="book-check" class="w-5 h-5"></i>
                        Pending Lessons
                    </h2>
                </div>

                <div class="p-2 overflow-hidden">

                    <table class="w-full depth-shadow rounded-[var(--radius)]">

                        <thead>
                            <tr>
                                <th>Title</th>
                                <th>Author</th>
                                <th>Language</th>
                            </tr>
                        </thead>

                        <tbody>
                            <asp:Repeater ID="rptPendingLessons" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td><%# Eval("Title") %></td>
                                        <td><%# Eval("Username") %></td>
                                        <td><%# Eval("Language") %></td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>

                    </table>

                </div>

            </div>

        </div>

    </div>

    <style>
        table {
            width: 100%;
            border: var(--border-card);
        }

        th,
        td {
            padding: 12px;
            text-align: left;
            color: var(--text);
        }

        th {
            color: var(--text-muted);
            font-weight: 600;
            border-bottom: 1px solid var(--border-muted);
        }

        tr:not(:last-child) {
            border-bottom: 1px solid var(--border-muted);
        }
    </style>

    <script>

        const registrationDates =
            document.getElementById('<%= hfRegistrationDates.ClientID %>')
                .value
                .split(',');

        const registrationCounts =
            document.getElementById('<%= hfRegistrationCounts.ClientID %>')
                .value
                .split(',')
                .map(Number);

        new Chart(
            document.getElementById('registrationChart'),
            {
                type: 'line',
                data: {
                    labels: registrationDates,
                    datasets: [{
                        label: 'Registrations',
                        data: registrationCounts,
                        tension: 0.4
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false
                }
            }
        );

    </script>

    <script>

        const roleLabels =
            document.getElementById('<%= hfRoleLabels.ClientID %>')
                .value
                .split(',');

        const roleCounts =
            document.getElementById('<%= hfRoleCounts.ClientID %>')
                .value
                .split(',')
                .map(Number);

        new Chart(
            document.getElementById('roleChart'),
            {
                type: 'pie',
                data: {
                    labels: roleLabels,
                    datasets: [{
                        data: roleCounts
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: {
                            position: 'bottom'
                        }
                    }
                }
            }
        );

    </script>

</asp:Content>