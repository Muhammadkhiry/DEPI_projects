import 'package:flutter/material.dart';

import '../../data/services/document_scanner_service.dart';
import '../../data/services/ocr_service.dart';

class ScanDocumentView extends StatefulWidget {
  const ScanDocumentView({super.key});

  @override
  State<ScanDocumentView> createState() => _ScanDocumentViewState();
}

class _ScanDocumentViewState extends State<ScanDocumentView> {
  final DocumentScannerService _scanner = DocumentScannerService();
  final OcrService _ocr = OcrService();

  String? _imagePath;
  String _recognizedText = '';
  bool _isScanning = false;

  Future<void> _scan() async {
    setState(() {
      _isScanning = true;
      _recognizedText = '';
    });

    try {
      final path = await _scanner.scanDocument();

      if (path == null) {
        if (mounted) {
          setState(() => _isScanning = false);
        }
        return;
      }

      final text = await _ocr.recognizeText(path);

      if (!mounted) return;

      setState(() {
        _imagePath = path;
        _recognizedText = text;
        _isScanning = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _isScanning = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Scan failed: $e')));
    }
  }

  @override
  void dispose() {
    _ocr.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Document')),
      body: Center(
        child: _isScanning
            ? const CircularProgressIndicator()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: _scan,
                      child: const Text('Scan Document'),
                    ),
                    if (_imagePath != null) ...[
                      const SizedBox(height: 16),
                      const Text('Scanned image path:'),
                      Text(_imagePath!),
                      const SizedBox(height: 16),
                      const Text(
                        'Recognized Text:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _recognizedText.isEmpty
                            ? 'No text found.'
                            : _recognizedText,
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
