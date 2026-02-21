import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:tflite_v2/tflite_v2.dart';

class EmotionDetection extends StatefulWidget {
  const EmotionDetection({super.key});

  @override
  State<EmotionDetection> createState() => _EmotionDetectionState();
}

class _EmotionDetectionState extends State<EmotionDetection> {
  CameraController? cameraController;
  String output = 'Initializing...';
  bool isWorking = false;

  @override
  void initState() {
    super.initState();
    initAsync();
  }

  // Helper to load everything in order
  void initAsync() async {
    await loadModel();
    await loadCamera();
  }

  @override
  void dispose() {
    cameraController?.dispose();
    Tflite.close(); 
    super.dispose();
  }

  loadModel() async {
    try {
      String? res = await Tflite.loadModel(
        model: "assets/model.tflite",
        labels: "assets/labels.txt",
        numThreads: 1,
        isAsset: true,
        useGpuDelegate: false,
      );
      debugPrint("Model loaded: $res");
    } catch (e) {
      setState(() {
        output = "Model Error: $e";
      });
    }
  }

  loadCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    // Use cameras[1] for front camera, cameras[0] for back
    cameraController = CameraController(
        cameras.length > 1 ? cameras[1] : cameras[0], 
        ResolutionPreset.medium,
        imageFormatGroup: ImageFormatGroup.yuv420, 
        enableAudio: false
    );

    await cameraController!.initialize().then((value) {
      if (!mounted) return;
      setState(() {
        cameraController!.startImageStream((imageStream) {
          // Continuous Stream: only run if the AI isn't already busy
          if (!isWorking) {
            runModel(imageStream);
          }
        });
      });
    });
  }

  runModel(CameraImage cameraImage) async {
    isWorking = true; // Lock the gate

    try {
      var recognitions = await Tflite.runModelOnFrame(
        bytesList: cameraImage.planes.map((plane) => plane.bytes).toList(),
        imageHeight: cameraImage.height,
        imageWidth: cameraImage.width,
        imageMean: 127.5,
        imageStd: 127.5,
        rotation: 90, // Correct for Portrait mode
        numResults: 1,
        threshold: 0.1,
        asynch: true,
      );

      if (recognitions != null && recognitions.isNotEmpty) {
        if (mounted) {
          setState(() {
            // Clean up the label (removes the index number if present)
            String rawLabel = recognitions[0]['label'].toString();
            // This regex removes any numbers from the string
            output = rawLabel.replaceAll(RegExp(r'[0-9]'), '').trim().toUpperCase();
          });
        }
      }
    } catch (e) {
      debugPrint("Inference error: $e");
    } finally {
      isWorking = false; // Unlock the gate even if there's an error
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cameraController == null || !cameraController!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.deepOrange))
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('AI Emotion Detector', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.deepOrange,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              width: MediaQuery.of(context).size.width * 0.9,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.deepOrange, width: 4),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CameraPreview(cameraController!),
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 5))
              ]
            ),
            child: Text(
              output,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                  color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}