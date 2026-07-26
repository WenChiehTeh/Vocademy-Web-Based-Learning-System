<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Table.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Components.Table" %>

<div class="space-y-4">

    <asp:HiddenField ID="DataTableModalId" runat="server" />
    <asp:HiddenField ID="DataTableModalAction" runat="server" />
    <asp:HiddenField ID="DataTableModalTitle" runat="server" />
    <asp:HiddenField ID="DataTableModalBody" runat="server" />
    <asp:HiddenField ID="DataTableModalButtonText" runat="server" />
    <div 
        id="DataTableModal" 
        class="fixed inset-0 bg-black/60 hidden z-[999]"
        style="display:none; align-items:center; justify-content:center;"
    >

        <div class="bg-[var(--bg)] p-4 rounded-xl shadow-lg w-96 border border-[#2c2c2e]">

            <!-- Header -->
            <div class="mb-2">
                <h2 class="text-lg font-semibold text-[var(--text)]">
                    <span id="DataTableModalTitleSpan" runat="server"></span>
                </h2>
            </div>

            <!-- Body -->
            <p class="text-[var(--text-muted)] mb-6 leading-relaxed">
                <span id="DataTableModalBodySpan" runat="server"></span>
            </p>

            <!-- Buttons -->
            <div class="flex justify-end gap-2 mt-4 pt-4 bg-[var(--bg-dark)] -mx-4 -mb-4 px-4 py-4 rounded-b-xl">

                <asp:Button 
                    runat="server"
                    ID="DataTableModalCancelBtn"
                    Text="Cancel"
                    OnClientClick="closeDataTableModal(); return false;"
                    CssClass="
                        px-4 py-2 
                        text-[var(--bg-dark)] font-semibold
                        bg-[var(--primary)] hover:bg-[var(--secondary)]  
                        rounded-[var(--square)] button-shadow transition cursor-pointer
                    " 
                />

                <asp:Button 
                    runat="server"
                    ID="DataTableModalConfirmBtn"
                    Text="Continue"
                    OnClick="DataTableConfirmClick"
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
                PageSize="10"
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
        }, 400);
    }

    function openDataTableModal(btn) {
        const id = btn.getAttribute("data-id");
        const action = btn.getAttribute("data-action");
        const title = btn.getAttribute("data-title");
        const body = btn.getAttribute("data-body");
        const buttonText = btn.getAttribute("data-button-text");
        const buttonCss = btn.getAttribute("data-button-css");

        document.getElementById("<%= DataTableModalId.ClientID %>").value = id;
        document.getElementById("<%= DataTableModalAction.ClientID %>").value = action;

        const defaultTitle = "<%= ModalTitle %>";
        const defaultBody = "<%= ModalBody %>";
        const defaultButtonText = "<%= ModalButtonText %>";

        document.getElementById("<%= DataTableModalTitleSpan.ClientID %>").innerText = title || defaultTitle;
        document.getElementById("<%= DataTableModalBodySpan.ClientID %>").innerText = body || defaultBody;

        const confirmBtn = document.getElementById("<%= DataTableModalConfirmBtn.ClientID %>");
        confirmBtn.value = buttonText || defaultButtonText;

        if (buttonCss) {
            confirmBtn.className = buttonCss;
        }

        document.getElementById("DataTableModal").style.display = "flex";
    }

    function closeDataTableModal() {
        document.getElementById("DataTableModal").style.display = "none";
    }
</script>
