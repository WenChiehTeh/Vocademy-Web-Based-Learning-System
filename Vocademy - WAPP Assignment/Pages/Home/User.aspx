<%@ Page Title="Home" Language="C#" MasterPageFile="~/Master/Site-User.Master" AutoEventWireup="true" CodeBehind="User.aspx.cs" Inherits="Vocademy___WAPP_Assignment.Pages.Home.User" %>

<asp:Content 
    ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server"
>
    <div>
    <div class="-m-6 mb-24 h-full hero-bg relative isolate px-6 pt-14 lg:px-8">
        <div aria-hidden="true" class="absolute inset-x-0 -top-40 -z-10 transform-gpu overflow-hidden blur-3xl sm:-top-80">
          <div style="clip-path: polygon(74.1% 44.1%, 100% 61.6%, 97.5% 26.9%, 85.5% 0.1%, 80.7% 2%, 72.5% 32.5%, 60.2% 62.4%, 52.4% 68.1%, 47.5% 58.3%, 45.2% 34.5%, 27.5% 76.7%, 0.1% 64.9%, 17.9% 100%, 27.6% 76.8%, 76.1% 97.7%, 74.1% 44.1%)" class="relative left-[calc(50%-11rem)] aspect-1155/678 w-144.5 -translate-x-1/2 rotate-30 bg-linear-to-tr from-[#ff80b5] to-[#9089fc] opacity-30 sm:left-[calc(50%-30rem)] sm:w-288.75"></div>
        </div>
        <div class="mx-auto max-w-2xl py-32 sm:py-48 lg:py-56">
          <div class="text-center">
            <h1 class="text-5xl font-semibold tracking-tight text-balance text-[var(--text)] sm:text-7xl">Welcome to <span class="text-[var(--primary)]">Vocademy</span></h1>
            <p class="mt-8 text-lg font-medium text-pretty text-[var(--text-muted)] sm:text-xl/8">Expand your vocabulary through interactive lessons, engaging quizzes, audio pronunciation, and personalized progress tracking. Learn smarter and communicate with confidence.</p>
          </div>
            <% if (Session["UserId"] == null) { %>

            <div class="mt-10 flex items-center justify-center gap-x-6">
                <a href="/Pages/Auth/Register.aspx"
                   class="
                        px-6 py-3
                        bg-[var(--primary)] hover:bg-[var(--secondary)]
                        font-semibold text-sm text-[var(--bg-light)]
                        rounded-[var(--radius)] button-shadow
                        cursor-pointer transition duration-200
                   ">
                    <div class="flex flex-row gap-2 items-center justify-center">
                        <i data-lucide="user-plus" class="w-4 h-4"></i>
                        Register
                    </div>
                </a>

                <a href="/Pages/Auth/Login.aspx"
                   class="
                        px-4 py-3
                        bg-transparent
                        font-semibold text-sm text-[var(--primary)] hover:text-[var(--secondary)]
                        cursor-pointer transition duration-200 hover:underline
                   ">
                    <div class="flex flex-row gap-2 items-center justify-center">
                        <i data-lucide="log-in" class="w-4 h-4"></i>
                        Login
                    </div>
                </a>
            </div>

            <% } %>
        </div>
        <div aria-hidden="true" class="absolute inset-x-0 top-[calc(100%-13rem)] -z-10 transform-gpu overflow-hidden blur-3xl sm:top-[calc(100%-30rem)]">
          <div style="clip-path: polygon(74.1% 44.1%, 100% 61.6%, 97.5% 26.9%, 85.5% 0.1%, 80.7% 2%, 72.5% 32.5%, 60.2% 62.4%, 52.4% 68.1%, 47.5% 58.3%, 45.2% 34.5%, 27.5% 76.7%, 0.1% 64.9%, 17.9% 100%, 27.6% 76.8%, 76.1% 97.7%, 74.1% 44.1%)" class="relative left-[calc(50%+3rem)] aspect-1155/678 w-144.5 -translate-x-1/2 bg-linear-to-tr from-[#ff80b5] to-[#9089fc] opacity-30 sm:left-[calc(50%+36rem)] sm:w-288.75"></div>
        </div>
      </div>

