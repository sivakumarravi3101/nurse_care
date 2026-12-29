import 'package:flutter/material.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/utils/core_utils.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfPreviewPage extends StatefulWidget {
  final String pdfUrl;
  final String title;

  const PdfPreviewPage({Key? key, required this.pdfUrl, required this.title})
    : super(key: key);

  @override
  State<PdfPreviewPage> createState() => _PdfPreviewPageState();
}

class _PdfPreviewPageState extends State<PdfPreviewPage> {
  bool isLoading = false;
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  @override
  Widget build(BuildContext context) {
    final url = widget.pdfUrl.toLowerCase();
    final isImage =
        url.contains('.png') || url.contains('.jpg') || url.contains('.jpeg');
    final isPdf = url.contains('.pdf');
    final isDocx = url.contains('.docx') || url.contains('.doc');
    if (isLoading) {
      return const Scaffold(
        body: Center(child: AppLoader(animation: Media.loader)),
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: isDocx ? SizedBox() : Icon(Icons.download),
            onPressed:
                isDocx
                    ? null
                    : () {
                      String ext = isImage ? '.png' : '.pdf';
                      downloadAndOpenPdf(
                        context,
                        widget.pdfUrl,
                        '${widget.title}$ext',
                      );
                    },
          ),
        ],
      ),
      body: Center(child: _buildPreview(isImage, isPdf, isDocx)),
    );
  }

  Widget _buildPreview(bool isImage, bool isPdf, bool isDocx) {
    setState(() {
      isLoading = true;
    });

    if (isImage) {
      setState(() {
        isLoading = false;
      });
      return Image.network(widget.pdfUrl);
    } else if (isPdf) {
      setState(() {
        isLoading = false;
      });
      return SfPdfViewer.network(widget.pdfUrl, key: _pdfViewerKey);
    } else if (isDocx) {
      setState(() {
        isLoading = false;
      });
      // DOCX Placeholder
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.description, size: 100, color: Colors.blue),
          const SizedBox(height: 20),
          const Text("Word Document (.docx)"),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => _handleDownload(context),
            child: const Text("Download & Open"),
          ),
        ],
      );
    } else {
      setState(() {
        isLoading = false;
      });
      return const Text("Unsupported file format");
    }
  }

  // Helper to get extension from URL
  String _getExtension(String url) {
    if (url.contains('.png')) return '.png';
    if (url.contains('.jpg') || url.contains('.jpeg')) return '.jpg';
    if (url.contains('.docx')) return '.docx';
    if (url.contains('.doc')) return '.doc';
    return '.pdf'; // Default
  }

  Future<void> _handleDownload(BuildContext context) async {
    String ext = _getExtension(widget.pdfUrl);
    // Sanitize title and add the correct extension
    String fullFileName = "${widget.title.replaceAll(' ', '_')}$ext";

    await downloadAndOpenPdf(context, widget.pdfUrl, fullFileName);
  }

  Future<void> downloadAndOpenPdf(
    BuildContext context,
    String url,
    String fileName, // Ensure this ends in .png if the URL is a png
  ) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/$fileName';
      final file = File(filePath);

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        await file.writeAsBytes(response.bodyBytes);

        // OpenFilex will now see .png and open the Gallery/Photo viewer
        // or see .pdf and open the PDF reader.
        final result = await OpenFilex.open(filePath);

        if (result.type != ResultType.done) {
          CoreUtils.showtoast(context, "Error: ${result.message}", Colors.red);
        }
      }
    } catch (e) {
      debugPrint("Download Error: $e");
    }
  }
}
