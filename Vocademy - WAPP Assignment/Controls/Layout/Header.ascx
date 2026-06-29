<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Header.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Layout.Header" %>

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
            href="/Pages/Home/User.aspx" 
            class="
                px-2
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)] transition

                <%= Request.Path.Contains("User")
                ? "bg-[var(--bg-dark)] hover:bg-[var(--bg-dark)] text-[var(--text)]"
                : "hover:bg-[var(--bg)]" %>
            "
        >
            Home
        </a>
        <a
            href="<%= ResolveUrl("/Pages/LiveQuiz/Join.aspx") %>" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)] transition

                <%= Request.Path.Contains("Join")
                    ? "bg-[var(--bg-dark)] hover:bg-[var(--bg-dark)] text-[var(--text)]"
                    : "hover:bg-[var(--bg)]" %>
            "
        >
            Join Room
        </a>
        <a
            href="<%= ResolveUrl("/Pages/LiveQuiz/Browse.aspx") %>" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition

                <%= Request.Path.Contains("Room")
                    ? "bg-[var(--bg-dark)] hover:bg-[var(--bg-dark)] text-[var(--text)]"
                    : "hover:bg-[var(--bg)]" %>
            "
        >
            Create Room
        </a>
        <a
            href="<%= ResolveUrl("~/Pages/Quizzes/Browse.aspx") %>" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition

                <%= Request.Path.Contains("Quizzes/Browse")
                    ? "bg-[var(--bg-dark)] hover:bg-[var(--bg-dark)] text-[var(--text)]"
                    : "hover:bg-[var(--bg)]" %>
            "
        >
            Browse Quizzes
        </a>
        <a
            href="<%= ResolveUrl("~/Pages/Lessons/Browse.aspx") %>" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition

                <%= Request.Path.Contains("Lessons/Browse")
                    ? "bg-[var(--bg-dark)] hover:bg-[var(--bg-dark)] text-[var(--text)]"
                    : "hover:bg-[var(--bg)]" %>
            "
        >
            Browse Lessons
        </a>
    </nav>

    <div class="flex justify-between gap-5">
        <a
            href='<%= ResolveUrl("~/Pages/Profile/User.aspx?id=" + Session["UserId"]) %>'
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
        <% if (Session["UserId"] != null)
            { %>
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
        <% } %>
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
            href='<%= ResolveUrl("~/Pages/Profile/User.aspx?id=" + Session["UserId"]) %>'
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
                    href="<%= ResolveUrl("/Pages/Home/User.aspx") %>"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition
                        hover:bg-[var(--bg-light)]

                        <%= Request.Path.Contains("User")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                <i data-lucide="house" class="w-4 h-4"></i>
                    Home
                </a>

                <a
                    href="<%= ResolveUrl("#") %>"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition

                        <%= Request.Path.Contains("Join")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                    <i data-lucide="users" class="w-4 h-4"></i>
                    Join Room
                </a>

                <a
                    href="<%= ResolveUrl("#") %>"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition

                        <%= Request.Path.Contains("Create")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                    <i data-lucide="plus-circle" class="w-4 h-4"></i>
                    Create Room
                </a>

                <a
                    href="<%= ResolveUrl("~/Pages/Quizzes/Browse.aspx") %>"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition

                        <%= Request.Path.Contains("Quizzes/Browse")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                    <i data-lucide="clipboard-check" class="w-4 h-4"></i>
                    Browse Quizzes
                </a>

                <a
                    href="<%= ResolveUrl("~/Pages/Lessons/Browse.aspx") %>"
                    class="
                        flex items-center gap-3
                        p-1 pl-2
                        text-sm
                        font-semibold
                        rounded-[var(--square)]
                        transition

                        <%= Request.Path.Contains("Lessons/Browse")
                        ? "bg-[var(--primary)] hover:bg-[var(--primary)] text-[var(--bg)]"
                        : "hover:bg-[var(--bg-light)]" %>
                    "
                >
                    <i data-lucide="book-open" class="w-4 h-4"></i>
                    Browse Lessons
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
                        user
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