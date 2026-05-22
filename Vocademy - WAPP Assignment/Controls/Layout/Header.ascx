<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Header.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Layout.Header" %>

<header class="bg-[var(--bg)] box-shadow px-6 py-4 flex justify-between items-center">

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
            href="#" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition
            "
        >
            Home
        </a>
        <a
            href="#" 
            class="
                px-2 
                text-[var(--text)] font-semibold hover:bg-[var(--bg-dark)]
                rounded-[var(--radius)]  transition
            "
        >
            Components
        </a>
    </nav>
    <button 
        type="button"
        onclick="toggleTheme()"
        class="p-2 rounded-[var(--square)] hover:bg-[var(--bg)] transition"
    >
        <i data-lucide="moon" class="w-5 h-5"></i>
    </button>
</header>
