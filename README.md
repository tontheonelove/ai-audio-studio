# 🎬 AI Audio Studio 3.4

> ชุดเครื่องมือ AI สำหรับงานเสียง **ครบ 4 ฟีเจอร์ในเว็บเดียว** — แปลงซับไทย • สร้างเสียงพูด • ถอดข้อความ • แยกเสียงร้อง/ดนตรี
>
> รันบน GPU ของคุณเอง • ติดตั้งง่ายด้วย double-click • สร้างด้วย ❤️ โดย **TonLikeIT**

![Python](https://img.shields.io/badge/Python-3.10--3.12-blue)
![Next.js](https://img.shields.io/badge/Next.js-15-black)
![FastAPI](https://img.shields.io/badge/FastAPI-0.115-009688)
![GPU](https://img.shields.io/badge/GPU-CUDA%2012.6-76B900)
![GPU](https://img.shields.io/badge/GPU-CUDA%2012.8-76B900)
![License](https://img.shields.io/badge/License-MIT-green)

--- 

### Update V3.4  27 - 7 - 26 🚀  (RUN  update.bat )
- AI TRANSLATOR ADD 13 language.✅
- ADD CHUNKING FOR OMNIVOICE SUPPORT LONG MSG.✅
- Fix BUG RTX 50 Series 🪛
- FIX BUG IMNIVOICE 🪛
- SUPPORT LINUX 🔥

| AI Translator New | CHUNKING |
|:---:|:---:|
| ![Translator](/docs/screenshorts/ai-translator.png) | ![CHUNKING](/docs/screenshorts/chunk.png) 

---

## ✨ ฟีเจอร์

### 🌐 AI Translator
แปลงเสียง/วิดีโอเป็น **ซับไตเติ้ลภาษาไทย** (.srt)
- ถอดความด้วย **Whisper** (รองรับ 99 ภาษา)
- แปลเป็นไทยอัตโนมัติด้วย Google Translate
- รองรับทั้งอัปโหลดไฟล์ และวางลิงก์ YouTube / MP3

### 🔊 Text-to-Speech (OmniVoice)
แปลงข้อความเป็น **เสียงพูด** (.wav) ด้วย [OmniVoice](https://huggingface.co/k2-fsa/OmniVoice) — รองรับ 600+ ภาษา
- **Auto** — ให้โมเดลเลือกเสียงให้อัตโนมัติ
- **Voice Design** — ออกแบบเสียงเอง (เพศ/วัย/ระดับเสียง/สำเนียง)
- **Voice Cloning** — เลียนแบบเสียงจากไฟล์ตัวอย่าง (3-10 วินาที)

### 🎙️ Speech-to-Text
ถอดเสียงเป็น **ข้อความต้นฉบับ** (ไม่แปล) ด้วย **Whisper**
- รองรับ 99 ภาษา + ตรวจจับภาษาอัตโนมัติ
- พร้อม **timestamps** → export เป็น `.txt` หรือ `.srt` ได้

### 🎵 Music Separator (UVR5)
**แยกเสียงร้อง/ดนตรี** ออกจากเพลง ด้วย [audio-separator](https://github.com/nomadkaraoke/python-audio-separator) (UVR5)
- **BS-Roformer** — แยก Vocal / Instrumental (แนะนำ, คุณภาพสูงสุด)
- **Demucs v4** — แยก 4 stems (Vocal / Drums / Bass / Other)
- **Demucs 6s** — แยก 6 stems (+ Guitar / Piano)
- รองรับทั้งอัปโหลดไฟล์ และวางลิงก์ YouTube

---

## 🖼️ ภาพตัวอย่าง

> 📸

| AI Translator | Text-to-Speech |
|:---:|:---:|
| ![Translator](/docs/screenshorts/a1.png) | ![TTS](/docs/screenshorts/a2.png) |
| **Speech-to-Text** | **Music Separator** |
| ![STT](/docs/screenshorts/a4.png) | ![Separator](/docs/screenshorts/a3.png) |

---

## 🛠️ เทคโนโลยี

| ส่วน | เทคโนโลยี |
|------|-----------|
| Frontend | Next.js 15, TypeScript, Tailwind CSS, shadcn/ui |
| Backend | FastAPI, Python |
| AI Models | Whisper (faster-whisper), OmniVoice, audio-separator (UVR5) |
| GPU | PyTorch + CUDA 12.6 / 12.8, ONNX Runtime GPU |
| อื่นๆ | yt-dlp (ดาวน์โหลด YouTube), FFmpeg, Google Translate |

---

## 💻 ความต้องการระบบ

| รายการ | ขั้นต่ำ | แนะนำ |
|--------|---------|-------|
| **GPU** | NVIDIA RTX 2000 series ขึ้นไป | RTX 3060 ขึ้นไป |
| **VRAM** | 8 GB | 12 GB ขึ้นไป |
| **RAM** | 16 GB | 32 GB |
| **พื้นที่ดิสก์** | 15 GB | 20 GB ขึ้นไป (สำหรับโมเดล AI) |
| **Python** | 3.10 - 3.12 | 3.11 |
| **Node.js** | Windows installer โหลดให้อัตโนมัติ | 24 LTS |
| **FFmpeg** | Windows installer โหลดให้อัตโนมัติ | FFmpeg Essentials |
| **OS** | Windows 10/11, Linux | Windows 11 |

> ⚠️ **หมายเหตุ:** GPU NVIDIA เก่ากว่า RTX 2000 จะช้ามาก / CPU-only จะช้ามากๆ — แนะนำใช้ GPU ที่รองรับ CUDA

---

## 🚀 การติดตั้ง (Windows)

## อ่านก่อนติดตั้ง (สำคัญ! เลือกไฟล์ให้ตรงกับ GPU ของคุณ)  !!!!

| GPU ของคุณ | ไฟล์ Install เลือกให้ตรง GPU คุณ |
|-----------|----------------------|
| **GPU ทั่วไป** เช่น (GTX 1060 / RTX 2060 / 3060 / 4070 / 4080 ฯลฯ) | `windows-install.bat` |
| **RTX 50 Series** เช่น (RTX 5050 / 5060 / 5070 / 5080 / 5090) | `windows-install-rtx50-only.bat` |

> ⚠️ **เลือกผิดไฟล์ได้ไหม?** → ถ้าเผลอรันผิดไฟล์ โปรแกรมจะติดตั้ง PyTorch ที่ไม่รองรับ GPU ของคุณ
> → จะเจอ error `no kernel image` ตอนใช้งาน → **แก้โดย:** ลบโฟลเดอร์ `backend\venv` ทิ้ง
> แล้วรันไฟล์ที่ "ถูก" ใหม่ → หาย! (ไม่เสียหายอะไร แค่เสียเวลาลงใหม่)

### ขั้นตอนที่ 1: ติดตั้งโปรแกรมที่ต้องมีก่อน
1. **Python 3.10-3.12** → [python.org](https://www.python.org/downloads/) → ⚠️ **ติ๊ก "Add Python to PATH"** ตอนติดตั้ง!
2. **Git** → [git-scm.com](https://git-scm.com/)

### ขั้นตอนที่ 2: โคลนโปรเจค
```bash
git clone https://github.com/tontheonelove/ai-audio-studio.git
cd subtitle-ai-dashboard
```

### ขั้นตอนที่ 3: FFmpeg
Windows installer จะดาวน์โหลด FFmpeg Essentials และตรวจ SHA-256 ให้อัตโนมัติเมื่อไม่พบ FFmpeg ในเครื่อง จากนั้นวาง `ffmpeg.exe` และ `ffprobe.exe` ไว้ใน `backend/` โดยไม่แก้ PATH ของระบบ

ตัว installer จะดาวน์โหลด Node.js 24 LTS แบบ portable พร้อมตรวจ SHA-256 ไว้ที่ `.runtime/node/` เช่นกัน หากไม่มี Node.js รุ่นที่รองรับในเครื่อง

### ขั้นตอนที่ 4: ติดตั้ง (double-click) เลือกให้ถูกต้อง
```
ดับเบิลคลิก  windows-install.bat (สำหรับ GPU ตั้งแต่ GTX ไปจนถึง RTX 40 Series)
ดับเบิลคลิก  windows-install-rtx50-only.bat  (สำหรับ GPU RTX 50Series เท่านั้น)
```
โปรแกรมจะติดตั้งให้ทั้งหมดอัตโนมัติ:
- สร้าง Python virtual environment
- ติดตั้ง PyTorch 
- ติดตั้ง Python packages + Frontend dependencies

> ⏳ ขั้นตอนนี้ใช้เวลาหลายนาที (ดาวน์โหลดไฟล์ ~3-5 GB) กรุณารอจนเสร็จ

### ขั้นตอนที่ 5: เริ่มใช้งาน (double-click)
```
ดับเบิลคลิก  windows-start.bat
```
เบราว์เซอร์จะเปิด `http://localhost:3000` อัตโนมัติ 🎉

---

### สำหรับ อัพเดตเท่านั้น (double-click)
```
ดับเบิลคลิก  update.bat
```

---

### 🐧 Linux
```bash
# ติดตั้งโปรแกรมพื้นฐาน (Debian/Ubuntu)
sudo apt install python3 python3-venv python3-pip ffmpeg git

# clone แล้วเข้าโฟลเดอร์
git clone https://github.com/tontheonelove/ai-audio-studio.git
cd subtitle-ai-dashboard

# ทำให้ script รันได้
chmod +x linux-*.sh

# ติดตั้ง (เลือกตาม GPU)
./linux-install.sh                 # GPU ทั่วไป
./linux-install-rtx50-only.sh      # RTX 50 Series

# เริ่มใช้งาน (Ctrl+C เพื่อปิด)
./linux-start.sh
```


---

## 📖 วิธีใช้งาน

> 💡 **สำคัญ:** แต่ละฟีเจอร์ใช้ GPU ร่วมกัน → หาก VRAM ไม่พอ ให้กดปุ่ม **🧹 Free GPU Memory** ก่อนสลับฟีเจอร์

### 🌐 AI Translator
1. เลือกเมนู **AI Translator**
2. อัปโหลดไฟล์เสียง/วิดีโอ หรือวางลิงก์ YouTube
3. เลือกภาษาต้นฉบับ (หรือ "ตรวจจับอัตโนมัติ")
4. กด **แปล** → ดาวน์โหลดซับไทย `.srt`

### 🔊 Text-to-Speech
1. เลือกเมนู **Text-to-Speech**
2. พิมพ์ข้อความ → เลือกโหมด (Auto / Design / Clone)
3. (โหมด Clone) อัปโหลดไฟล์เสียงอ้างอิง 3-10 วินาที
4. กด **สร้างเสียง** → ดาวน์โหลด `.wav`

### 🎙️ Speech-to-Text
1. เลือกเมนู **Speech-to-Text**
2. อัปโหลดไฟล์ หรือวางลิงก์
3. เลือกภาษา (หรือ "ตรวจจับอัตโนมัติ")
4. กด **ถอดความ** → คัดลอกข้อความ หรือดาวน์โหลด `.txt` / `.srt`

### 🎵 Music Separator
1. เลือกเมนู **Music Separator**
2. อัปโหลดเพลง หรือวางลิงก์ YouTube
3. เลือกโมเดล (BS-Roformer แนะนำ) + stem ที่ต้องการ + รูปแบบไฟล์
4. กด **แยกเสียง** → ดาวน์โหลด (ZIP ถ้าเลือกทุก stem)

---

## ⚠️ การแก้ปัญหา (Troubleshooting)

### ❌ `torch` / CUDA ใช้ไม่ได้
- ตรวจสอบว่าติดตั้ง **NVIDIA Driver** ล่าสุดแล้ว
- สำหรับ GTX และ RTX 20/30/40 Series ใช้ PyTorch CUDA 12.6 — หากผิดพลาด ให้รันใน `backend/venv`:
  ```bash
  pip install torch==2.6.0+cu126 torchaudio==2.6.0+cu126 torchvision==0.21.0+cu126 --index-url https://download.pytorch.org/whl/cu126
  ```
- สำหรับ RTX 50 Series ให้ลบ `backend\venv` แล้วรัน `windows-install-rtx50-only.bat` ใหม่ เพื่อให้ติดตั้ง PyTorch CUDA 12.8 ชุดที่ถูกต้อง

### ❌ ไม่พบ FFmpeg
- ตรวจการเชื่อมต่ออินเทอร์เน็ต แล้วรัน Windows installer ใหม่
- หรือดาวน์โหลด [FFmpeg Essentials](https://www.gyan.dev/ffmpeg/builds/) แล้ววาง `ffmpeg.exe` และ `ffprobe.exe` ในโฟลเดอร์ `backend/`

### ❌ ดาวน์โหลด Node.js ไม่ได้
- ตรวจการเชื่อมต่ออินเทอร์เน็ต แล้วรัน Windows installer ใหม่
- ตัว portable runtime จะอยู่ใน `.runtime/node/` และไม่แก้ Node.js ที่ติดตั้งระดับระบบ

### ❌ ดาวน์โหลดโมเดลช้า / ไม่ได้
- โมเดลจะดาวน์โหลดจาก **HuggingFace mirror** อัตโนมัติ (ตั้งค่าไว้แล้วในโปรแกรม)
- ครั้งแรกที่ใช้แต่ละฟีเจอร์จะดาวน์โหลดโมเดล → ต้องเชื่อมต่ออินเทอร์เน็ต
- โมเดลจะถูกแคชไว้ที่ `C:\Users\<คุณ>\.cache\huggingface\` → ครั้งต่อไปไม่ต้องโหลดใหม่

### ❌ `CUDA out of memory`
- กดปุ่ม **🧹 Free GPU Memory** ก่อนใช้ฟีเจอร์หนัก
- ใช้ฟีเจอร์ทีละตัว (อย่าเปิดค้างหลายฟีเจอร์พร้อมกัน)
- Music Separator: ใช้ **BS-Roformer** (กิน VRAM น้อยกว่า Demucs)

### ❌ เห็นไอคอน "N" มุมล่างซ้าย / WebSocket HMR failed
- เป็นเรื่องปกติของ **dev mode** (`start.bat`) → **ไม่กระทบการใช้งาน**
- หายไปเองเมื่อรัน **production** (`build.bat` + `start-prod.bat`)

### ❌ Python เปิด Microsoft Store แทนที่จะรัน
- ถอนการติดตั้ง Python จาก Microsoft Store แล้วติดตั้งจาก [python.org](https://www.python.org/downloads/) แทน

---

## 🙏 เครดิต

โปรเจคนี้สร้างขึ้นโดยใช้เครื่องมือและโมเดล open-source ชั้นนำ:

- [faster-whisper](https://github.com/SYSTRAN/faster-whisper) — Whisper inference เร็ว
- [OmniVoice](https://huggingface.co/k2-fsa/OmniVoice) (k2-fsa) — Text-to-Speech 600+ ภาษา
- [python-audio-separator](https://github.com/nomadkaraoke/python-audio-separator) / [UVR5-UI](https://github.com/Eddycrack864/UVR5-UI) — Music Source Separation
- [yt-dlp](https://github.com/yt-dlp/yt-dlp) — ดาวน์โหลด YouTube
- [FFmpeg](https://ffmpeg.org/) — ประมวลผลเสียง/วิดีโอ
- [Next.js](https://nextjs.org/), [FastAPI](https://fastapi.tiangolo.com/), [shadcn/ui](https://ui.shadcn.com/)

> ⚠️ **หมายเหตุเรื่อง License:** โมเดล AI แต่ละตัวมี license ของตัวเอง (เช่น OmniVoice, UVR5 models) → กรุณาตรวจสอบ license ของแต่ละโมเดลก่อนนำไปใช้เชิงพาณิชย์

---

## 📜 License

โปรเจคนี้เผยแพร่ภายใต้ [MIT License](LICENSE)

---

## 👤 ผู้พัฒนา

**TonLikeIT**
- GitHub: [@tontheonelove](https://github.com/tontheonelove)

> ⭐ ถ้าโปรเจคนี้มีประโยชน์ ฝากกด Star เป็นกำลังใจด้วยนะครับ!
