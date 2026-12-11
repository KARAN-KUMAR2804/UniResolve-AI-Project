# UniResolve AI
**Ethics, Judgment, and Responsibility in AI-Supported Teaching and Research**

Students submit complaints (like wrong mid marks) and choose the teacher who should handle them.
A simple AI checks each complaint against university rules and ethics principles, and that teacher makes
the final decision. Each teacher sees only the cases sent to them.

*Software Engineering — 3rd semester project.* Full documents (requirements, use cases, ER diagram,
viva notes) are in [`docs/PROJECT_DOCS.md`](docs/PROJECT_DOCS.md).

![Landing page](docs/screenshots/01-landing.png)

---

## 1. What you need (install once)

| Program | Version | Download |
|---|---|---|
| Python | 3.12 or newer | https://www.python.org — tick **"Add python.exe to PATH"** during install |
| Node.js | 20 or newer (LTS) | https://nodejs.org |

Check in a new terminal: `python --version` and `node --version`.

## 2. Quick start (double-click)

1. Double-click **`setup.bat`** — only the first time. It installs everything and creates the database with demo accounts.
2. Double-click **`run.bat`** — every time. It starts the backend and the frontend in two windows and opens
   http://localhost:5173 in your browser.
3. To stop the app, close the two server windows.

## 3. Manual install and run (PowerShell)

Use this if you prefer typing the commands yourself. Open a terminal in the project folder.

**First time only**
```powershell
cd backend
python -m venv venv
venv\Scripts\python.exe -m pip install -r requirements.txt
venv\Scripts\python.exe seed.py
cd ..\frontend
npm install
```

**Every time — terminal 1 (backend, port 8000)**
```powershell
cd backend
venv\Scripts\python.exe -m uvicorn main:app --reload --port 8000
```

**Every time — terminal 2 (frontend, port 5173)**
```powershell
cd frontend
npm run dev
```

Open http://localhost:5173. The API documentation is at http://127.0.0.1:8000/docs.

## 4. Demo accounts

Created by `backend/seed.py`: **1 admin, 2 teachers, 2 students**.

| Role | Name | Email | Password |
|---|---|---|---|
| Admin | Admin | admin@uni.edu | Admin@123 |
| Teacher | Dr Asif Ali | drasifali@uni.edu | Drasifali@123 |
| Teacher | Sir Hassan Hashim | sirhassanhashim@uni.edu | Sirhassanhashim@123 |
| Student | Karan Kumar (SE-001) | karankumar@uni.edu | Karankumar@123 |
| Student | Zaheer Ali (SE-002) | zaheerali@uni.edu | Zaheerali@123 |

New students can register on the website. Teachers can only be created by the admin.

## 5. The 3-minute demo script

| Step | Who | What to do | What you should see |
|---|---|---|---|
| 1 | Student | Log in as `karankumar@uni.edu` → **+ New case** → **Send to teacher:** *Dr Asif Ali*, category *Marks*, title "Mid marks uploaded wrong", description "My mid marks were uploaded wrong. I got 12 but my paper shows 18.", upload a screenshot (PDF/PNG/JPG) → **Submit case** | The case is saved |
| 2 | AI | (automatic) | AI box: **Looks valid**, rule *UR-001 Marks recheck*, ethics *Fairness, Honesty*, "Evidence file uploaded", and the note *"AI suggestion only. The teacher makes the final decision."* |
| 3 | Teacher | Logout → log in as `drasifali@uni.edu` → click the case → **Open evidence file** → **✓ Approve**, remarks "Marks corrected to 18" → **Save decision** | "Decision saved", status **Approved** |
| 3b | Privacy | Logout → log in as `sirhassanhashim@uni.edu` (Sir Hassan Hashim) | **No** cases are shown: the case was sent to Dr Asif Ali, so only Dr Asif Ali can see and decide it |
| 4 | Student | Logout → log in as `karankumar@uni.edu` → click the case | "Sent to: Dr Asif Ali", **Approved**, the remarks, "By Dr Asif Ali on …" |
| 5 | Admin | Logout → log in as `admin@uni.edu` | Totals updated (1 case, 1 solved). **Cases per teacher:** Dr Asif Ali 0 pending, **1** solved. **All cases** shows *Assigned to: Dr Asif Ali*. Then fill **Create teacher account** → the new teacher appears, Teachers goes up by 1, and students can now choose them in the dropdown |

**Reset the demo** (start again with only the 5 demo users and no cases): close the two server windows,
delete `backend\uniresolve.db`, then double-click `run.bat` — it creates a fresh database automatically.

## 6. Run the tests

```powershell
cd backend
venv\Scripts\python.exe -m pytest -v
```
8 tests should pass:
- `test_ai_engine.py`: 3 unit tests for the AI (*Looks valid*, *Not enough evidence*, *Needs review* with whole-word matching).
- `test_privacy.py`: 5 API tests for choosing a teacher and the privacy rules (each teacher sees only their cases,
  another teacher gets 403). They use a **temporary database**, so your real `uniresolve.db` is not changed.

## 7. Project structure

```
UniResolve-AI/
├── setup.bat / run.bat     double-click install / start
├── docs/
│   ├── PROJECT_DOCS.md     requirements, use cases, ER diagram, viva notes
│   └── screenshots/        screenshots of every page
├── backend/                Python + FastAPI + SQLite
│   ├── main.py             all API routes
│   ├── models.py           5 tables (SQLAlchemy)
│   ├── schemas.py          request / response shapes (Pydantic)
│   ├── auth.py             bcrypt passwords, login tokens, role checks
│   ├── ai_engine.py        the "AI" (rule + keyword matcher)
│   ├── test_ai_engine.py   3 unit tests for the AI
│   ├── test_privacy.py     5 API tests for teacher choice + privacy
│   ├── database.py         SQLite connection
│   ├── seed.py             creates tables + demo data
│   └── uploads/            evidence files
└── frontend/               React + Vite
    └── src/
        ├── App.jsx         routes + role protection
        ├── api.js          fetch helper (sends the token)
        ├── theme.css       the dark green theme
        ├── components/     Navbar, StatCard, StatusBadge, CaseCard
        └── pages/          Landing, Login, Register, StudentDashboard, NewCase,
                            TeacherDashboard, ReviewCase, AdminDashboard
```

## 8. Screenshots

| | |
|---|---|
| Login ![](docs/screenshots/02-login.png) | Register ![](docs/screenshots/03-register.png) |
| Student dashboard ![](docs/screenshots/04-student-dashboard.png) | New case with AI result ![](docs/screenshots/05-new-case-ai-result.png) |
| Teacher dashboard ![](docs/screenshots/06-teacher-dashboard.png) | Review case ![](docs/screenshots/07-review-case.png) |
| Student sees the decision ![](docs/screenshots/08-student-decision.png) | Admin dashboard ![](docs/screenshots/09-admin-dashboard.png) |
| Mobile view ![](docs/screenshots/10-mobile-student.png) | New case form with "Send to teacher" ![](docs/screenshots/11-new-case-form.png) |

## 9. Problems and fixes

| Problem | Fix |
|---|---|
| "Cannot reach the server. Is the backend running?" | Start the backend (run.bat, or terminal 1 above). |
| `python` opens the Microsoft Store | Install Python from python.org with "Add python.exe to PATH" ticked, then open a new terminal. |
| "Port 8000 (or 5173) is already in use" | The app is already running in another window — close it first. |
| `npm` is not recognized | Install Node.js, then open a **new** terminal. |
| After resetting the database you are sent to the login page | Normal: old login tokens stop working after a reset. Just log in again. |
