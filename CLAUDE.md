# CLAUDE.md — rules for this project

This is a **3rd semester Software Engineering semester project** by a student.
The student must be able to read, understand and explain EVERY line in a viva.
Simplicity is more important than features.

## Always
- Follow `BUILD.md` **one phase at a time**. Never start the next phase until the student says "next phase".
- At the end of each phase: run it, show that it works, then explain in simple English
  what you built, which files changed, and 2-3 viva questions the teacher may ask about it (with answers).
- Write short, readable code. Small functions. Clear names. A short comment above each function.
- Use the theme in `BUILD.md` section "Theme" and the reference images in the `theme/` folder.
- Keep the file list from `BUILD.md`. Ask before adding any new file, library or table.

## Never
- No JWT, Redux, Tailwind, TypeScript, Docker, ORMs other than SQLAlchemy, or UI libraries.
- No real machine learning / OpenAI API. The "AI" is a simple rule + keyword matcher (explained in BUILD.md).
- No appeals, audit logs, consent forms, fairness reports, ethics quizzes, policy builders,
  disclosure generators or "compass" modules. These were in the old version and made it too advanced.
- Do not copy code from the old `UniResolve-AI` project.
- Do not commit or share `.env` or the database file.

## Tech stack (fixed)
- Backend: Python 3.12+, FastAPI, SQLAlchemy, SQLite (file `backend/uniresolve.db`), bcrypt
- Frontend: React + Vite, react-router-dom, plain CSS with CSS variables
- Run: backend `uvicorn main:app --reload` (port 8000), frontend `npm run dev` (port 5173)

## Starting servers from Claude's bash tool (the venv is not active there)
- Backend:  `cd backend && ./venv/Scripts/python.exe -m uvicorn main:app --port 8000`
- Frontend: `cd frontend && npm.cmd run dev`  (or `npx.cmd vite`)
- When a background server ends with an error code, read its log before deciding it failed:
  stopping a server on purpose also ends it with an error code.
