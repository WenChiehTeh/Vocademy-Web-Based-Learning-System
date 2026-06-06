<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="CardTable.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Components.CardTable" %>

<div class="space-y-4">
    <asp:HiddenField ID="DeleteIdHidden" runat="server"/>

    <div class="flex justify-between items-center flex-wrap gap-4">

        <asp:TextBox
            runat="server"
            ID="SearchBox"
            AutoPostBack="true"
            OnTextChanged="SearchChanged"
            CssClass="
                w-64 p-2
                rounded-[var(--radius)]
                border border-[var(--border)]
                bg-[var(--bg-light)]
            "
            placeholder="Search..."
            onkeyup="debounceSearch(this)"
        />

        <asp:LinkButton
            runat="server"
            ID="CreateBtn"
            CssClass="
                flex items-center gap-1
                px-4 py-2
                font-semibold
                text-[var(--bg-dark)]
                bg-[var(--primary)]
                hover:bg-[var(--secondary)]
                rounded-[var(--radius)]
                button-shadow
                transition
                cursor-pointer
            "
        >
            <i data-lucide="plus" width="20" height="20"></i>
            <span>Create</span>
        </asp:LinkButton>

    </div>

    <div class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">

<asp:Repeater
    ID="CardRepeater"
    runat="server"
    OnItemCommand="CardCommand"
    OnItemDataBound="CardRepeater_ItemDataBound"
>

    <ItemTemplate>

    <div 
        class="
            flex flex-col justify-between
            p-6
            bg-[var(--bg-light)]
            box-shadow rounded-[var(--square)]
            overflow-hidden
        "
    >

        <!-- content container -->
        <asp:PlaceHolder
            ID="CardContentPlaceHolder"
            runat="server"
        />

        <div class="
            flex justify-center gap-3
            mt-4 pt-4
            border-t border-[var(--border)]
        ">

            <asp:LinkButton
                runat="server"
                CommandName="View"
                CommandArgument='<%# Eval(KeyField.ToString()) %>'
                CssClass="
                    flex items-center justify-center
                    w-9 h-9
                    hover:bg-[var(--bg)]
                    rounded-full
                    transition
                "
            >
                <i data-lucide="eye" width="18" height="18" class="text-[var(--primary)]"></i>
            </asp:LinkButton>

            <asp:LinkButton
                runat="server"
                CommandName="Edit"
                CommandArgument='<%# Eval(KeyField.ToString()) %>'
                CssClass="
                    flex items-center justify-center
                    w-9 h-9
                    hover:bg-[var(--bg)]
                    rounded-full
                    transition
                "
            >
                <i data-lucide="pencil" width="18" height="18" class="text-[var(--warning)]"></i>
            </asp:LinkButton>

            <button
                type="button"
                data-id='<%# Eval(KeyField.ToString()) %>'
                onclick="openDataTableModal(this)"
                class="
                    flex items-center justify-center
                    w-9 h-9
                    hover:bg-[var(--bg)]
                    rounded-full
                    transition
                "
            >
                <i data-lucide="trash-2" width="18" height="18" class="text-[var(--danger)]"></i>
            </button>

        </div>

    </div>

</ItemTemplate>

</asp:Repeater>

    </div>

    <div class="flex justify-between items-center mt-4">

        <asp:Label
            ID="PageInfoLabel"
            runat="server"
            CssClass="text-sm text-[var(--text-muted)]"
        />

        <div class="flex gap-2">

            <asp:LinkButton
                runat="server"
                ID="PrevButton"
                OnClick="PrevPage"
                CssClass="
                    flex items-center justify-center
                    w-9 h-9
                    text-[var(--bg-dark)]
                    bg-[var(--primary)]
                    hover:bg-[var(--secondary)]
                    rounded-[var(--radius)]
                    button-shadow
                    transition
                    cursor-pointer
                "
            >
                <i data-lucide="chevron-left"></i>
            </asp:LinkButton>

            <asp:LinkButton
                runat="server"
                ID="NextButton"
                OnClick="NextPage"
                CssClass="
                    flex items-center justify-center
                    w-9 h-9
                    text-[var(--bg-dark)]
                    bg-[var(--primary)]
                    hover:bg-[var(--secondary)]
                    rounded-[var(--radius)]
                    button-shadow
                    transition
                    cursor-pointer
                "
            >
                <i data-lucide="chevron-right"></i>
            </asp:LinkButton>

        </div>

    </div>

</div>

<div
    id="DataTableModal"
    class="fixed inset-0 bg-black/60 hidden z-[999]"
    style="display:none; align-items:center; justify-content:center;"
>

    <div class="
        bg-[var(--bg)]
        p-4
        rounded-xl
        shadow-lg
        w-96
        border border-[#2c2c2e]
    ">

        <div class="mb-2">

            <h2 class="text-lg font-semibold text-[var(--text)]">

                <span
                    id="DataTableModalTitleSpan"
                    runat="server"
                >
                    Delete this <%= EntityNameSingular %>?
                </span>

            </h2>

        </div>

        <p class="
            text-[var(--text-muted)]
            mb-6
            leading-relaxed
        ">

            <span
                id="DataTableModalBodySpan"
                runat="server"
            >
                Are you sure you want to delete this <%= EntityNameSingular %>? This action cannot be undone.
            </span>

        </p>

        <div class="
            flex justify-end gap-2
            mt-4 pt-4
            bg-[var(--bg-dark)]
            -mx-4 -mb-4
            px-4 py-4
            rounded-b-xl
        ">

            <asp:Button
                runat="server"
                ID="DataTableModalCancelBtn"
                Text="Cancel"
                OnClientClick="
                    closeDataTableModal();
                    return false;
                "
                CssClass="
                    px-4 py-2
                    text-[var(--bg-dark)]
                    font-semibold
                    bg-[var(--primary)]
                    hover:bg-[var(--secondary)]
                    rounded-[var(--square)]
                    button-shadow
                    transition
                    cursor-pointer
                "
            />

            <asp:Button
                runat="server"
                ID="DataTableModalConfirmBtn"
                Text="Continue"
                OnClick="DeleteConfirmClick"
                CssClass="
                    px-4 py-1.5
                    text-[var(--bg-dark)]
                    font-semibold
                    bg-[var(--danger)]
                    hover:bg-[var(--danger-hover)]
                    transition
                    rounded-[var(--square)]
                    button-shadow
                    cursor-pointer
                "
            />

        </div>

    </div>

</div>

<script>

    let searchTimeout;

    function debounceSearch(input) {
        clearTimeout(searchTimeout);
        searchTimeout = setTimeout(() => {
            input.blur();
        }, 400);
    }

    function openDataTableModal(btn) {
        const id = btn.getAttribute("data-id");
        document.getElementById("<%= DeleteIdHidden.ClientID %>").value = id;
        document.getElementById("DataTableModal").style.display = "flex";
    }

    function closeDataTableModal() {
        document.getElementById("DataTableModal").style.display = "none";
    }

</script>