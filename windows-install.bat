@echo off
chcp 65001 >nul
setlocal
title AI Studio - Installer
cd /d "%~dp0"

echo.
echo ============================================================
echo    AI Studio  -  ติดตั้ง dependencies (ทำครั้งแรกครั้งเดียว)
echo ============================================================
echo.

REM ---- [1] ตรวจ Python ----
set PYTHON=
where python >nul 2>&1 && set PYTHON=python
if not defined PYTHON where py >nul 2>&1 && set PYTHON=py
if not defined PYTHON goto :nopython
echo [OK] พบ Python:
%PYTHON% --version

REM ---- [2] ตรวจ/ติดตั้ง Node.js ----
set "LOCAL_NODE_DIR=%~dp0.runtime\node"
if not exist "%LOCAL_NODE_DIR%\node.exe" goto :check_system_node
"%LOCAL_NODE_DIR%\node.exe" -e "const [major, minor] = process.versions.node.split('.').map(Number); const ok = major >= 24 || (major === 22 && minor >= 13); process.exit(ok ? 0 : 1)" >nul 2>&1
if errorlevel 1 goto :check_system_node
call "%LOCAL_NODE_DIR%\npm.cmd" --version >nul 2>&1
if errorlevel 1 goto :check_system_node
set "PATH=%LOCAL_NODE_DIR%;%PATH%"
goto :node_ready

:check_system_node
where node >nul 2>&1
if errorlevel 1 goto :download_node
node -e "const [major, minor] = process.versions.node.split('.').map(Number); const ok = major >= 24 || (major === 22 && minor >= 13); process.exit(ok ? 0 : 1)" >nul 2>&1
if errorlevel 1 goto :download_node
call npm --version >nul 2>&1
if not errorlevel 1 goto :node_ready

:download_node
echo.
echo [..] ไม่พบ Node.js รุ่นที่รองรับ - กำลังดาวน์โหลด Node.js 24 LTS (~40 MB) ...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0windows-install-node.ps1" -DestinationDirectory "%LOCAL_NODE_DIR%"
if errorlevel 1 goto :nodeerror
set "PATH=%LOCAL_NODE_DIR%;%PATH%"

:node_ready
node -e "const [major, minor] = process.versions.node.split('.').map(Number); const ok = major >= 24 || (major === 22 && minor >= 13); process.exit(ok ? 0 : 1)" >nul 2>&1
if errorlevel 1 goto :nodeerror
call npm --version >nul 2>&1
if errorlevel 1 goto :nodeerror
echo [OK] พบ Node.js:
node --version

REM ---- [3] ตรวจ/ติดตั้ง FFmpeg ----
set "FFMPEG_EXE="
if exist "%~dp0backend\ffmpeg.exe" (
    "%~dp0backend\ffmpeg.exe" -version >nul 2>&1
    if not errorlevel 1 set "FFMPEG_EXE=%~dp0backend\ffmpeg.exe"
)
if defined FFMPEG_EXE goto :ffmpeg_ready
where ffmpeg >nul 2>&1
if errorlevel 1 goto :download_ffmpeg
ffmpeg -version >nul 2>&1
if not errorlevel 1 set "FFMPEG_EXE=ffmpeg"
if defined FFMPEG_EXE goto :ffmpeg_ready

:download_ffmpeg
echo.
echo [..] ไม่พบ FFmpeg - กำลังดาวน์โหลด FFmpeg Essentials (~110 MB) ...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0windows-install-ffmpeg.ps1" -DestinationDirectory "%~dp0backend"
if errorlevel 1 goto :ffmpegerror
set "FFMPEG_EXE=%~dp0backend\ffmpeg.exe"

:ffmpeg_ready
"%FFMPEG_EXE%" -version >nul 2>&1
if errorlevel 1 goto :ffmpegerror
echo [OK] FFmpeg พร้อมใช้งาน

REM ---- [4] สร้าง venv (ถ้ายังไม่มี) ----
if not exist "%~dp0backend\venv\" (
    echo.
    echo [..] กำลังสร้าง Python virtual environment ...
    %PYTHON% -m venv "%~dp0backend\venv"
    if errorlevel 1 goto :error
    echo [OK] สร้าง venv เสร็จ
) else (
    echo [OK] พบ venv เดิมอยู่แล้ว ข้ามการสร้าง
)

REM ---- [5] activate venv + upgrade pip ----
call "%~dp0backend\venv\Scripts\activate.bat"
if errorlevel 1 goto :error
python -m pip install --upgrade pip >nul 2>&1

REM ---- [6] ลง PyTorch CUDA 12.6 "ก่อน" (สำคัญมาก - ต้องก่อน requirements) ----
echo.
echo [..] กำลังติดตั้ง PyTorch CUDA 12.6 ... (ขั้นนี้อาจนาน ดึงไฟล์ ~2.5GB)
pip install torch==2.6.0+cu126 torchaudio==2.6.0+cu126 torchvision==0.21.0+cu126 --index-url https://download.pytorch.org/whl/cu126
if errorlevel 1 goto :error
echo [OK] ลง PyTorch เสร็จ

REM ---- [7] ลง requirements.txt ----
echo.
echo [..] กำลังติดตั้ง Python packages ...
pip install -r "%~dp0backend\requirements.txt"
if errorlevel 1 goto :error
echo [OK] ลง Python packages เสร็จ

REM ---- [8] ตรวจ GPU จริง ----
echo.
echo [..] ตรวจ GPU ...
python -c "import torch; print('[OK] CUDA:', torch.cuda.is_available(), '| GPU:', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'CPU-only (เช็คไดรเวอร์ NVIDIA)')"

REM ---- [9] ลง Frontend ----
echo.
echo [..] กำลังติดตั้ง Frontend (npm install) ... (ขั้นนี้อาจนาน)
cd /d "%~dp0frontend"
call npm install
if errorlevel 1 goto :error
echo [OK] ลง Frontend เสร็จ

cd /d "%~dp0"
echo.
echo ============================================================
echo    ติดตั้งเสร็จสมบูรณ์!
echo    ขั้นตอนต่อไป: ดับเบิลคลิก  start.bat  เพื่อเริ่มใช้งาน
echo ============================================================
echo.
pause
exit /b 0

:nopython
echo.
echo [ERROR] ไม่พบ Python!
echo         กรุณาติดตั้ง Python 3.10 - 3.12 จาก https://www.python.org/downloads/
echo         และ "ติ๊ก Add Python to PATH" ตอนติดตั้ง (สำคัญมาก)
goto :end

:nodeerror
echo.
echo [ERROR] ดาวน์โหลดหรือตรวจสอบ Node.js/npm ไม่สำเร็จ
echo         ตรวจการเชื่อมต่ออินเทอร์เน็ต แล้วรัน installer ใหม่
goto :end

:error
echo.
echo [ERROR] เกิดข้อผิดพลาดระหว่างติดตั้ง - ดูข้อความสีแดงด้านบน
echo         ถ้าติดเรื่อง torch/CUDA หรือเน็ต ดู README.md ส่วน Troubleshooting
goto :end

:ffmpegerror
echo.
echo [ERROR] ดาวน์โหลดหรือตรวจสอบ FFmpeg ไม่สำเร็จ
echo         ตรวจการเชื่อมต่ออินเทอร์เน็ต แล้วรัน installer ใหม่
goto :end

:end
echo.
pause
exit /b 1
