<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Table.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Components.Table" %>

<div class="space-y-4">

    <asp:HiddenField ID="DataTableDeleteId" runat="server" />
    <asp:HiddenField ID="DataTableActionName" runat="server" />
    <asp:HiddenField ID="DataTableModalTitle" runat="server" />
    <asp:HiddenField ID="DataTableModalBody" runat="server" />
    <asp:HiddenField ID="DataTableModalButtonText" runat="server" />
    <div 
        id="DataTableDeleteModal" 
        class="fixed inset-0 bg-black/60 hidden z-[999]"
        style="display:none; align-items:center; justify-content:center;"
    >

        <div class="bg-[var(--bg)] p-4 rounded-xl shadow-lg w-96 border border-[#2c2c2e]">

            <!-- Header -->
            <div class="mb-2">
                <h2 class="text-lg font-semibold text-[var(--text)]">
                    <span id="DataTableDeleteTitle" runat="server"></span>
                </h2>
            </div>

            <!-- Body -->
            <p class="text-[var(--text-muted)] mb-6 leading-relaxed">
                <span id="DataTableDeleteBody" runat="server"></span>
            </p>

            <!-- Buttons -->
            <div class="flex justify-end gap-2 mt-4 pt-4 bg-[var(--bg-dark)] -mx-4 -mb-4 px-4 py-4 rounded-b-xl">

                <asp:Button 
                    runat="server"
                    ID="DataTableDeleteCancelBtn"
                    Text="Cancel"
                    OnClientClick="closeDataTableDeleteModal(); return false;"
                    CssClass="
                        px-4 py-2 
                        text-[var(--bg-dark)] font-semibold
                        bg-[var(--primary)] hover:bg-[var(--secondary)]  
                        rounded-[var(--square)] button-shadow transition cursor-pointer
                    " 
                />

                <asp:Button 
                    runat="server"
                    ID="DataTableDeleteConfirmBtn"
                    Text="Continue"
                    OnClick="DataTableConfirmDeleteClick"
                    CssClass="
                        px-4 py-1.5
                        text-[var(--bg-dark)] font-semibold 
                        bg-[var(--danger)] hover:bg-[var(--danger-hover)]
                        transition
                        rounded-[var(--square)] button-shadow transition cursor-pointer
                    " 
                />

            </div>

        </div>
    </div>

    <div class="flex justify-between items-center gap-4">

        <asp:TextBox 
            runat="server" 
            ID="SearchBox"
            CssClass="w-64 p-2 rounded-[var(--radius)] border border-[var(--border)] bg-[var(--bg-light)]"
            placeholder="Search..."
            onkeyup="debounceSearch(this)" />

        <asp:LinkButton 
            runat="server"
            ID="CreateBtn"
            OnClick="CreateClick"
            CssClass="
                flex items-center gap-1
                px-4 py-2 
                font-semibold text-[var(--bg-dark)] 
                bg-[var(--primary)] hover:bg-[var(--secondary)]
                rounded-[var(--radius)] button-shadow transition cursor-pointer
            ">

            <i data-lucide="plus" width="20" height="20"></i>
            <span>Create</span>

        </asp:LinkButton>

    </div>
        <div class="table-container overflow-x-auto">
        <div 
             class="table-container overflow-x-auto"
             style="border: var(--border-card); background: var(--bg-light);  box-shadow: var(--depth);"
        >
            <asp:GridView 
                ID="Grid"
                runat="server"
                AutoGenerateColumns="false"
                AllowSorting="true"
                AllowPaging="true"
                PageSize="2"
                OnSorting="GridSorting"
                OnRowCommand="GridRowCommand"
                DataKeyNames="ID"
                CssClass="min-w-[600px] border-collapse"
                PagerSettings-Visible="false"
            >
            </asp:GridView>
        </div>
        </div>

        <div class="flex justify-between items-center mt-4">

        <!-- LEFT: Showing X–Y -->
        <asp:Label 
            ID="PageInfoLabel" 
            runat="server"
            CssClass="text-sm text-[var(--text-muted)]" 
         />

        <!-- RIGHT: Buttons -->
        <div class="flex gap-2">

            <asp:LinkButton 
                runat="server"
                ID="PrevButton"
                OnClick="PrevPage"
                CssClass="flex items-center justify-center w-9 h-9 text-[var(--bg-dark)] bg-[var(--primary)] hover:bg-[var(--secondary)] rounded-[var(--radius)] button-shadow transition cursor-pointer"
            >
                    <i data-lucide="chevron-left"></i>
            </asp:LinkButton>

            <asp:LinkButton 
                runat="server"
                ID="NextButton"
                OnClick="NextPage"
                CssClass="flex items-center justify-center w-9 h-9 text-[var(--bg-dark)] bg-[var(--primary)] hover:bg-[var(--secondary)] rounded-[var(--radius)] button-shadow transition cursor-pointer"
            >
                <i data-lucide="chevron-right"></i>
            </asp:LinkButton>

    </div> 

        </div>
</div>

<style>
    .table-container {
        background: var(--bg);
        border-radius: var(--radius);
        box-shadow: var(--depth);
        overflow-x: auto;
    }

    table {
        border: var(--border-card);
        width: 100%;
    }

    th, td {
        padding: 8px;
        height: 10%;
    }

    th {
        background: var(--primary);
        color: var(--bg-dark);
    }

    tr:not(:last-child) {
        border-bottom: 1px solid var(--border-muted);
    }
</style>

<script>
    let searchTimeout;

    function debounceSearch(input) {
        clearTimeout(searchTimeout);

        searchTimeout = setTimeout(() => {
            __doPostBack('<%= this.UniqueID %>', '');
        }, 400); // 400ms delay
    }
</script>

<script>
    let selectedId = null;

    function openDataTableDeleteModal(btn) {

        const id = btn.getAttribute("data-id");

        const action = btn.getAttribute("data-action");

        const title =
            btn.getAttribute("data-title");

        const body =
            btn.getAttribute("data-body");

        const buttonText =
            btn.getAttribute("data-button-text");

        document.getElementById(
        "<%= DataTableDeleteId.ClientID %>"
    ).value = id;

        document.getElementById(
        "<%= DataTableActionName.ClientID %>"
    ).value = action;

        // DEFAULTS FROM SERVER

        const defaultTitle =
        "<%= DeleteModalTitle %>";

        const defaultBody =
        "<%= DeleteModalBody %>";

    const defaultButtonText =
        "<%= DeleteButtonText %>";

    // TITLE

    document.getElementById(
        "<%= DataTableDeleteTitle.ClientID %>"
    ).innerText =
        title || defaultTitle;

    // BODY

    document.getElementById(
        "<%= DataTableDeleteBody.ClientID %>"
    ).innerText =
        body || defaultBody;

    // BUTTON

    const confirmBtn =
        document.getElementById(
            "<%= DataTableDeleteConfirmBtn.ClientID %>"
        );

        confirmBtn.value =
            buttonText || defaultButtonText;

        // OPTIONAL BUTTON STYLE

        document.getElementById(
            "DataTableDeleteModal"
        ).style.display = "flex";
    }

    function closeDataTableDeleteModal() {
        document.getElementById("DataTableDeleteModal").style.display = "none";
    }
</script>
