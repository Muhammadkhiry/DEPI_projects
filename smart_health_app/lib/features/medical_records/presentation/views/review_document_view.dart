import 'dart:io';

import 'package:flutter/material.dart';

import '../../data/services/ocr_service.dart';
import '../../data/services/record_parser.dart';
import '../../data/repositories/records_repository.dart';

class ReviewDocumentView extends StatefulWidget {
  final String imagePath;

  const ReviewDocumentView({super.key, required this.imagePath});

  @override
  State<ReviewDocumentView> createState() => _ReviewDocumentViewState();
}

class _ReviewDocumentViewState extends State<ReviewDocumentView> {
  final OcrService _ocrService = OcrService();
  final RecordParser _recordParser = RecordParser();
  final RecordsRepository _repository = RecordsRepository();
  late Future<String> _recognizedText;

  @override
  void initState() {
    super.initState();

    _recognizedText = _ocrService.recognizeText(widget.imagePath);
  }

  @override
  void dispose() {
    _ocrService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review Document')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: InteractiveViewer(
                child: Image.file(
                  File(widget.imagePath),
                  fit: BoxFit.contain,
                  width: double.infinity,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Recognized Text',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Expanded(
              flex: 1,
              child: FutureBuilder<String>(
                future: _recognizedText,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('OCR Error: ${snapshot.error}'));
                  }

                  if (snapshot.data == null || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text('No text found in this document.'),
                    );
                  }

                  final text = snapshot.data!;
                  final parsedData = _recordParser.parse(text);

                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(text),
                        const SizedBox(height: 16),
                        const Text(
                          'Extracted Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Category: ${parsedData['category']}'),
                        Text('Date: ${parsedData['date'] ?? 'Not found'}'),
                        Text('Doctor: ${parsedData['doctor'] ?? 'Not found'}'),
                        Text('Amount: ${parsedData['amount'] ?? 'Not found'}'),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final text = await _recognizedText;
                  final parsedData = _recordParser.parse(text);

                  try {
                    await _repository.uploadRecord(
                      filePath: widget.imagePath,
                      title: 'Medical Record',
                      category: parsedData['category'] as String,
                      doctorName: parsedData['doctor'] as String?,
                      recordDate: parsedData['date'] as String?,
                      amount: parsedData['amount'] as double?,
                    );

                    if (!context.mounted) return;

                    Navigator.pop(context);
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Could not save record: $e')),
                    );
                  }
                },
                child: const Text('Confirm Document'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
