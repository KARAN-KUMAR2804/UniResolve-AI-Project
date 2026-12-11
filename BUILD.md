# BUILD.md — UniResolve AI (Simple Version)

**Course:** Software Engineering — 3rd semester project
**Title:** Ethics, Judgment, and Responsibility in AI-Supported Teaching and Research
**One line:** Students submit complaints (like wrong mid marks). A simple AI checks them against
university rules and ethics. A teacher makes the final decision. An admin watches everything.

> Claude: read `CLAUDE.md` first. Build **one phase at a time** and stop after each phase.
>
> **Note:** the theme reference images are in the `theme/` folder (this file calls it `design/`).

---

## 1. The story (what the app does)

1. A **student** registers and logs in.
2. The student submits a **case**: category (e.g. *Marks*), title, description
   ("my mid marks were uploaded wrong, I got 12 but should be 18"), uploads an **evidence** file
   and **chooses the teacher** it is sent to (added feature).
3. The **AI** analyzes the case automatically when it is submitted:
   - finds which **university rules** match (by category + keywords)
   - lists which **ethics principles** apply (fairness, honesty, privacy...)
   - checks whether evidence was uploaded
   - gives a **suggestion** (*Looks valid* / *Needs review* / *Not enough evidence*) and **reasons**
4. The case goes to the **chosen teacher** with the AI analysis (other teachers cannot see it). The teacher reads it and makes the
   **final decision** (*Approved* / *Rejected*) with **remarks**. The AI only suggests; the human decides.
5. The student sees the decision and remarks on their dashboard.
6. The **admin** sees totals (all / pending / solved), pending and solved cases per teacher,
   creates **teacher accounts** (teachers cannot register themselves), and adds rules and ethics.

### Where the "Ethics, Judgment, Responsibility" title fits
| Idea | In the app |
|---|---|
| Ethics | Cases are checked against written ethics principles; AI explains its reasons |
| Judgment | AI only *suggests*; the teacher makes the final decision |
| Responsibility | Every decision stores which teacher made it and when |

---

## 2. Scope

**Included:** 3 roles, register/login, submit case + evidence, AI analysis, teacher decision,
admin dashboard, admin creates teachers, admin manages rules and ethics.

**Not included (keep it simple):** appeals, emails, notifications, password reset, real ML, chat.

---

## 3. Final folder structure (do not add more files without asking)

```
uniresolve-simple/
├── CLAUDE.md
├── BUILD.md
├── README.md
├── setup.bat                   (added) first-time install, double-click
├── run.bat                     (added) starts backend + frontend, opens browser
├── theme/                      theme reference images (was "design/")
├── docs/
│   ├── PROJECT_DOCS.md         requirements, use cases, ER diagram, viva notes
│   └── screenshots/            (added) screenshots of every page
├── backend/
│   ├── requirements.txt
│   ├── database.py             SQLite connection
│   ├── models.py               5 tables
│   ├── schemas.py              request/response shapes (Pydantic)
│   ├── auth.py                 password hashing + simple token login
│   ├── ai_engine.py            the "AI" (rule + keyword matcher)
│   ├── seed.py                 creates tables, admin, demo users, rules, ethics
│   ├── main.py                 all API routes
│   ├── test_ai_engine.py       (added) the 3 unit tests for the AI
│   ├── test_privacy.py         (added) 5 API tests: choosing a teacher + privacy rules
│   └── uploads/                evidence files
└── frontend/
    ├── package.json
    ├── vite.config.js          (added) needed by Vite for React
    ├── index.html
    └── src/
        ├── main.jsx
        ├── App.jsx             routes
        ├── api.js              fetch helper
        ├── theme.css           colors, buttons, cards (THE THEME)
        ├── components/
        │   ├── Navbar.jsx
        │   ├── StatCard.jsx
        │   ├── StatusBadge.jsx
        │   └── CaseCard.jsx
        └── pages/
            ├── Landing.jsx
            ├── Login.jsx
            ├── Register.jsx
            ├── StudentDashboard.jsx
            ├── NewCase.jsx
            ├── TeacherDashboard.jsx
            ├── ReviewCase.jsx
            └── AdminDashboard.jsx
```

---

## 4. Database (5 tables)