<section class="py-16 bg-[var(--bg-dark)]">
    <div class="mx-auto max-w-4xl px-6">
        <div class="rounded-[var(--radius)] bg-[var(--bg-light)] box-shadow p-8">
            
            <div class="flex flex-col md:flex-row md:items-center md:justify-between gap-6 mb-6">
                <div>
                    <h2 class="text-3xl font-semibold text-[var(--text)]">
                        Word of the Day
                    </h2>
                    <p class="text-[var(--text-muted)] mt-2">
                        Learn something new today.
                    </p>
                </div>

                <select
                    id="languageDropdown"
                    class="px-4 py-3 rounded-[var(--radius)] border border-gray-300 bg-white min-w-56"
                >
                    <option>Loading languages...</option>
                </select>
            </div>

            <div class="grid md:grid-cols-3 gap-6">
                <div class="p-5 rounded-xl bg-[var(--bg)] card">
                    <p class="text-sm font-semibold text-[var(--text-muted)]">Word</p>
                    <p id="word" class="text-2xl font-bold text-[var(--primary)] mt-2">-</p>
                </div>

                <div class="p-5 rounded-xl bg-[var(--bg)] card">
                    <p class="text-sm font-semibold text-[var(--text-muted)]">Meaning</p>
                    <p id="meaning" class="mt-2 text-[var(--text)]">-</p>
                </div>

                <div class="p-5 rounded-xl bg-[var(--bg)] card">
                    <p class="text-sm font-semibold text-[var(--text-muted)]">Example</p>
                    <p id="example" class="italic mt-2 text-[var(--text)]">-</p>
                </div>
            </div>
        </div>
    </div>
