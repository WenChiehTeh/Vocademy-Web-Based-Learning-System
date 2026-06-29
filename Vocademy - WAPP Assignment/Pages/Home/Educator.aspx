<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Master/Site-Educator.Master" AutoEventWireup="true" CodeBehind="Educator.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Home.Educator" %>

<asp:Content 
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>
   <asp:HiddenField ID="hfAttemptDates" runat="server" />
    <asp:HiddenField ID="hfAttemptCounts" runat="server" />

    <asp:HiddenField ID="hfQuizCount" runat="server" />
    <asp:HiddenField ID="hfLessonCount" runat="server" />

    <div class="flex flex-col gap-4">
            <div class="
                p-6 space-y-1
                bg-gradient
                border-[var(--border-card)] border-t border-t-[var(--highlight)]
                rounded-[var(--radius)] box-shadow
            ">
            <h1 class="text-3xl font-bold text-[var(--text)]">Welcome Back, <%# username %></h1>
            <p class="text-[var(--text-muted)]">Viewing dashboard.</p>
        </div>

        <div class="grid grid-cols-2 lg:grid-cols-4 gap-4">

            <div class="card p-4 rounded-[var(--radius)] overflow-hidden">
                <div class="flex items-center gap-2 mb-2">
                    <i data-lucide="clipboard-list" class="w-5 h-5 text-[var(--text-muted)]"></i>
                    <p class="text-sm text-[var(--text-muted)]">Quizzes</p>
                </div>
                <p class="text-3xl font-bold">
                    <asp:Literal ID="totalQuizzes" runat="server" />
                </p>
            </div>

            <div class="card p-4 rounded-[var(--radius)] overflow-hidden">
                <div class="flex items-center gap-2 mb-2">
                    <i data-lucide="book-open" class="w-5 h-5 text-[var(--text-muted)]"></i>
                    <p class="text-sm text-[var(--text-muted)]">Lessons</p>
                </div>
                <p class="text-3xl font-bold">
                    <asp:Literal ID="totalLessons" runat="server" />
                </p>
            </div>

            <div class="card p-4 rounded-[var(--radius)] overflow-hidden">
                <div class="flex items-center gap-2 mb-2">
                    <i data-lucide="chart-line" class="w-5 h-5 text-[var(--text-muted)]"></i>
                    <p class="text-sm text-[var(--text-muted)]">Attempts</p>
                </div>
                <p class="text-3xl font-bold">
                    <asp:Literal ID="totalAttempts" runat="server" />
                </p>
            </div>

            <div class="card p-4 rounded-[var(--radius)] overflow-hidden">
                <div class="flex items-center gap-2 mb-2">
                    <i data-lucide="star" class="w-5 h-5 text-[var(--text-muted)]"></i>
                    <p class="text-sm text-[var(--text-muted)]">Average Rating</p>
                </div>
                <p class="text-3xl font-bold">
                    <asp:Literal ID="averageRating" runat="server" />
                </p>
            </div>

        </div>

        <div class="grid grid-cols-1 lg:grid-cols-2 gap-4">
            <div class="card p-4 rounded-[var(--radius)] overflow-hidden">
                <div
                    class="
                        flex flex-row gap-2 items-center
                        -mt-4 -mx-4 px-4 py-3 mb-4
                        bg-[var(--primary)]
                        box-shadow
                    "
                >
                    <i data-lucide="chart-line" class="w-4 h-4 text-[var(--bg-light)]"></i>
                    <h2 class="text-[var(--bg-light)] font-semibold">Quiz Attempts</h2>
                </div>

                <div class="h-72">
                    <canvas id="attemptChart"></canvas>
                </div>
            </div>
            <div class="card p-4 rounded-[var(--radius)] overflow-hidden">
                <div
                    class="
                        flex flex-row gap-2 items-center
                        -mt-4 -mx-4 px-4 py-3 mb-4
                        bg-[var(--primary)]
                        box-shadow
                    "
                >
                    <i data-lucide="chart-pie" class="w-4 h-4 text-[var(--bg-light)]"></i>
                    <h2 class="text-[var(--bg-light)] font-semibold">Content Distribution</h2>
                </div>

                <div class="h-72">
                    <canvas id="contentChart"></canvas>
                </div>
            </div>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-2 gap-4">

            <div class="card rounded-[var(--radius)] overflow-hidden">

                <div
                    class="
                        px-4 py-3
                        bg-[var(--primary)]
                        box-shadow
                    "
                >
                    <h2 class="flex items-center gap-2 text-[var(--bg-light)] font-semibold">
                        <i data-lucide="trophy" class="w-5 h-5"></i>
                        Top Quizzes
                    </h2>
                </div>

                <div class="p-2 overflow-hidden">
                    <table class="w-full depth-shadow rounded-[var(--radius)]">

                        <thead class="rounded-[var(--radius)]">
                            <tr>
                                <th>Quiz</th>
                                <th>Attempts</th>
                                <th>Avg Score</th>
                                <th>Rating</th>
                            </tr>
                        </thead>

                        <tbody>
                            <asp:Repeater ID="rptTopQuizzes" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td><%# Eval("Title") %></td>
                                        <td><%# Eval("Attempts") %></td>
                                        <td><%# Eval("AverageScore") %>%</td>
                                        <td>
                                            <div class="flex items-center gap-1">
                                                <i data-lucide="star"
                                                    class="w-4 h-4 text-yellow-400 fill-yellow-400">
                                                </i>

                                                <span>
                                                    <%# Convert.ToDecimal(Eval("AverageRating")).ToString("0.0") %>
                                                </span>
                                            </div>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>

                    </table>
                </div>

            </div>

            <div class="card rounded-[var(--radius)] overflow-hidden">

                <div
                    class="
                        px-4 py-3
                        bg-[var(--primary)]
                        box-shadow
                    "
                >
                    <h2 class="flex items-center gap-2 text-[var(--bg-light)] font-semibold">
                        <i data-lucide="book-open" class="w-5 h-5"></i>
                        Top Lessons
                    </h2>
                </div>

                <div class="p-2 overflow-hidden">
                    <table class="w-full depth-shadow rounded-[var(--radius)]">

                        <thead class="rounded-[var(--radius)]">
                            <tr>
                                <th>Lesson</th>
                                <th>Rating</th>
                            </tr>
                        </thead>

                        <tbody>
                            <asp:Repeater ID="rptTopLessons" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td><%# Eval("Title") %></td>
                                        <td>
                                            <div class="flex items-center gap-1">
                                                <i data-lucide="star"
                                                   class="w-4 h-4 text-yellow-400 fill-yellow-400">
                                                </i>

                                                <span>
                                                    <%# Convert.ToDecimal(Eval("AverageRating")).ToString("0.0") %>
                                                </span>
                                            </div>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>

                    </table>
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
            color: var(--text)
        }

        th {
            color: var(--text);
            font-weight: 600;
            border-bottom: 1px solid var(--border-muted);
            color: var(--text-muted)
        }

        tr:not(:last-child) {
            border-bottom: 1px solid var(--border-muted);
        }
    </style>

    <script>
        const datesRaw = document.getElementById('<%= hfAttemptDates.ClientID %>').value;
        const countsRaw = document.getElementById('<%= hfAttemptCounts.ClientID %>').value;
        const dates = datesRaw ? datesRaw.split(',') : [];
        const counts = countsRaw ? countsRaw.split(',').map(Number) : [];

        new Chart(
            document.getElementById('attemptChart'),
            {
                type: 'line',
                data: {
                    labels: dates,
                    datasets: [{
                        label: 'Attempts',
                        data: counts,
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
        const quizCount =
            Number(document.getElementById('<%= hfQuizCount.ClientID %>').value);

        const lessonCount =
            Number(document.getElementById('<%= hfLessonCount.ClientID %>').value);

        new Chart(
            document.getElementById('contentChart'),
            {
                type: 'pie',
                data: {
                    labels: ['Quizzes', 'Lessons'],
                    datasets: [{
                        data: [quizCount, lessonCount]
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