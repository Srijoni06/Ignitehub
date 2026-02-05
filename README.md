🧠 AI Caregiver App

Non-Verbal Autism Regulation Support System

This app detects body movement patterns (not emotions) to understand a person’s regulation state and provide calming or engaging activities.

📦 PROJECT STRUCTURE
Ignitehub/
│
├── backend/     → Python AI + logic server
└── frontend/    → Flutter mobile app

🖥️ SYSTEM REQUIREMENTS

Install these on your laptop:

Tool	Version
Python	3.10+
Flutter SDK	Latest
Android Studio	Installed
VS Code	Installed
Git	Installed
⚙️ FRONTEND SETUP (Flutter App)
📍 Go to frontend folder
cd frontend

1️⃣ Install packages
flutter pub get

2️⃣ Connect Android phone to laptop

Enable Developer Options on phone

Turn ON USB Debugging

Connect phone with USB cable

Check connection:

flutter devices


You should see your phone listed.

3️⃣ Run the app
flutter run


App installs directly on your phone.

🎥 Frontend Dependencies Used
Purpose	Package
Camera	camera
Pose Detection	google_mlkit_pose_detection
Body Motion	sensors_plus
Text to Speech	flutter_tts
Avatar Animation	rive
🧠 BACKEND SETUP (Python AI)
📍 Go to backend folder
cd backend

1️⃣ Create virtual environment
python -m venv venv


Activate:

Windows:

venv\Scripts\activate


Mac/Linux:

source venv/bin/activate

2️⃣ Install backend packages
pip install fastapi uvicorn mediapipe opencv-python numpy

3️⃣ Run backend server
uvicorn app.main:app --reload


Server runs at:

http://127.0.0.1:8000

🔗 CONNECTING FRONTEND TO BACKEND

If backend runs on same laptop:

Find your laptop IP:

Windows:

ipconfig


Example: 192.168.1.8

In Flutter app, change API URL to:

http://192.168.1.8:8000

📱 HOW THE APP WORKS
Sensor	Purpose
Camera	Tracks hand/arm motion
Phone sensors	Detect body shaking/rocking
AI logic	Determines regulation state
Avatar	Provides calming interaction
🧩 STATES DETECTED
State	Meaning
shutdown	very low movement
regulated	rhythmic safe movement
activating	building energy
dysregulated	chaotic movement
🛠 TROUBLESHOOTING
Problem	Fix
Flutter not found	Restart terminal after install
Device not showing	Enable USB debugging
Camera crash	Give camera permission
Pose not detected	Ensure full body in frame
🚀 RUN EVERYTHING TOGETHER

Start backend server

Connect phone

Run Flutter app

Camera starts → motion detected → avatar reacts

📌 IMPORTANT

This system:
✔ Does not label emotions
✔ Learns regulation patterns
✔ Suggests calming activities

It is assistive tech, not medical diagnosis.
