<%@ Page Title="Update Educator" Language="C#" MasterPageFile="~/Master/Site-Admin.Master" AutoEventWireup="true" CodeBehind="Update.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Educators.Update" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="Title" runat="server"></asp:Content>

<asp:Content ID="Breadcrumbs" ContentPlaceHolderID="Breadcrumbs" runat="server">

    <a href="#" class="text-[var(--text)] text-sm">
        Accounts
    </a>

    <span class="text-[var(--text)]">/</span>

    <a href='<%= ResolveUrl("~/Pages/Users/ViewAll.aspx") %>'  class="text-[var(--text)] text-sm">
        Educators
    </a>

    <span class="text-[var(--text)] font-medium">/</span>

    <a href="#" class="text-[var(--text)] text-sm font-medium">
        Update
    </a>

    <span class="text-[var(--text)] font-medium">/</span>

    <a href="#" class="text-[var(--text)] text-sm font-medium">
       <asp:Label ID="breadcrumbUsername" runat="server" />
    </a>

    <span class="text-[var(--text)] font-medium">/</span>

</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<div class="w-full mt-8">
    <div class="grid grid-cols-1 xl:grid-cols-4 gap-6 items-start">
        <div class="xl:col-span-2">

            <div class="w-full space-y-4 m-auto box-shadow bg-gradient p-4 rounded-[var(--radius)] overflow-hidden">

                <!-- STRUCTURE: -->
                    <!-- Label for input -->
                    <!-- Actual input -->
                    <!-- Error label (optional) -->

                <div class="-m-4 mb-4 px-6 py-4 bg-[var(--bg-light)] box-shadow">

                    <h1 class="text-2xl font-semibold tracking-tight text-[var(--text)]"><%= Username %></h1>
                    <p class="text-sm text-[var(--text-muted)] mt-1">Updating Educator: <%= Username %></p>

                </div>

                <div class="grid grid-cols-1 lg:grid-cols-2 gap-4">

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">Email</label>
                        <asp:TextBox ID="emailInput" runat="server" CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150" />
                        <asp:Label ID="emailError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold  mt-1 block" Visible="false" />
                    </div>

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">Username</label>
                        <asp:TextBox ID="usernameInput" runat="server" CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150" />
                        <asp:Label ID="usernameError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold mt-1 block" Visible="false" />
                    </div>

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">Password</label>
                        <asp:TextBox ID="passwordInput" runat="server" TextMode="Password" CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150" />
                        <asp:Label ID="passwordError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold mt-1 block" Visible="false" />
                    </div>

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">Retype Password</label>
                        <asp:TextBox ID="retypePasswordInput" runat="server" TextMode="Password" CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150" />
                    </div>

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">First Name</label>
                        <asp:TextBox ID="firstNameInput" runat="server" CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150" />
                        <asp:Label ID="firstNameError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold mt-1 block" Visible="false" />
                    </div>

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">Last Name</label>
                        <asp:TextBox ID="lastNameInput" runat="server" CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150" />
                        <asp:Label ID="lastNameError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold mt-1 block" Visible="false" />
                    </div>

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">Phone Number</label>
                        <asp:TextBox ID="phoneInput" runat="server" CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150" />
                        <asp:Label ID="phoneError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold mt-1 block" Visible="false" />
                    </div>

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">Date of Birth</label>
                        <asp:TextBox ID="dobInput" runat="server" TextMode="Date" CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150" />
                        <asp:Label ID="dobError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold mt-1 block" Visible="false" />
                    </div>

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">Gender</label>
                        <asp:DropDownList ID="genderInput" runat="server" CssClass="form-control w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150">
                            <asp:ListItem Text="Select" Value="" />
                            <asp:ListItem Text="Male" Value="Male" />
                            <asp:ListItem Text="Female" Value="Female" />
                        </asp:DropDownList>
                        <asp:Label ID="genderError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold mt-1 block" Visible="false" />
                    </div>

                    <div>
                        <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">Country</label>
                        <asp:DropDownList
                            ID="countryInput"
                            runat="server"
                            CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150">
                        </asp:DropDownList>
                        <asp:Label ID="countryError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold mt-1 block" Visible="false" />
                    </div>
                </div>

                <div class="flex justify-end gap-2 mt-4">
                    <a
                        href='<%= ResolveUrl("~/Pages/Users/ViewAll.aspx") %>'
                        class="
                            flex flex-column gap-1
                            h-10
                            px-3 py-2
                            inline-flex items-center gap-2
                            font-semibold text-sm text-[var(--primary)] hover:text-[var(--secondary)]
                            transition cursor-pointer hover:underline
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
                        Text="Create"
                        CssClass="
                            flex flex-row items-center gap-1
                            px-4 py-2
                            bg-[var(--primary)] text-[var(--bg-dark)] hover:bg-[var(--secondary)]
                            rounded-[var(--radius)] button-shadow
                            transition cursor-pointer
                        "
                        OnClick="updateUser"
                    >
        
                        <i data-lucide="plus" width="20" height="20"></i>
                        <span class="font-semibold">Create</span>

                    </asp:LinkButton>
                </div>

            </div>
        </div>

        <div class="space-y-6">
            <div class="bg-gradient rounded-[var(--radius)] box-shadow overflow-hidden">

            <div class="flex items-center gap-2 px-5 py-3 mb-4 bg-[var(--bg-light)] box-shadow">
                <i data-lucide="user-plus" width="18" height="18"></i>
                <h2 class="text-sm font-semibold text-[var(--text)]">User Creation Guidelines</h2>
            </div>

            <div class="m-5 space-y-4 text-sm text-[var(--text-muted)]">

                <div>
                    <p class="font-medium text-[var(--text)] mb-1">
                        Email Address
                    </p>

                    <p>
                        Use a valid and unique email address. This will be used for account identification and notifications.
                    </p>
                </div>

                <div>
                    <p class="font-medium text-[var(--text)] mb-1">
                        Username
                    </p>

                    <p>
                        Choose a unique username that is easy to recognize and does not contain inappropriate content.
                    </p>
                </div>

                <div>
                    <p class="font-medium text-[var(--text)] mb-1">
                        Password
                    </p>

                    <p>
                        Use a strong password with a combination of uppercase letters, lowercase letters, numbers, and special characters.
                    </p>
                </div>

                <div>
                    <p class="font-medium text-[var(--text)] mb-1">
                        Personal Information
                    </p>

                    <p>
                        Ensure the user's name, phone number, date of birth, and gender are entered accurately.
                    </p>
                </div>

                <div>
                    <p class="font-medium text-[var(--text)] mb-1">
                        Country Selection
                    </p>

                    <p>
                        Select the country that best represents the user's primary location for localization purposes.
                    </p>
                </div>

            </div>
            </div>
        </div>
    </div>
</div>

</asp:Content>
