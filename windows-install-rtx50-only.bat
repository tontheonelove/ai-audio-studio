@echo off
chcp 65001 >nul
setlocal
title AI Studio - Installer (RTX 50 Series)
cd /d "%~dp0"

echo.
echo ============================================================
echo    AI Studio  -  ติดตั้งสำหรับ RTX 50 Series
echo ============================================================
echo.
echo  !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
echo  !  ไฟล์นี้สำหรับ  "RTX 50 Series"  เท่านั้น!           !
echo  !  (RTX 5050 / 5060 / 5070 / 5080 / 5090 ฯลฯ)          !
echo  !                                                      !
echo  !  ถ้าคุณใช้ GPU อื่น (GTX 1060 / RTX 3060 / 4070 ฯลฯ) !
echo  !  ให้ใช้  windows-install.bat  แทน!                  !
echo  !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
echo.
echo  กดปุ่มใดก็ได้เพื่อยืนยันว่าคุณใช้ RTX 50 Series
echo  (หรือกด Ctrl+C เพื่อยกเลิก ถ้าใช้ GPU รุ่นอื่น)
pause

REM ---- [1] ตรวจ Python ----
set "PYTHON_CMD="
py -3.10 -c "import sys; raise SystemExit(0 if sys.version_info[:2] == (3, 10) else 1)" >nul 2>&1
if not errorlevel 1 set "PYTHON_CMD=py -3.10"
if not defined PYTHON_CMD (
    py -3.11 -c "import sys; raise SystemExit(0 if sys.version_info[:2] == (3, 11) else 1)" >nul 2>&1
    if not errorlevel 1 set "PYTHON_CMD=py -3.11"
)
if not defined PYTHON_CMD (
    py -3.12 -c "import sys; raise SystemExit(0 if sys.version_info[:2] == (3, 12) else 1)" >nul 2>&1
    if not errorlevel 1 set "PYTHON_CMD=py -3.12"
)
if not defined PYTHON_CMD (
    python -c "import sys; raise SystemExit(0 if sys.version_info[:2] in ((3, 10), (3, 11), (3, 12)) else 1)" >nul 2>&1
    if not errorlevel 1 set "PYTHON_CMD=python"
)
if not defined PYTHON_CMD goto :nopython
echo [OK] พบ Python:
%PYTHON_CMD% --version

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
    %PYTHON_CMD% -m venv "%~dp0backend\venv"
    if errorlevel 1 goto :error
    echo [OK] สร้าง venv เสร็จ
) else (
    echo [OK] พบ venv เดิมอยู่แล้ว ข้ามการสร้าง
)

REM ---- [5] ตรวจ venv + upgrade pip ----
set "VENV_PYTHON=%~dp0backend\venv\Scripts\python.exe"
if not exist "%VENV_PYTHON%" goto :badvenv
"%VENV_PYTHON%" -c "import sys; version = sys.version_info[:2]; ok = version in ((3, 10), (3, 11), (3, 12)); print('[OK]' if ok else '[ERROR]', 'Python venv:', sys.version.split()[0]); raise SystemExit(0 if ok else 1)"
if errorlevel 1 goto :badvenv
"%VENV_PYTHON%" -m pip install --upgrade pip
if errorlevel 1 goto :error

REM ---- [6] ลง PyTorch CUDA 12.8 (สำหรับ RTX 50 / Blackwell - รองรับ sm_120) ----
echo.
echo [INFO] ใช้ PyTorch CUDA 12.8 สำหรับ RTX 50 Series (Blackwell sm_120)
echo [..] กำลังติดตั้ง PyTorch ... (ขั้นนี้อาจนาน ดึงไฟล์ ~2.5GB)
"%VENV_PYTHON%" -m pip install torch==2.11.0 torchvision==0.26.0 torchaudio==2.11.0 --index-url https://download.pytorch.org/whl/cu128
if errorlevel 1 goto :error
echo [OK] ลง PyTorch เสร็จ

REM ---- [7] ลง requirements.txt ----
echo.
echo [..] กำลังติดตั้ง Python packages ...
"%VENV_PYTHON%" -m pip install -r "%~dp0backend\requirements.txt"
if errorlevel 1 goto :error
echo [OK] ลง Python packages เสร็จ

REM ---- [8] ตรวจ GPU จริง ----
echo.
echo [..] ตรวจ GPU ...
"%VENV_PYTHON%" -c "import sys, torch; cuda_ok = torch.cuda.is_available(); gpu = torch.cuda.get_device_name(0) if cuda_ok else 'ไม่พบ CUDA'; rtx50_ok = cuda_ok and 'RTX 50' in gpu.upper(); print('[OK]' if rtx50_ok else '[ERROR]', 'CUDA:', cuda_ok, '| GPU:', gpu); raise SystemExit(0 if rtx50_ok else 1)"
if errorlevel 1 goto :gpuerror

REM ---- [9] ลง Frontend ----
echo.
echo [..] กำลังติดตั้ง Frontend (npm install) ... (ขั้นนี้อาจนาน)
if not exist "%~dp0frontend\package.json" goto :nofrontend
cd /d "%~dp0frontend"
call npm install
if errorlevel 1 goto :error
echo [OK] ลง Frontend เสร็จ

cd /d "%~dp0"
echo.
echo ============================================================
echo    ติดตั้งเสร็จสมบูรณ์! (RTX 50 Series)
echo    ขั้นตอนต่อไป: ดับเบิลคลิก  windows-start.bat  เพื่อเริ่มใช้งาน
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

:badvenv
echo.
echo [ERROR] venv เดิมเสียหรือไม่ได้ใช้ Python 3.10 - 3.12
echo         กรุณาลบโฟลเดอร์ backend\venv แล้วรันไฟล์นี้ใหม่
goto :end

:gpuerror
echo.
echo [ERROR] PyTorch ใช้ CUDA กับ RTX 50 Series ไม่ได้
echo         ตรวจ NVIDIA Driver และยืนยันว่าเลือก installer ตรงกับ GPU
goto :end

:nofrontend
echo.
echo [ERROR] ไม่พบ frontend\package.json
goto :end

:ffmpegerror
echo.
echo [ERROR] ดาวน์โหลดหรือตรวจสอบ FFmpeg ไม่สำเร็จ
echo         ตรวจการเชื่อมต่ออินเทอร์เน็ต แล้วรัน installer ใหม่
goto :end

:error
echo.
echo [ERROR] เกิดข้อผิดพลาดระหว่างติดตั้ง - ดูข้อความสีแดงด้านบน
echo         ถ้าติดเรื่อง torch/CUDA หรือเน็ต ดู README.md ส่วน Troubleshooting
goto :end

:end
echo.
pause
exit /b 1