| Table | Columns |
|---|---|
| **users** | id, full_name, email (unique), password_hash, role (`student`/`teacher`/`admin`), department, roll_no (nullable), token (nullable), created_at |
| **university_rules** | id, code (e.g. `UR-002`), title, description, category, keywords (comma text, e.g. `marks,mid,recheck,uploaded`) |
| **ethics_principles** | id, title, description, keywords (comma text) |
| **cases** | id, student_id → users, category, title, description, evidence_file (nullable), assigned_teacher_id → users (added: the teacher the student chose), status (`Pending` / `Decided`), decision (`Approved` / `Rejected` / null), teacher_remarks, decided_by → users (nullable), created_at, decided_at |
| **ai_analyses** | id, case_id → cases (one-to-one), matched_rules (text), matched_ethics (text), evidence_ok (bool), suggestion, reasons (text), created_at |

Relationships: one student → many cases; one case → one AI analysis; one teacher → many decided cases.

Categories (fixed list): `Marks`, `Attendance`, `Examination`, `Fee`, `Other`.

---

## 5. The "AI" (ai_engine.py) — keep it explainable

```
analyze_case(case, rules, ethics) -> result
1. text = (title + description).lower()
2. matched_rules  = rules where rule.category == case.category
                    AND at least one rule keyword is in text
3. matched_ethics = ethics where at least one keyword is in text
                    (always include "Fairness")
4. evidence_ok    = case.evidence_file is not empty
5. suggestion:
     matched_rules and evidence_ok      -> "Looks valid"
     matched_rules and not evidence_ok  -> "Not enough evidence"
     no matched_rules                   -> "Needs review"
6. reasons = list of plain sentences, e.g.
     "Matches rule UR-001 Marks recheck (words: marks, mid)"
     "Evidence file uploaded"
```
Show a note on every AI result: *"AI suggestion only. The teacher makes the final decision."*
Write 3 small unit tests for this function.

---

## 6. API routes (main.py)

| Method | Path | Who | Purpose |
|---|---|---|---|
| POST | `/register` | public | student registers |
| POST | `/login` | public | returns token + user |
| POST | `/logout` | logged in | clears token |
| GET | `/me` | logged in | current user |
| GET | `/teachers` | student | (added) teacher id + full name only, for the "Send to teacher" dropdown |
| POST | `/cases` | student | create case (form-data + file + `assigned_teacher_id`, must be a teacher), runs AI automatically |
| GET | `/cases/my` | student | own cases with AI result + decision |
| GET | `/cases` | teacher, admin | teacher: only cases sent to them; admin: all. Filter `?status=Pending` |
| GET | `/cases/{id}` | owner, assigned teacher, admin | case + AI analysis (other teachers: 403) |
| POST | `/cases/{id}/decision` | assigned teacher | Approved/Rejected + remarks (remarks required; other teachers: 403) |
| GET | `/evidence/{case_id}` | owner, assigned teacher, admin | download evidence file (other teachers: 403) |
| GET | `/admin/stats` | admin | totals + pending and solved per teacher |
| POST | `/admin/teachers` | admin | create teacher account |
| GET | `/admin/teachers` | admin | list teachers |
| GET/POST/DELETE | `/rules`, `/rules/{id}` | admin (GET: all) | manage rules |
| GET/POST/DELETE | `/ethics`, `/ethics/{id}` | admin (GET: all) | manage ethics |

**Simple login (auth.py):** on login, create a random token with `secrets.token_hex(16)`, save it
in `users.token`, return it. Frontend stores it in `localStorage` and sends header
`Authorization: Bearer <token>`. A function `get_current_user` finds the user by token.
`require_role(user, "teacher")` returns 403 if the role is wrong. Passwords hashed with `bcrypt`.

---

## 7. Theme (from `design/theme-ref-1.webp` and `design/theme-ref-2.jpg`)

Dark, premium "green glow" SaaS look. Near-black background, soft emerald glows, thin borders,
big clean headings, lime pill buttons.

