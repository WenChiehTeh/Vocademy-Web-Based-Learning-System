<%@ Page Title="Update Admin" Language="C#" MasterPageFile="~/Master/Site-Admin.Master" AutoEventWireup="true" CodeBehind="Update.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Admins.Update" %>

<asp:Content ID="TitleContent" ContentPlaceHolderID="Title" runat="server"></asp:Content>

<asp:Content ID="Breadcrumbs" ContentPlaceHolderID="Breadcrumbs" runat="server">

    <a href="#" class="text-[var(--text)] text-sm">
        Accounts
    </a>

    <span class="text-[var(--text)]">/</span>

    <a href='<%= ResolveUrl("~/Pages/Admins/ViewAll.aspx") %>'  class="text-[var(--text)] text-sm">
        Admins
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

<div class="w-full mt-6 space-y-4 m-auto box-shadow bg-gradient p-4 rounded-[var(--square)]">

    <div>
        <h1 class="text-lg font-semibold uppsercase">
            <%= Username %>
        </h1>
        <p class="text-sm font-normal">
            Updating 
            <%= Username %>
        </p>
    </div>

    <!-- STRUCTURE: -->
        <!-- Label for input -->
        <!-- Actual input -->
        <!-- Error label (optional) -->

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
            <label class="block mb-1 text-xs font-semibold uppercase tracking-widest text-[var(--text-muted)]">New Password</label>
            <asp:TextBox ID="passwordInput" runat="server" TextMode="Password" CssClass="w-full p-2 bg-[var(--bg-light)] rounded-[var(--square)] border border-[var(--border)] input-field s duration-150" />
            <asp:Label ID="passwordError" runat="server" CssClass="text-[var(--danger)] text-sm font-semibold mt-1 block" Visible="false" />
            <p class="text-[var(--text-muted)] text-xs">Leave blank to keep existing password</p>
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
        <asp:LinkButton 
            ID="submitBtn" 
            runat="server" 
            Text="Update"
            CssClass="
                flex flex-row items-center gap-1
                px-4 py-2
                bg-[var(--primary)] text-[var(--bg-dark)] hover:bg-[var(--secondary)]
                rounded-[var(--radius)] button-shadow
                transition cursor-pointer
            "
            OnClick="updateUser"
        >
        
            <i data-lucide="edit" width="20" height="20"></i>
            <span class="font-semibold">Update</span>

        </asp:LinkButton>
    </div>

</div>

</asp:Content>