</section>

    <section class="-m-6 bg-[var(--bg)] py-24 sm:py-32">
    <div>
        <div class="mx-auto max-w-2xl px-6 lg:max-w-7xl lg:px-8">

        <div class="text-center mb-16">
          <h1 class="text-3xl font-semibold tracking-tight text-balance text-[var(--text)] sm:text-5xl">Features</h1>
          <p class="mt-8 text-lg font-medium text-pretty text-[var(--text-muted)] sm:text-xl/8">Everything you need to master vocabulary.</p>
        </div>

            <div class="mt-10 grid gap-4 sm:mt-16 lg:grid-cols-3 lg:grid-rows-2">

                <div class="relative lg:row-span-2">
                    <div class="absolute inset-px box-shadow rounded-[var(--radius)] bg-[var(--bg-light)] lg:rounded-l-4xl"></div>

                    <div class="relative flex h-full flex-col rounded-[calc(var(--radius)+1px)] p-8 sm:p-10">
                        <i data-lucide="brain"></i>

                        <p class="mt-6 text-2xl font-semibold text-[var(--text)]">
                            Interactive Quizzes
                        </p>

                        <p class="mt-4 text-[var(--text-muted)] leading-7">
                            Challenge yourself with vocabulary quizzes designed to reinforce learning and improve retention through active recall.
                        </p>

                        <div class="mt-auto pt-8">
                            <ul class="space-y-3 text-sm text-[var(--text-muted)]">
                                <li>✓ Multiple quiz formats</li>
                                <li>✓ Instant feedback</li>
                                <li>✓ Vocabulary mastery tracking</li>
                            </ul>
                        </div>
                    </div>

                    <div class="pointer-events-none absolute inset-px rounded-lg shadow-sm outline outline-white/10 lg:rounded-l-4xl"></div>
                </div>
            
                <div class="relative">
                    <div class="absolute inset-px box-shadow rounded-[var(--radius)] bg-[var(--bg-light)]"></div>

                    <div class="relative flex h-full flex-col p-8">
                        <i data-lucide="circle-play"></i>

                        <p class="mt-4 text-xl font-semibold text-[var(--text)]">
                            Live Quiz Experience
                        </p>

                        <p class="mt-3 text-[var(--text-muted)]">
                            Join real-time quiz sessions and compete with other learners.
                        </p>
                    </div>

                    <div class="pointer-events-none absolute inset-px rounded-lg shadow-sm outline outline-white/10"></div>
                </div>

                <div class="relative">
                    <div class="absolute inset-px box-shadow rounded-[var(--radius)] bg-[var(--bg-light)]"></div>

                    <div class="relative flex h-full flex-col p-8">
                        <i data-lucide="library-big"></i>

                        <p class="mt-4 text-xl font-semibold text-[var(--text)]">
                            Vocabulary Categories
                        </p>

                        <p class="mt-3 text-[var(--text-muted)]">
                            Explore words organized by topics such as Business, Technology, Travel, and Daily Conversation.
                        </p>
                    </div>

                    <div class="pointer-events-none absolute inset-px rounded-lg shadow-sm outline outline-white/10"></div>
                </div>

                <div class="relative">
                    <div class="absolute inset-px box-shadow rounded-[var(--radius)] bg-[var(--bg-light)]"></div>

                    <div class="relative flex h-full flex-col p-8">
                        <i data-lucide="volume-2"></i>

                        <p class="mt-4 text-xl font-semibold text-[var(--text)]">
                            Audio Pronunciation
                        </p>

                        <p class="mt-3 text-[var(--text-muted)]">
                            Listen to word pronunciations and improve your speaking confidence.
                        </p>
                    </div>

                    <div class="pointer-events-none absolute inset-px rounded-lg shadow-sm outline outline-white/10"></div>
                </div>

                <div class="relative">
                    <div class="absolute inset-px box-shadow rounded-[var(--radius)] bg-[var(--bg-light)]"></div>

                    <div class="relative flex h-full flex-col p-8">
                        <i data-lucide="book-open"></i>

                        <p class="mt-4 text-xl font-semibold text-[var(--text)]">
                            Interactive Lessons
                        </p>

                        <p class="mt-3 text-[var(--text-muted)]">
                            Learn new words through structured lessons and practical examples.
                        </p>
                    </div>

                    <div class="pointer-events-none absolute inset-px rounded-lg shadow-sm outline outline-white/10"></div>
                </div>

            </div>
        </div>
    </div>
    </section>

    <div class="py-24 sm:py-32">
      <div class="mx-auto max-w-7xl px-6 lg:px-8">
        <div class="text-center mb-16">
          <h1 class="text-3xl font-semibold tracking-tight text-balance text-[var(--text)] sm:text-5xl">Learning by the Numbers</h1>
          <p class="mt-8 text-lg font-medium text-pretty text-[var(--text-muted)] sm:text-xl/8">Join thousands of learners expanding their vocabulary through interactive lessons, quizzes, and consistent practice.</p>
        </div>
        <dl class="grid grid-cols-1 gap-x-8 gap-y-16 text-center lg:grid-cols-3">
          <div class="mx-auto flex max-w-xs flex-col gap-y-4">
            <dt class="text-base/7 text-[var(--text-muted)]">Vocabulary Words Available</dt>
            <dd class="order-first text-3xl font-semibold tracking-tight text-[var(--text)] sm:text-5xl">5,000+</dd>
          </div>
          <div class="mx-auto flex max-w-xs flex-col gap-y-4">
            <dt class="text-base/7 text-[var(--text-muted)]">Interactive Lessons & Quizzes</dt>
            <dd class="order-first text-3xl font-semibold tracking-tight text-[var(--text)] sm:text-5xl">250+</dd>
          </div>
          <div class="mx-auto flex max-w-xs flex-col gap-y-4">
            <dt class="text-base/7 text-[var(--text-muted)]">Interactive Lessons & Quizzes</dt>
            <dd class="order-first text-3xl font-semibold tracking-tight text-[var(--text)] sm:text-5xl">250+</dd>
          </div>
        </dl>
      </div>
    </div>

    <section class="relative isolate overflow-hidden bg-[var(--bg)]">
      <div class="absolute inset-0 -z-10 bg-[radial-gradient(45rem_50rem_at_top,var(--color-indigo-500),transparent)] opacity-10"></div>
      <div class="absolute inset-y-0 right-1/2 -z-10 mr-16 w-[200%] origin-bottom-left skew-x-[-30deg] ring-1 shadow-indigo-500/5 ring-white/5 sm:mr-28 lg:mr-0 xl:mr-16 xl:origin-center"></div>
        <div class="text-center mb-16">
          <h1 class="text-3xl font-semibold tracking-tight text-balance text-[var(--text)] sm:text-5xl">Testimonials</h1>
        </div>
        <div class="mx-auto max-w-2xl lg:max-w-4xl">
        <figure class="mt-10">
          <blockquote class="text-center text-xl/8 font-semibold text-[var(--text)] sm:text-2xl/9">
            <p>“Vocademy made learning new words enjoyable. The quizzes helped me remember vocabulary much faster than traditional memorization techniques.”</p>
          </blockquote>
          <figcaption class="mt-10">
            <img src="https://github.com/shadcn.png" alt="" class="mx-auto size-10 rounded-full" />
            <div class="mt-4 flex items-center justify-center space-x-3 text-base">
              <div class="font-semibold text-[var(--text)]">Sarah Lim</div>
              <svg viewBox="0 0 2 2" width="3" height="3" aria-hidden="true" class="fill-white">
                <circle r="1" cx="1" cy="1" fill="currentColor" />
              </svg>
              <div class="text-[var(--text-muted)]">University Student</div>
            </div>
          </figcaption>
        </figure>

        <figure class="mt-10">
          <blockquote class="text-center text-xl/8 font-semibold text-[var(--text)] sm:text-2xl/9">
            <p>“The pronunciation feature and daily practice quizzes helped me become more confident when speaking and writing in English.”</p>
          </blockquote>
          <figcaption class="mt-10">
            <img src="https://github.com/maxleiter.png" alt="" class="mx-auto size-10 rounded-full" />
            <div class="mt-4 flex items-center justify-center space-x-3 text-base">
              <div class="font-semibold text-[var(--text)]">Daniel Wong</div>
              <svg viewBox="0 0 2 2" width="3" height="3" aria-hidden="true" class="fill-white">
                <circle r="1" cx="1" cy="1" fill="currentColor" />
              </svg>
              <div class="text-[var(--text-muted)]">English Learner</div>
            </div>
          </figcaption>
        </figure>

        <figure class="mt-10">
          <blockquote class="text-center text-xl/8 font-semibold text-[var(--text)] sm:text-2xl/9">
            <p>“Vocademy provides an engaging way for students to expand their vocabulary. The progress tracking makes it easy to monitor learning outcomes.”</p>
          </blockquote>
          <figcaption class="mt-10">
            <img src="https://github.com/evilrabbit.png" alt="" class="mx-auto size-10 rounded-full" />
            <div class="mt-4 flex items-center justify-center space-x-3 text-base">
              <div class="font-semibold text-[var(--text)]">Emily Tan</div>
              <svg viewBox="0 0 2 2" width="3" height="3" aria-hidden="true" class="fill-white">
                <circle r="1" cx="1" cy="1" fill="currentColor" />
              </svg>
              <div class="text-[var(--text-muted)]">Language Instructor</div>
            </div>
          </figcaption>
        </figure>
      </div>
    </section>

    <style>
        .hero-bg {
            background:
                radial-gradient(
                    circle at top center,
                    color-mix(in oklch, var(--primary) 15%, transparent),
                    transparent 60%
                ),
                var(--bg-dark);
        }
    </style>

    <script>
        const API_HOST = "https://vocademy-language-api.onrender.com";

        async function loadLanguages() {
            try {
                const response = await fetch(`${API_HOST}/api/languages`);
                const data = await response.json();

                const dropdown = document.getElementById("languageDropdown");
                dropdown.innerHTML = "";

                data.languages.forEach(language => {
                    const option = document.createElement("option");
                    option.value = language.code;
                    option.textContent = language.name;
                    dropdown.appendChild(option);
                });

                // Load first language automatically
                if (data.languages.length > 0) {
                    loadWord(data.languages[0].code);
                }
            } catch (error) {
                console.error(error);
            }
        }

        async function loadWord(languageCode) {
            try {
                const response = await fetch(`${API_HOST}/api/word-of-the-day?lang=${languageCode}`);

                const data = await response.json();

                document.getElementById("word").textContent = data.word;
                document.getElementById("meaning").textContent = data.meaning;
                document.getElementById("example").textContent = data.example;
            } catch (error) {
                console.error(error);
            }
        }

        document
            .getElementById("languageDropdown")
            .addEventListener("change", function () {
                loadWord(this.value);
            });

        loadLanguages();
    </script>
</asp:Content>