```css
:root {
  --bg:            #050807;   /* page background, near black */
  --bg-2:          #0A110D;   /* sections */
  --card:          #0E1712;   /* cards */
  --card-hover:    #13201A;
  --border:        rgba(70, 200, 130, 0.14);
  --border-strong: rgba(70, 200, 130, 0.35);
  --green:         #1ED67A;   /* main accent */
  --green-dark:    #0E7A47;
  --lime:          #C9F36B;   /* primary button (Contact Sales style) */
  --text:          #F2F5F3;
  --muted:         #93A39A;
  --danger:        #FF6B6B;
  --warning:       #F5C451;
  --radius:        14px;
  --radius-pill:   999px;
  --glow: radial-gradient(60% 60% at 50% 0%, rgba(30,214,122,0.35) 0%, rgba(5,8,7,0) 70%);
  --font: "Inter", system-ui, sans-serif;   /* load Inter from Google Fonts */
}
```

Rules:
- **Page background:** `--bg` with a faint grid (1px lines, ~4% opacity, 48px squares) and a green
  radial glow (`--glow`) behind the top of each page.
- **Headings:** white, font-weight 500, tight letter-spacing (-0.02em). Hero heading 48–56px.
  One key word highlighted in `--green` (like "**power** systems" in ref-1).
- **Primary button:** `--lime` background, black text, pill shape, small padding.
- **Secondary button:** transparent, `--border-strong` border, white text, pill shape.
- **Cards:** `--card`, 1px `--border`, `--radius`, hover → `--card-hover` and `--border-strong`.
  Feature cards may have a green gradient top (like "More than just a security service" in ref-2).
- **Navbar:** dark, logo left ("UniResolve **AI**" with "AI" in green), links center, lime button right.
- **Inputs:** `--bg-2` background, `--border`, white text, green focus ring.
- **Status badges (pill):** Pending = `--warning`, Approved = `--green`, Rejected = `--danger`,
  AI suggestion = outlined green.
- **AI analysis box:** card with a green left border, small "AI" chip, list of reasons, and the
  note "AI suggestion only. The teacher makes the final decision."
- **Stat cards (admin):** big number in white, label in `--muted`, small green glow in the corner.
- Responsive: works on mobile (cards stack in one column below 768px).

### Pages
- **Landing:** hero "Resolve university complaints **fairly** with AI support", subtitle, buttons
  *Get Started* (lime) and *Login* (outline). Below: 3 cards — *Submit a case*, *AI checks rules & ethics*,
  *Teacher decides*. Then a "How it works" 4-step row.
- **Login / Register:** centered glass card on glow background.
- **Student dashboard:** stats (My cases / Pending / Approved / Rejected), "New case" button, list of CaseCards.
  Clicking a case shows AI analysis + teacher decision.
- **New case:** form ("Send to teacher" select (required), category select, title, description, file upload). After submit, show the AI result.
- **Teacher dashboard:** tabs *Pending* / *Decided*, list of CaseCards (only cases sent to this teacher).
- **Review case:** left = student's case + evidence link; right = AI analysis box; bottom = decision form
  (Approve / Reject + remarks required).
- **Admin dashboard:** stat cards (Total, Pending, Solved, Students, Teachers), table "Cases per teacher" (Pending, Solved),
  all cases table (with an "Assigned to" column), "Create teacher" form, Rules and Ethics lists with add/delete.

---

## 8. Phases

Each phase ends with: **run it → show it works → explain simply → 2-3 viva questions with answers → STOP.**

### Phase 0 — Documents (Software Engineering part)
Create `docs/PROJECT_DOCS.md` with:
- Problem statement and objectives
- Functional requirements (FR-1, FR-2 …) and 4–5 non-functional requirements
- Actors and use cases (list + a Mermaid use-case-style diagram)
- ER diagram (Mermaid `erDiagram`) of the 5 tables
- Case status flow (Mermaid state diagram: Submitted → AI Analyzed → Pending → Decided)
- Chosen process model (Incremental — each phase is one increment) and why

✅ Done when: the document is complete and easy to read.

### Phase 1 — Backend setup and database
`requirements.txt` (fastapi, uvicorn, sqlalchemy, bcrypt, python-multipart, pytest, httpx),
`database.py`, `models.py` (5 tables), `seed.py` that creates tables and adds:
- **1 admin, 2 teachers, 2 students** (changed by the student): admin `admin@uni.edu` / `Admin@123`,
  teachers `drasifali@uni.edu` / `Drasifali@123` and `sirhassanhashim@uni.edu` / `Sirhassanhashim@123`,
  students `karankumar@uni.edu` / `Karankumar@123` and `zaheerali@uni.edu` / `Zaheerali@123`
