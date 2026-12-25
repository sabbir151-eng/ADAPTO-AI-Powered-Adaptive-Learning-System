@echo off
title ADAPTO Development Server
echo ===================================================
echo   Starting ADAPTO Full-Stack Environment
echo ===================================================
echo.

echo [1/2] Starting Backend (FastAPI) on port 8000...
:: Opens a new terminal window for the backend
start "ADAPTO Backend" cmd /k "cd backend && python -m uvicorn app.main:app --reload"

echo [2/2] Starting Frontend on port 3000...
:: Opens a new terminal window for the frontend
start "ADAPTO Frontend" cmd /k "cd frontend && node server.js"

echo.
echo ===================================================
echo  Services are booting up in separate windows!
echo.
echo  🎓 Student Portal: http://localhost:3000/pages/login.html
echo  👨‍🏫 Teacher Portal: http://localhost:3000/pages/teacher-login.html
echo  ⚙️  Backend Docs:   http://localhost:8000/docs
echo ===================================================
echo You can close this window now. The servers will keep running in the new windows.
pause
