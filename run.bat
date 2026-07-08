@echo off
REM AI Ops Runbook Generator — Windows dev server
REM Requires: Bun (https://bun.sh) or npm

where bun >nul 2>&1
if %ERRORLEVEL%==0 (
    echo Starting dev server with Bun...
    bun install --frozen-lockfile
    bun dev
) else (
    echo Bun not found. Falling back to npm...
    npm install
    npx vite
)
