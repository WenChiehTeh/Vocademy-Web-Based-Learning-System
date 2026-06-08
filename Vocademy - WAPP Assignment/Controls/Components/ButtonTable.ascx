<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="ButtonTable.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Components.ButtonTable" %>

<%@ Register Src="~/Controls/Components/Select.ascx" TagPrefix="Component" TagName="Select" %>

<div class="space-y-4">
    <asp:HiddenField ID="DeleteIdHidden" runat="server"/>

    <div class="flex justify-start items-center flex-wrap gap-4">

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

        <div class="w-52">
            <Component:Select runat="server" ID="LanguageSelect"/>
        </div>

    </div>

    <div class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">

<asp:Repeater
    ID="CardRepeater"
    runat="server"
    OnItemDataBound="CardRepeater_ItemDataBound"
>

    <ItemTemplate>

        <a
            href='<%# GetNavigateUrl(Container.DataItem) %>'
            class="
                flex flex-col justify-between
                p-6
                card gradient-hover rounded-[var(--square)]
                transition overflow-hidden cursor-pointer hover:scale-[1.01]
            "
        >

        <!-- content container -->
        <asp:PlaceHolder
            ID="CardContentPlaceHolder"
            runat="server"
        />

    </a>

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