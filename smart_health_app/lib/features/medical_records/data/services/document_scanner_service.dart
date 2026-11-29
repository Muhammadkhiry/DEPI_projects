import 'package:image_picker/image_picker.dart';

class DocumentScannerService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> scanDocument() async {
    final image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    return image?.path;
  }
}