- 5 rules (Marks recheck, Attendance dispute, Exam paper error, Fee issue, General complaint) with keywords
- 5 ethics (Fairness, Honesty, Privacy, Accountability, Transparency) with keywords
`main.py` with only `GET /` returning `{"status": "running"}`.

✅ Done when: `python seed.py` works and http://127.0.0.1:8000/docs opens.

### Phase 2 — Login and accounts
`auth.py`, `schemas.py`, routes `/register`, `/login`, `/logout`, `/me`, `/admin/teachers` (POST/GET).
Students can register; teachers are created only by admin.

✅ Done when: in `/docs` you can register a student, log in, and call `/me` with the token.

### Phase 3 — Cases and the AI
`ai_engine.py` + 3 unit tests. Routes `/cases` (POST with file), `/cases/my`, `/cases`, `/cases/{id}`,
`/evidence/{case_id}`. Creating a case saves the file in `uploads/` and runs `analyze_case` automatically.

✅ Done when: a student creates a *Marks* case with a file and gets back "Looks valid" with reasons. Tests pass.

### Phase 4 — Teacher decision and admin APIs
`/cases/{id}/decision` (teacher only, remarks required, stores `decided_by` and `decided_at`, status → Decided),
`/admin/stats`, rules and ethics routes.

✅ Done when: full flow works in `/docs`: student submits → teacher decides → student sees decision → admin stats update.

### Phase 5 — Frontend setup and theme
Create Vite React app, `theme.css` exactly from section 7, `api.js`, `App.jsx` routes,
`Navbar`, `Landing`, `Login`, `Register`. Redirect after login by role. Compare with images in `design/`.

✅ Done when: landing page looks like the reference style, and login sends each role to the right dashboard.

### Phase 6 — Student pages
`StudentDashboard`, `NewCase`, `CaseCard`, `StatusBadge`, `StatCard`.

✅ Done when: a student can submit a case with evidence and see the AI result and later the decision.

### Phase 7 — Teacher pages
`TeacherDashboard`, `ReviewCase`.

✅ Done when: the teacher can open a pending case, read the AI analysis, open the evidence, and approve/reject with remarks.

### Phase 8 — Admin page
`AdminDashboard` with stats, solved-per-teacher table, all cases, create teacher, rules and ethics.
The rule and ethics forms show the hint (added by the student):
*"Keywords: single words separated by commas, e.g. marks,mid,recheck"*
(the AI matches whole words only).

✅ Done when: the admin sees correct numbers and can add a teacher, a rule and an ethics principle.

### Phase 9 — Polish, test, document
- Test the full demo (section 9) and fix bugs
- Mobile check, empty states ("No cases yet"), loading and error messages
- `README.md`: how to install and run (Windows), demo accounts, screenshots list
- Add "Viva notes" to `docs/PROJECT_DOCS.md`: 15 likely questions with short answers

✅ Done when: a fresh install works by following only the README.

---

## 9. Demo script (3 minutes)

1. Student logs in → New case → sends it to *Dr Asif Ali*, *Marks*, "Mid marks uploaded wrong", uploads result screenshot.
2. AI result appears: matches *UR-001 Marks recheck*, Fairness + Honesty, evidence OK → **Looks valid**.
3. Teacher logs in → opens the case → reads AI analysis → **Approved**, remarks "Marks corrected to 18".
4. Student sees **Approved** + remarks.
5. Admin logs in → totals updated, Dr Asif Ali shows 0 pending / 1 solved, "Assigned to" column → admin creates a new teacher.

---

## 10. How to start in Claude Code

Put this folder on your computer (with `CLAUDE.md`, `BUILD.md`, `design/`), open a terminal in it and run `claude`. Then type:

```
Read CLAUDE.md and BUILD.md, and look at the images in design/.
Do Phase 0 only. Then explain it to me simply and stop.
```

After checking each phase, type: `next phase`

If something breaks, type: `It shows this error: <paste error>. Fix it and explain the cause simply.`
