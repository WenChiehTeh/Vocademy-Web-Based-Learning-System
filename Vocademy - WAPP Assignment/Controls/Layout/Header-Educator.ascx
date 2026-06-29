<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Header-Educator.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Layout.Header_Educator" %>

<header class="hidden lg:flex bg-[var(--bg)] box-shadow px-6 py-4 justify-between items-center">

    <span class="text-2xl font-bold tracking-tight text-[var(--primary)]">
        Vocademy
    </span>

    <nav
        class="
            flex gap-4 justify-around
            px-4 py-1
            bg-[var(--bg-light)]
            border-[var(--border-card)] border-t border-t-[var(--highlight)]
            rounded-[var(--radius)] box-shadow
        "
    >
        <a
            href="~/Pages/Home/Educator.aspx" 
            class="
                px-2
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition
            "
        >
            Dashboard
        </a>
        <a
            href="<%= ResolveUrl("~/Pages/Quizzes/Create.aspx") %>" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition

                <%= Request.Path.Contains("Quizzes/Create")
                    ? "bg-[var(--bg-dark)] hover:bg-[var(--bg-dark)] text-[var(--text)]"
                    : "hover:bg-[var(--bg)]" %>
            "
        >
            Create Quiz
        </a>
        <a
            href="<%= ResolveUrl("~/Pages/Lessons/Create.aspx") %>" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition

                <%= Request.Path.Contains("Lessons/Create")
                    ? "bg-[var(--bg-dark)] hover:bg-[var(--bg-dark)] text-[var(--text)]"
                    : "hover:bg-[var(--bg)]" %>
            "
        >
            Create Lesson
        </a>
        <a
            href="<%= ResolveUrl("~/Pages/Quizzes/ViewAll.aspx") %>" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition

                <%= Request.Path.Contains("Quizzes/ViewAll")
                    ? "bg-[var(--bg-dark)] hover:bg-[var(--bg-dark)] text-[var(--text)]"
                    : "hover:bg-[var(--bg)]" %>
            "
        >
            My Quizzes
        </a>
        <a
            href="<%= ResolveUrl("~/Pages/Lessons/ViewAll.aspx") %>" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition

                <%= Request.Path.Contains("Lessons/ViewAll")
                    ? "bg-[var(--bg-dark)] hover:bg-[var(--bg-dark)] text-[var(--text)]"
                    : "hover:bg-[var(--bg)]" %>
            "
        >
            My Lessons
        </a>
    </nav>

    <div class="flex justify-between gap-5">
        <a
            href='<%= ResolveUrl("~/Pages/Profile/Educator.aspx?id=" + Session["UserId"]) %>'
            class="
                p-1
                rounded-[var(--square)]
                hover:bg-[var(--bg-light)]
                transition
            "
        >
            <i data-lucide="user" class="w-5 h-5"></i>
        </a>

        <button 
            type="button"
            onclick="toggleTheme()"
            class="p-1 rounded-[var(--square)] hover:bg-[var(--bg-light)] transition"
        >
            <i data-lucide="moon" class="w-5 h-5"></i>
        </button>
        
        <a
            href='<%= ResolveUrl("~/Pages/Auth/Login.aspx") %>'
            class="
                p-1
                rounded-[var(--square)]
                hover:bg-[var(--bg-light)]
                transition
            "
        >
            <i data-lucide="log-out" class="w-5 h-5"></i>
        </a>
    </div>
</header>

<header class="lg:hidden flex bg-[var(--bg)] box-shadow px-6 py-4 justify-between items-center">
    <button
        type="button"
        onclick="toggleSidebar()"
        class="rounded-[var(--square)] hover:bg-[var(--bg)] transition"
    >
        <i data-lucide="menu" class="w-5 h-5"></i>
    </button>

    <div class="flex justify-between gap-5">
        <a
            href='<%= ResolveUrl("~/Pages/Profile/Educator.aspx?id=" + Session["UserId"]) %>'
            class="
                p-1
                rounded-[var(--square)]
                hover:bg-[var(--bg-light)]
                transition
            "
        >
            <i data-lucide="user" class="w-5 h-5"></i>
        </a>

        <button 
            type="button"
            onclick="toggleTheme()"
            class="p-1 rounded-[var(--square)] hover:bg-[var(--bg-light)] transition"
        >
            <i data-lucide="moon" class="w-5 h-5"></i>
        </button>
        
        <a
            href='<%= ResolveUrl("~/Pages/Auth/Login.aspx") %>'
            class="
                p-1
                rounded-[var(--square)]
                hover:bg-[var(--bg-light)]
                transition
            "
        >
            <i data-lucide="log-out" class="w-5 h-5"></i>
        </a>
    </div>


    <aside 
        id="sidebar"
        class="
            lg:hidden
            flex flex-col justify-between
            w-64 h-screen
            fixed top-0 left-0 z-50
            bg-[var(--bg)] text-[var(--text)]
            box-shadow
            transform -translate-x-full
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
                <a
                    href="~/Pages/Home/Educator.aspx"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition
                        hover:bg-[var(--bg-light)]

                        <%= Request.Path.Contains("Educator")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                <i data-lucide="chart-column" class="w-4 h-4"></i>
                    Dashboard
                </a>

                <a
                    href="<%= ResolveUrl("~/Pages/Quizzes/Create.aspx") %>"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition

                        <%= Request.Path.Contains("Quizzes/Create")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                    <i data-lucide="clipboard-plus" class="w-4 h-4"></i>
                    Create Quiz
                </a>

                <a
                    href="<%= ResolveUrl("~/Pages/Lessons/Create.aspx") %>"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition

                        <%= Request.Path.Contains("Lessons/Create")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                    <i data-lucide="book-plus" class="w-4 h-4"></i>
                    Create Lesson
                </a>

                <a
                    href="<%= ResolveUrl("~/Pages/Quizzes/ViewAll.aspx") %>"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition

                        <%= Request.Path.Contains("Quizzes/ViewAll")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                    <i data-lucide="clipboard-list" class="w-4 h-4"></i>
                    My Quizzes
                </a>

                <a
                    href="<%= ResolveUrl("~/Pages/Lessons/ViewAll.aspx") %>"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition

                        <%= Request.Path.Contains("Lessons/ViewAll")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                    <i data-lucide="book-open" class="w-4 h-4"></i>
                    My Lessons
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
            <div class="flex items-center justify-start px-3 py-2">
                <div class="min-w-0">
                    <p class="text-lg text-[var(--text-muted)] font-semibold tracking-light truncate">
                        <%= Username %>
                    </p>

                    <p class="text-xs text-[var(--text-muted)]">
                        educator
                    </p>
                </div>
            </div>
        </div>

    </aside>
    <div
        id="sidebarBackdrop"
        onclick="toggleSidebar()"
        class="
            hidden
            fixed inset-0
            bg-black/50
            z-40
            lg:hidden
        "
    ></div>
</header>

<script>
    function toggleSidebar() {
        const sidebar = document.getElementById("sidebar");
        const backdrop = document.getElementById("sidebarBackdrop");

        sidebar.classList.toggle("-translate-x-full");
        backdrop.classList.toggle("hidden");
    }
</script>