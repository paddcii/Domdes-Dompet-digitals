import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'row_grouper.dart';

/// OCR on-device (ML Kit). Potongan teks yang sejajar digabung per baris
/// (dengan koreksi foto miring) supaya nama item dan harganya tetap satu baris.
class OcrService {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<String> read(String imagePath) async {
    final result = await _recognizer.processImage(InputImage.fromFilePath(imagePath));
    final boxes = <OcrBox>[
      for (final block in result.blocks)
        for (final line in block.lines)
          OcrBox(
            line.text,
            line.boundingBox.left,
            line.boundingBox.top,
            line.boundingBox.right,
            line.boundingBox.bottom,
          ),
    ];
    return RowGrouper.toText(boxes);
  }

  void dispose() => _recognizer.close();
}
