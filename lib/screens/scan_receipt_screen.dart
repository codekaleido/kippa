import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../utils/receipt_ai_parser.dart';
import '../services/firestore_service.dart';

class ScanReceiptScreen extends StatefulWidget {
  const ScanReceiptScreen({super.key});

  @override
  State<ScanReceiptScreen> createState() => _ScanReceiptScreenState();
}

class _ScanReceiptScreenState extends State<ScanReceiptScreen> {

  File? imageFile;

  String extractedText = "";
  String detectedName = "";
  String detectedDate = "";
  String detectedAmount = "";

  bool isSaving = false;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  final FirestoreService _firestoreService = FirestoreService();
  final TextRecognizer textRecognizer = TextRecognizer();
  final ImagePicker picker = ImagePicker();

  DateTime? parsedDate;

  Future<void> pickImage() async {
    final XFile? image =
    await picker.pickImage(source: ImageSource.camera);

    if (image == null) return;

    imageFile = File(image.path);

    setState(() {});

    await processImage();
  }

  Future<void> processImage() async {

    if (imageFile == null) return;

    final inputImage = InputImage.fromFile(imageFile!);

    final RecognizedText recognizedText =
    await textRecognizer.processImage(inputImage);

    String text = recognizedText.text;

    var parsed = ReceiptAIParser.parse(text);

    setState(() {

      extractedText = text;

      detectedName = parsed["name"] ?? "";
      detectedDate = parsed["date"] ?? "";
      detectedAmount = parsed["amount"] ?? "";

      nameController.text = detectedName;
      dateController.text = detectedDate;
      amountController.text = detectedAmount;
    });
  }

  @override
  void dispose() {
    textRecognizer.close();
    nameController.dispose();
    dateController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> saveRecord() async {

    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {

      String? imageUrl;

      if (imageFile != null) {

        final storageRef = FirebaseStorage.instance
            .ref()
            .child("receipts/${DateTime.now().millisecondsSinceEpoch}.jpg");

        final uploadTask = await storageRef.putFile(imageFile!);

        imageUrl = await uploadTask.ref.getDownloadURL();
      }

      parsedDate = DateTime.tryParse(dateController.text);

      await _firestoreService.addRecord(
        title: nameController.text.trim(),
        details: "Amount: ${amountController.text}",
        dueDate: parsedDate,
        imageUrl: imageUrl,
      );

      if (mounted) {
        Navigator.pop(context);
      }

    } catch (e) {

      print("SAVE ERROR: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving record: $e"),
          ),
        );
      }

    } finally {

      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan Receipt"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              if (imageFile != null)
                Image.file(
                  imageFile!,
                  height: 200,
                  fit: BoxFit.cover,
                ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: pickImage,
                child: const Text("Take Receipt Photo"),
              ),

              const SizedBox(height: 20),

              const Text(
                "Detected Text",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(10),
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                ),
                child: SingleChildScrollView(
                  child: Text(extractedText),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Record Name",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: dateController,
                decoration: const InputDecoration(
                  labelText: "Due Date (YYYY-MM-DD)",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: "Amount",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: isSaving ? null : saveRecord,
                child: isSaving
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text("Save Record"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}