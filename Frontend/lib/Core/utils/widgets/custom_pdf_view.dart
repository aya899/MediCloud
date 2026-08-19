import 'package:flutter/material.dart';

import 'package:medi_cloud_app/Core/utils/widgets/custome_inner_app_bar.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:medi_cloud_app/features/Patient/Patient Hospital/Presentation/view/widgets/pdf_print_bottom_bar.dart';

class CustomPdfView extends StatelessWidget {
  final String pdfUrl;
  final String title;

  const CustomPdfView({
    super.key,
    required this.pdfUrl,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: CustomInnerAppBar(title: title),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SfPdfViewer.network(
                pdfUrl,
                canShowScrollHead: false,
                canShowScrollStatus: false,
              ),
            ),
            PdfPrintBottomBar(pdfAssetPath: pdfUrl),
          ],
        ),
      ),
    );
  }
}
