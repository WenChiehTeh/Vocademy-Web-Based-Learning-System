<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Sidebar.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Layout.Sidebar" %>

<aside 
    id="sidebar"
    class="
           flex flex-col justify-between
           w-64 h-screen
           fixed top-0 left-0 z-50
           bg-[var(--bg)] text-[var(--text)]
           box-shadow
           transform -translate-x-full md:translate-x-0
           transition-transform duration-300
    "
>
    <div class="p-3">
        <div 
            class="
                flex items-center justify-between
                px-3 py-2
                box-shadow bg-[var(--bg-light)]
                rounded-[var(--square)]">
            <div class="flex items-center gap-3">
                <div class="w-8 h-8 bg-indigo-500 rounded-md flex items-center justify-center">
                    <span class="text-white text-sm font-bold">A</span>
                </div>
                <div>
                    <p class="text-3xl text-[var(--primary)] font-bold tracking-tight">Vocademy</p>
                </div>
            </div>
        </div>
    </div>

    <div class="flex-1 px-3 space-y-4 overflow-y-auto">
        <!-- ADD LINKS HERE GANG -->
        <div class="space-y-1">
            <div>
                <a href='<%= ResolveUrl("~/Pages/Home/Admin.aspx") %>'
                   class="
                        flex items-center gap-3
                        p-1
                        text-[var(--text)]
                        font-semibold
                        rounded-[var(--square)]
                        transition

                        <%= Request.Path.Contains("Home/Admin")
                        ? "bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                    <span class="flex items-center justify-center w-4 h-4">
                        <i data-lucide="chart-column" class="w-4 h-4"></i>
                    </span>
                    <span>
                        Dashboard
                    </span>
                </a>

                <button
                    type="button"
                    onclick="toggleMenu('usersMenu', 'usersChevron')"
                    class="
                        w-full
                        flex items-center justify-between
                        p-1
                        hover:bg-[var(--bg-light)]
                        text-[var(--text)]
                        font-semibold
                        rounded-[var(--square)]
                        transition
                    "
                >
                    <div class="flex items-center gap-3">
                        <span class="flex items-center justify-center w-4 h-4">
                            <i data-lucide="users" class="w-4 h-4"></i>
                        </span>
                        <span>
                            Accounts
                        </span>
                    </div>

                    <i id="usersChevron" data-lucide="chevron-down" class="w-4 h-4 transition-transform duration-200"></i>
                </button>

                <div
                    id="usersMenu"
                    class="
                        hidden
                        ml-2 mt-1 pl-4
                        border-l border-[var(--border-muted)]
                        space-y-1
                    "
                >
                    <a
                        href='<%= ResolveUrl("~/Pages/Users/ViewAll.aspx") %>'
                        class="
                            block
                            p-1 pl-2
                            text-sm
                            font-semibold
                            rounded-[var(--square)]
                            transition

                            <%= Request.Path.Contains("User")
                            ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                            : "hover:bg-[var(--bg-light)]" %>
                        "
                    >
                        Users
                    </a>

                    <a
                        href='<%= ResolveUrl("~/Pages/Educators/ViewAll.aspx") %>'
                        class="
                            block
                            p-1 pl-2
                            text-sm
                            font-semibold
                            rounded-[var(--square)]
                            transition

                            <%= Request.Path.Contains("Educators")
                            ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                            : "hover:bg-[var(--bg-light)]" %>
                        "
                    >
                        Educators
                    </a>

                    <a
                        href='<%= ResolveUrl("~/Pages/Admins/ViewAll.aspx") %>'
                        class="
                            block
                            p-1 pl-2
                            text-sm
                            hover:bg-[var(--bg-light)]
                            font-semibold
                            rounded-[var(--square)]
                            transition

                            <%= Request.Path.Contains("Admins")
                            ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                            : "hover:bg-[var(--bg)]" %>
                        "
                    >
                        Admins
                    </a>
                </div>
            </div>

            <div>
                <button
                    type="button"
                    onclick="toggleMenu('quizzesMenu', 'quizzesChevron')"
                    class="
                        w-full
                        flex items-center justify-between
                        p-1
                        hover:bg-[var(--bg-light)]
                        text-[var(--text)]
                        font-semibold
                        rounded-[var(--square)]
                        transition
                    "
                >
                    <div class="flex items-center gap-3">
                        <span class="flex items-center justify-center w-4 h-4">
                            <i data-lucide="clipboard-list" class="w-4 h-4"></i>
                        </span>
                        <span>
                            Quizzes
                        </span>
                    </div>

                    <i id="quizzesChevron" data-lucide="chevron-down" class="w-4 h-4 transition-transform duration-200"></i>
                </button>

                <div
                    id="quizzesMenu"
                    class="
                        hidden
                        ml-2 mt-1 pl-4
                        border-l border-[var(--border-muted)]
                        space-y-1
                    "
                >
                    <a
                        href='<%= ResolveUrl("~/Pages/ManageQuizzes/Pending.aspx") %>'
                        class="
                            block
                            p-1 pl-2
                            text-sm
                            font-semibold
                            rounded-[var(--square)]
                            transition

                            <%= Request.Path.Contains("Pending")
                            ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                            : "hover:bg-[var(--bg-light)]" %>
                        "
                    >
                        Pending Approval
                    </a>

                    <a
                        href='<%= ResolveUrl("~/Pages/ManageQuizzes/Approved.aspx") %>'
                        class="
                            block
                            p-1 pl-2
                            text-sm
                            hover:bg-[var(--bg-light)]
                            font-semibold
                            rounded-[var(--square)]
                            transition

                            <%= Request.Path.Contains("Approved")
                            ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                            : "hover:bg-[var(--bg)]" %>
                        "
                    >
                        Approved
                    </a>

                    <a
                        href='<%= ResolveUrl("~/Pages/ManageQuizzes/Rejected.aspx") %>'
                        class="
                            block
                            p-1 pl-2
                            text-sm
                            hover:bg-[var(--bg-light)]
                            font-semibold
                            rounded-[var(--square)]
                            transition

                            <%= Request.Path.Contains("Rejected")
                            ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                            : "hover:bg-[var(--bg)]" %>
                        "
                    >
                        Rejected
                    </a>
                </div>
            </div>

            <div>
                <button
                    type="button"
                    onclick="toggleMenu('lessonsMenu', 'lessonsChevron')"
                    class="
                        w-full
                        flex items-center justify-between
                        p-1
                        hover:bg-[var(--bg-light)]
                        text-[var(--text)]
                        font-semibold
                        rounded-[var(--square)]
                        transition
                    "
                >
                    <div class="flex items-center gap-3">
                        <span class="flex items-center justify-center w-4 h-4">
                            <i data-lucide="clipboard-list" class="w-4 h-4"></i>
                        </span>
                        <span>
                            Lessons
                        </span>
                    </div>

                    <i id="lessonsChevron" data-lucide="chevron-down" class="w-4 h-4 transition-transform duration-200"></i>
                </button>

                <div
                    id="lessonsMenu"
                    class="
                        hidden
                        ml-2 mt-1 pl-4
                        border-l border-[var(--border-muted)]
                        space-y-1
                    "
                >
                    <a
                        href='<%= ResolveUrl("~/Pages/ManageLessons/Pending.aspx") %>'
                        class="
                            block
                            p-1 pl-2
                            text-sm
                            font-semibold
                            rounded-[var(--square)]
                            transition

                            <%= Request.Path.Contains("Pending")
                            ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                            : "hover:bg-[var(--bg-light)]" %>
                        "
                    >
                        Pending Approval
                    </a>

                    <a
                        href='<%= ResolveUrl("~/Pages/ManageLessons/Approved.aspx") %>'
                        class="
                            block
                            p-1 pl-2
                            text-sm
                            hover:bg-[var(--bg-light)]
                            font-semibold
                            rounded-[var(--square)]
                            transition

                            <%= Request.Path.Contains("Approved")
                            ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                            : "hover:bg-[var(--bg)]" %>
                        "
                    >
                        Approved
                    </a>

                    <a
                        href='<%= ResolveUrl("~/Pages/ManageLessons/Rejected.aspx") %>'
                        class="
                            block
                            p-1 pl-2
                            text-sm
                            hover:bg-[var(--bg-light)]
                            font-semibold
                            rounded-[var(--square)]
                            transition

                            <%= Request.Path.Contains("Rejected")
                            ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                            : "hover:bg-[var(--bg)]" %>
                        "
                    >
                        Rejected
                    </a>
                </div>
            </div>

            <a href='<%= ResolveUrl("~/Pages/Languages/ViewAll.aspx") %>'
               class="
                    flex items-center gap-3
                    p-1
                    text-[var(--text)]
                    font-semibold
                    rounded-[var(--square)]
                    transition

                    <%= Request.Path.Contains("Languages")
                    ? "bg-[var(--primary)] text-[var(--bg)]"
                    : "hover:bg-[var(--bg-light)]" %>
                "
            >
                <span class="flex items-center justify-center w-4 h-4">
                    <i data-lucide="languages" class="w-4 h-4"></i>
                </span>
                <span>
                    Languages
                </span>
            </a>
        </div>
    </div>

    <div 
        class="
            mx-4 mb-4 p-1
            bg-[var(--bg-light)]
            rounded-[var(--square)] depth-shadow
        "
    >
        <div class="flex items-center justify-between px-3 py-2">
            <div class="min-w-0">
                <p class="text-lg text-[var(--text-muted)] font-semibold tracking-light truncate">
                    <%= Username %>
                </p>

                <p class="text-xs text-[var(--text-muted)]">
                    <%= Role %>
                </p>
            </div>
            <div class="p-1 hover:bg-[var(--bg-light)] rounded-[var(--square)] transition">
                <a 
                    href='<%= ResolveUrl("~/Pages/Auth/Login.aspx") %>'
                >
                    <i data-lucide="log-out" class="w-6 h-6"></i>
                </a>
            </div>
        </div>
    </div>

</aside>

<script>
    function toggleMenu(menuId, chevronId) {
        const menu = document.getElementById(menuId);
        const chevron = document.getElementById(chevronId);

        menu.classList.toggle("hidden");
        chevron.classList.toggle("rotate-180");
    }
</script>