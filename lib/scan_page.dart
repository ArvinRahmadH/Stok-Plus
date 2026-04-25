import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanPage extends StatefulWidget {
  final Function(String code) onScan;

  const ScanPage({required this.onScan});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool isScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Scan Barcode")),
      body: MobileScanner(
        onDetect: (BarcodeCapture capture) {
          if (isScanned) return;

          final barcodes = capture.barcodes;

          if (barcodes.isNotEmpty) {
            final code = barcodes.first.rawValue;

            if (code != null) {
              isScanned = true;

              widget.onScan(code); // 🔥 KIRIM KE MAIN
              Navigator.pop(context);
            }
          }
        },
      ),
    );
  }
}