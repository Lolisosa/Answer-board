# Answer Board

A team quiz with five tasks, live results and a scoreboard. Students answer in their browser, and the teacher runs everything from the admin panel.

- **GitHub Pages** hosts the website, for free.
- **Supabase** stores the answers and sends them live to every open page, for free.

| File | What it is |
|---|---|
| `index.html` | The whole website |
| `config.js` | Your Supabase address and key (you fill this in) |
| `supabase-setup.sql` | Creates the database table and its security rules (you run this once in Supabase) |
| `.nojekyll` | Tells GitHub Pages to serve the files as they are |

Setup takes about 15 minutes.

---

## Part 1: Supabase (the database)

### 1. Create a project
1. Go to <https://supabase.com> and sign in (you can use your GitHub account).
2. Click **New project**.
3. Fill in:
   - **Name:** anything, like `answer-board`.
   - **Database password:** click **Generate**. You won't need it for this site.
   - **Region:** pick one close to you, like *North EU (Stockholm)*.
4. Click **Create new project** and wait a minute or two.

### 2. Create the teacher account
1. Go to **Authentication → Users → Add user → Create new user**.
2. Enter your email and a password. Tick **Auto Confirm User**.
3. Click **Create user**.

This account is the only one that can save changes in the admin panel.

### 3. Turn on anonymous sign-ins for students
Students don't create accounts. Each device gets an anonymous id automatically.

1. Go to **Authentication → Sign In / Providers** (on some dashboards it is **Authentication → Settings**).
2. Turn on **Allow anonymous sign-ins**.
3. Click **Save**.

> **Important for classrooms:** Supabase normally allows only **30 anonymous sign-ins per hour from the same network**. A whole class on the Chalmers Wi-Fi counts as one network. To raise the limit:
> 1. Go to **Authentication → Rate Limits**.
> 2. Raise **Anonymous users** (for example to 500).
> 3. Click **Save**.
>
> Each device only signs in once and is remembered after that.

### 4. Create the table and security rules
1. Go to **SQL Editor → New query**.
2. Open `supabase-setup.sql`, copy everything, and paste it into the editor.
3. On the **last line**, change `teacher@example.com` to the email you used in step 2.
4. Click **Run**. You should see *Success. No rows returned*.

The security rules work like this:
- everyone can read the answers;
- each device can only change its own team's answers;
- only the teacher account can change settings, edit other teams or delete answers.

**Adding another teacher later:**
1. Create the user under **Authentication → Users**.
2. Run this in the SQL Editor, with their email:
   ```sql
   insert into public.teachers (email) values ('other.teacher@chalmers.se');
   ```

### 5. Copy the address and key into `config.js`
1. Go to **Project Settings → API** (or click the **Connect** button at the top).
2. Copy the **Project URL**. It looks like `https://abcdefghijkl.supabase.co`.
3. Copy the **anon public** key. Newer dashboards call it the **publishable** key, `sb_publishable_…`.
4. Open `config.js` and paste them in:

```js
window.ANSWER_BOARD_SUPABASE = {
  url: "https://abcdefghijkl.supabase.co",
  anonKey: "eyJhbGciOi..."
};
```

These two values are meant to be public. **Never** paste the `service_role` / secret key into any file.

---

## Part 2: GitHub Pages (the website)

### 6. Create a repository
1. Sign in at <https://github.com>.
2. Click **+ → New repository**.
3. **Repository name:** for example `answer-board`.
4. Choose **Public**. GitHub Pages is free for public repositories. Private repositories need GitHub Pro, which is free for students and teachers through GitHub Education.
5. Click **Create repository**.

### 7. Upload the files
1. On the new repository page, click **uploading an existing file**.
2. Drag in **all the files** from this folder, including `config.js` (now filled in) and `.nojekyll`.
   - If Windows hides `.nojekyll`, the site works without it.
3. Click **Commit changes**.

### 8. Turn on GitHub Pages
1. Go to **Settings → Pages**.
2. Under **Build and deployment**:
   - **Source:** *Deploy from a branch*
   - **Branch:** `main`, folder `/ (root)`
3. Click **Save**.
4. Wait a minute and reload the page. The address appears at the top:

```
https://YOUR-GITHUB-NAME.github.io/answer-board/
```

That's the link to give the students. You can also turn it into a QR code.

---

## Using it

- **Students** open the link, enter the student code, pick a team name and colour, and answer.
- **Teacher:**
  1. Enter the admin code instead of the student code.
  2. Sign in with the teacher account from step 2.
  3. From there you can:
     - open and close tasks;
     - set right answers and keywords;
     - edit or delete teams;
     - change the codes;
     - export the results;
     - reset everything.

## Changing something later
1. Edit the file on GitHub: click it, then the pencil icon, then **Commit changes**.
2. GitHub Pages updates within a minute or two.
3. If you don't see the change, do a hard refresh (**Ctrl + F5**).

## If something doesn't work

| What you see | What to check |
|---|---|
| "This page is not connected to its database yet" | `config.js` still has `PASTE-…` values, or it wasn't uploaded. |
| "Could not connect to the answer database" | Anonymous sign-ins are off (step 3), or the rate limit was hit (raise it in step 3). |
| Answers don't save | `supabase-setup.sql` wasn't run (step 4). Check **Table Editor** for a table called `board`. |
| Other teams' answers only show after a while | Live updates didn't turn on. The page still refreshes every 20 seconds. Run the SQL again, or turn on Realtime for `board` under **Database → Publications**. |
| Teacher can't save changes | The email on the last line of the SQL must match the teacher user exactly. Run the `insert into public.teachers …` line again with the right email. |
| The Supabase project is "paused" | Free projects pause after a week with no visits. Open the Supabase dashboard and click **Restore project** before class. |
