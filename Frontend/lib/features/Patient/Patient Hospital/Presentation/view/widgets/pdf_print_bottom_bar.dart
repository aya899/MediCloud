import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:medi_cloud_app/constant.dart';

class PdfPrintBottomBar extends StatelessWidget {
  final String pdfAssetPath;

  const PdfPrintBottomBar({
    super.key,
    required this.pdfAssetPath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [AppDecorations.bottomBarShadow], 
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () async {
            try {
              if (pdfAssetPath.startsWith('http')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Preparing document for printing...'),
                    duration: Duration(seconds: 2),
                  ),
                );

                final response = await http.get(Uri.parse(pdfAssetPath));
                if (response.statusCode == 200) {
                  await Printing.layoutPdf(
                    onLayout: (PdfPageFormat format) async => response.bodyBytes,
                    name: 'MediCloud_Document',
                  );
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to fetch document for printing')),
                    );
                  }
                }
              } else {
                final ByteData pdfData = await rootBundle.load(pdfAssetPath);
                await Printing.layoutPdf(
                  onLayout: (PdfPageFormat format) async => pdfData.buffer.asUint8List(),
                  name: 'MediCloud_Document',
                );
              }
            } catch (e) {
              debugPrint('Error printing PDF: $e');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('An error occurred while printing')),
                );
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Print',
            style: TextStyle(
              color: Colors.white, 
              fontSize: 16, 
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}