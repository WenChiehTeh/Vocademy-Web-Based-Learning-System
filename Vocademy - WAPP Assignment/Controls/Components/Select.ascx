<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Select.ascx.cs" Inherits="Vocademy___WAPP_Assignment.Controls.Components.Select" %>

<div class="relative w-full custom-select-wrapper">

    <!-- Hidden Value -->
    <asp:HiddenField ID="selectedValue" runat="server" />

    <!-- Trigger -->
    <button 
        type="button"
        class="
            custom-select-trigger
            w-full h-9
            px-3
            bg-[var(--bg-light)]
            border border-[var(--border)]
            rounded-[var(--square)]
            flex items-center justify-between
            text-left text-sm
            transition-all duration-150
            hover:border-[var(--primary)]
            focus:outline-none
            focus:ring-2
            focus:ring-[var(--primary)]
        "
    >

        <span
            id="selectedText"
            runat="server"
            class="custom-select-text text-[var(--text-muted)]"
        >
        </span>

        <i 
            data-lucide="chevron-down"
            class="
                custom-select-icon
                w-4 h-4
                text-[var(--text-muted)]
                transition-transform duration-200
            "
        ></i>

    </button>

    <!-- Dropdown -->
    <div
        class="
            custom-select-dropdown
            hidden
            absolute
            left-0 top-full mt-2 z-50
            w-full
            bg-[var(--bg-light)]
            rounded-[var(--square)] box-shadow border border-[var(--border)]
            overflow-hidden
        "
    >

    <asp:Literal
        ID="OptionsLiteral"
        runat="server"
    />

    </div>

</div>

<script>

    (() => {

        const wrapper = document.currentScript.previousElementSibling;

        const trigger = wrapper.querySelector(".custom-select-trigger");
        const dropdown = wrapper.querySelector(".custom-select-dropdown");
        const text = wrapper.querySelector(".custom-select-text");
        const hiddenInput = wrapper.querySelector("input[type='hidden']");
        const icon = wrapper.querySelector(".custom-select-icon");

        trigger.addEventListener("click", () => {

            dropdown.classList.toggle("hidden");

            icon.classList.toggle("rotate-180");

        });

        wrapper.querySelectorAll(".custom-select-option")
            .forEach(option => {

                option.addEventListener("click", () => {

                    const value = option.dataset.value;
                    const label = option.innerText;

                    hiddenInput.value = value;

                    text.innerText = label;

                    text.classList.remove("text-[var(--text-muted)]");

                    dropdown.classList.add("hidden");

                    icon.classList.remove("rotate-180");

                });

            });

        document.addEventListener("click", (e) => {

            if (!wrapper.contains(e.target)) {

                dropdown.classList.add("hidden");

                icon.classList.remove("rotate-180");

            }

        });

    })();

</script>