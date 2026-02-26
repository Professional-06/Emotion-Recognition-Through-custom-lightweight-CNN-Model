# Facial Emotion Recognition through Custom Lightweight CNN Model

### **Batch 8 - CSE (Data Science)**
**Sri Venkateswara College of Engineering (Autonomous)**

## Overview
This Flutter project utilizes **TensorFlow Lite (TFLite)** to perform real-time facial emotion recognition directly on-device. By utilizing a custom lightweight CNN architecture, we ensure zero-latency inference and absolute biometric privacy.

## Team Members - Batch 8
* **M. Lasya** (22BFA32062)
* **Dudde Hithesh** (22BFA32022)
* **Gurram Praveen** (22BFA32038)
* **GollaPinni Prasanth** (22BFA32033)

**Project Guide:** Mr. S. Narasimhulu, M.Tech (Ph.D)

---

## Features
- **Real-time Detection:** 35ms average inference time per frame.
- **Edge AI:** Operates entirely offline; no facial data leaves the device.
- **Quantized Model:** Uses an optimized 8-bit integer TFLite model for mobile performance.
- **Asynchronous Processing:** Implements a Binary Semaphore (`isWorking` flag) to maintain a stable 30 FPS UI.

## Project Structure
- `lib/`: Contains the Flutter source code and camera logic.
- `assets/`: Contains the quantized `cameal.tflite` model and labels.
- `pubspec.yaml`: Project configuration and dependencies.

## Requirements
- Flutter SDK (Latest Version)
- Android SDK 21 (Lollipop) or higher
- ARMv8 Mobile Processor (64-bit)

## Installation & Setup
1. Open the project in **VS Code** or **Android Studio**.
2. Run `flutter pub get` in the terminal to fetch dependencies.
3. Enable **USB Debugging** on your Android device.
4. Run the project using `flutter run --release`.

## Methodology
The system captures video frames via the **Camera2 API**, resizes them to **48x48 pixels**, and converts them to **grayscale**. The processed tensor is fed into the **TFLite Interpreter**, which outputs the probability of 7 emotions: Happy, Sad, Angry, Surprise, Fear, Disgust, and Neutral.

## License
This project is developed as part of the academic curriculum at **Sri Venkateswara College of Engineering**.
