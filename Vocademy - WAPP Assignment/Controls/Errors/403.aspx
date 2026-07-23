<%@ Page Language="C#" AutoEventWireup="true" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>403 - Access Denied</title>

    <script src="https://cdn.tailwindcss.com"></script>

    <link href="~/Content/site.css" rel="stylesheet" />

    <style>
        body {
            font-family: Inter, system-ui, sans-serif;
        }
    </style>
</head>
<body class="bg-gray-900">
    <form id="form1" runat="server">
        <main class="grid min-h-screen place-items-center px-6 py-24 sm:py-32 lg:px-8">
            <div class="text-center">
                <p class="text-base font-semibold text-indigo-400">
                    403
                </p>

                <h1 class="mt-4 text-5xl font-semibold tracking-tight text-white sm:text-7xl">
                    Access Denied
                </h1>

                <p class="mt-6 text-lg font-medium text-gray-400 sm:text-xl">
                    Sorry, you don't have permission to access this page.
                </p>

                <div class="mt-10 flex items-center justify-center gap-x-6">
                    <a href="<%= ResolveUrl("~/Pages/Home/User.aspx") %>"
                        class="
                            px-6 py-3
                            bg-[var(--primary)] hover:bg-[var(--secondary)]
                            font-semibold text-sm text-[var(--bg-light)]
                            rounded-[var(--radius)] button-shadow
                            cursor-pointer transition duration-200
                        "
                    >
                        Go back home
                    </a>

                    <a href="<%= ResolveUrl("~/Pages/Auth/Login.aspx") %>"
                        class="
                            px-6 py-3
                            bg-[var(--primary)] hover:bg-[var(--secondary)]
                            font-semibold text-sm text-[var(--bg-light)]
                            rounded-[var(--radius)] button-shadow
                            cursor-pointer transition duration-200
                        "
                    >
                        Login
                    </a>
                </div>
            </div>
        </main>
    </form>
</body>
</html>