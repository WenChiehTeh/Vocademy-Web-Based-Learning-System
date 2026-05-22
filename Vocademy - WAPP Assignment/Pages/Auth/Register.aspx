<%@ Page Title="Register" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Auth.Register" %>

<asp:Content 
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>
    <div class="
            min-h-[calc(100vh-33px-24px-24px)]
            flex justify-center items-center
            px-6 py-10 pt-0
            bg-[var(--bg-dark)]
        "
    >
        <div class="
                flex
                w-full max-w-6xl
                overflow-hidden
                rounded-[var(--radius)]
                border-card
                box-shadow
            "
        >

            <%-- Section: Left Panel--%>
            <div class="
                hidden md:flex flex-col justify-between
                w-1/2 relative
                p-12 
                bg-[var(--primary)]
                overflow-hidden
            ">

                <%-- Logo --%>
                <div class="relative flex items-center gap-2 z-10">
                    <span class="w-2.5 h-2.5 rounded-full shrink-0 bg-[var(--secondary)]"></span>
                    <span class="text-3xl font-bold tracking-tight text-[var(--bg-light)]">
                        Vocademy
                    </span>
                </div>

                <div class="flex-1 flex items-center">
                    <div class="relative z-10 space-y-4">
                        <h2 class="leading-tight font-bold tracking-[-0.02em] text-[var(--bg-light)] text-[clamp(1.8rem,3vw,2.6rem)] text-3xl">
                            Teach words.<br />
                            <em class="font-normal text-[var(--bg)] text-xl">Build fluency.</em>
                        </h2>
                        <p class="text-sm leading-relaxed max-w-xs text-[var(--bg-dark)]">
                            The quiz management platform for language educators. Create, assign and track vocabulary quizzes in minutes.
                        </p>
                    </div>
                </div>

                <div class="absolute -bottom-20 -left-20 w-72 h-72 rounded-full bg-white/10 blur-3xl"></div>
                <div class="absolute bottom-0 right-0 w-60 h-60 rounded-full bg-white/5 blur-2xl"></div>
            </div>

            <%-- Section: Right Panel--%>
            <div class="
                    flex flex-col items-center justify-center 
                    w-full md:w-1/2 
                    px-6 py-16 md:px-16
                    bg-gradient
                "
            >
                <div class="
                        w-full max-w-sm
                        p-6 mx-auto
                        flex flex-col gap-6
                    "
                >
                    
                    <%-- Mobile logo --%>
                    <div class="flex md:hidden items-center gap-2">
                        <span class="w-2 h-2 rounded-full shrink-0 bg-[var(--secondary)]"></span>
                        <span class="text-xl font-bold tracking-tight text-[var(--primary)]">Vocademy</span>
                    </div>

                    <%-- Heading --%>
                    <div class="space-y-1">
                        <h1 class="text-3xl font-bold tracking-tight text-[var(--text)]">Create Account</h1>
                        <p class="text-sm text-[var(--text-muted)]">Join Vocademy now.</p>
                    </div>

                    <%-- Error banner --%>
                    <asp:Label
                        runat="server"
                        ID="ErrorBanner"
                        Visible="false"
                        CssClass="flex items-center gap-2 px-4 py-3 rounded-[var(--square)] text-sm text-[var(--bg-light)] font-semibold bg-[var(--danger)]" 
                    />

                    <%-- Form fields --%>
                    <div class="space-y-4">

                        <%-- Email --%>
                        <div class="space-y-1.5">
                            <label 
                                class="block text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]"
                                for="<%= EmailBox.ClientID %>"
                            >
                                Email
                            </label>
                            <div class="input-wrap relative">
                                <asp:TextBox
                                    runat="server"
                                    ID="EmailBox"
                                    TextMode="Email"
                                    placeholder="you@school.com"
                                    MaxLength="150"
                                    CssClass="
                                        input-field
                                        w-full
                                        pl-10 pr-4 py-2.5
                                        rounded-[var(--square)]
                                        text-sm
                                        text-[var(--text)]
                                        bg-[var(--bg-light)]
                                        border-[1.5px] border-[var(--border)]
                                        transition-colors duration-150
                                    " />
                                <span class="input-icon absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none transition-colors duration-150 text-[var(--text-muted)]">
                                    <i data-lucide="mail" width="15" height="15"></i>
                                </span>
                            </div>
                            <asp:RequiredFieldValidator
                                runat="server"
                                ControlToValidate="EmailBox"
                                ErrorMessage="Email is required."
                                CssClass="block text-xs text-[var(--danger)]"
                                Display="Dynamic" 
                            />
                        </div>

                        <%-- Username --%>
                        <div class="space-y-1.5">
                            <label class="block text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]"
                                    for="<%= UsernameBox.ClientID %>">Username</label>
                            <div class="input-wrap relative">
                                <asp:TextBox
                                    runat="server"
                                    ID="UsernameBox"
                                    placeholder="yourname"
                                    MaxLength="50"
                                    CssClass="input-field w-full pl-10 pr-4 py-2.5 rounded-[var(--square)] text-sm text-[var(--text)] bg-[var(--bg-light)] border-[1.5px] border-[var(--border)] transition-colors duration-150" />
                                <span class="input-icon absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none transition-colors duration-150 text-[var(--text-muted)]">
                                    <i data-lucide="user" width="15" height="15"></i>
                                </span>
                            </div>
                            <asp:RequiredFieldValidator
                                runat="server"
                                ControlToValidate="UsernameBox"
                                ErrorMessage="Username is required."
                                CssClass="block text-xs text-[var(--danger)]"
                                Display="Dynamic" />
                        </div>

                        <%-- Password --%>
                        <div class="space-y-1.5">
                            <label class="block text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]"
                                    for="<%= PasswordBox.ClientID %>">
                                Password
                            </label>

                            <div class="input-wrap relative">
                                <asp:TextBox
                                    runat="server"
                                    ID="PasswordBox"
                                    TextMode="Password"
                                    placeholder="password"
                                    MaxLength="128"
                                    CssClass="
                                        input-field
                                        w-full
                                        pl-10 pr-10 py-2.5
                                        rounded-[var(--square)]
                                        text-sm
                                        text-[var(--text)]
                                        bg-[var(--bg-light)]
                                        border-[1.5px] border-[var(--border)]
                                        transition-colors duration-150
                                    " />

                                <span class="input-icon absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none transition-colors duration-150 text-[var(--text-muted)]">
                                    <i data-lucide="lock" width="15" height="15"></i>
                                </span>

                                <button type="button"
                                        onclick="togglePassword()"
                                        class="
                                            absolute right-3.5 top-1/2 -translate-y-1/2
                                            flex items-center justify-center
                                            transition-colors duration-150
                                            bg-transparent border-0
                                            cursor-pointer
                                            text-[var(--text-muted)]
                                        ">
                                    <i data-lucide="eye" id="pwEyeIcon" width="15" height="15"></i>
                                </button>
                            </div>

                            <asp:RequiredFieldValidator
                                runat="server"
                                ControlToValidate="PasswordBox"
                                ErrorMessage="Password is required."
                                CssClass="block text-xs text-[var(--danger)]"
                                Display="Dynamic" />
                        </div>

                        <%-- Confirm Password --%>
                        <div class="space-y-1.5">
                            <label class="block text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]"
                                    for="<%= ConfirmPasswordBox.ClientID %>">Confirm Password</label>
                            <div class="input-wrap relative">
                                <asp:TextBox
                                    runat="server"
                                    ID="ConfirmPasswordBox"
                                    TextMode="Password"
                                    placeholder="password"
                                    MaxLength="128"
                                    CssClass="input-field w-full pl-10 pr-10 py-2.5 rounded-[var(--square)] text-sm text-[var(--text)] bg-[var(--bg-light)] border-[1.5px] border-[var(--border)] transition-colors duration-150" />
                                <span class="input-icon absolute left-3.5 top-1/2 -translate-y-1/2 pointer-events-none transition-colors duration-150 text-[var(--text-muted)]">
                                    <i data-lucide="lock-keyhole" width="15" height="15"></i>
                                </span>
                                <button type="button" onclick="togglePassword('confirm')"
                                    class="absolute right-3.5 top-1/2 -translate-y-1/2 flex items-center justify-center transition-colors duration-150 bg-transparent border-0 cursor-pointer text-[var(--text-muted)]">
                                    <i data-lucide="eye" id="confirmEyeIcon" width="15" height="15"></i>
                                </button>
                            </div>
                            <asp:RequiredFieldValidator
                                runat="server"
                                ControlToValidate="ConfirmPasswordBox"
                                ErrorMessage="Please confirm your password."
                                CssClass="block text-xs text-[var(--danger)]"
                                Display="Dynamic" />
                            <asp:CompareValidator
                                runat="server"
                                ControlToValidate="ConfirmPasswordBox"
                                ControlToCompare="PasswordBox"
                                ErrorMessage="Passwords do not match."
                                CssClass="block text-xs text-[var(--danger)]"
                                Display="Dynamic" />
                        </div>

                    </div>

                    <%-- Divider --%>
                    <div class="h-px w-full bg-[var(--border)]"></div>

                    <%-- Submit --%>
                    <asp:Button
                        runat="server"
                        ID="Button2"
                        Text="Create account"
                        OnClick="register"
                        CssClass="w-full py-3 bg-[var(--primary)] hover:bg-[var(--secondary)] font-semibold text-sm text-[var(--bg-light)] shadow-l rounded-[var(--radius)] border-0 cursor-pointer transition" 
                    />

                    <%-- Sign in link --%>
                    <p class="text-center text-sm text-[var(--text-muted)]">
                        Already have an account?
                        <a href="Login.aspx"
                            class="font-semibold text-[var(--primary)] hover:text-[var(--secondary)] transition">
                            Sign in
                        </a>
                    </p>
                </div>
            </div>
        </div>
    </div>

    <script>
        (function () {
            var saved = localStorage.getItem('theme');
            if (saved === 'dark') document.documentElement.setAttribute('data-theme', 'dark');
        })();

        function togglePassword(which) {
            var boxId = which === 'pw' ? '<%= PasswordBox.ClientID %>' : '<%= ConfirmPasswordBox.ClientID %>';
            var iconId = which === 'pw' ? 'pwEyeIcon' : 'confirmEyeIcon';
            var box = document.getElementById(boxId);
            var icon = document.getElementById(iconId);
            var hidden = box.type === 'password';
            box.type = hidden ? 'text' : 'password';
            icon.setAttribute('data-lucide', hidden ? 'eye-off' : 'eye');
            if (window.lucide) lucide.createIcons();
        }
    </script>
</asp:Content>