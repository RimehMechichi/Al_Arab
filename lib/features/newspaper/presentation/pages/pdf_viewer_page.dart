import 'dart:io';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../domain/issue.dart';

class PdfViewerPage extends StatefulWidget {
  final Issue issue;
  final String? remotePdfUrl;

  const PdfViewerPage({super.key, required this.issue, this.remotePdfUrl});

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  final _viewerKey = GlobalKey<SfPdfViewerState>();
  String? _loadError;
  bool _working = false;

  bool get _hasLocalPdf => widget.issue.localPdfPath != null;

  Future<void> _sharePdf() async {
    if (_working) return;
    setState(() => _working = true);
    try {
      final box = context.findRenderObject() as RenderBox?;
      final origin = box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size;
      final params = _hasLocalPdf
          ? ShareParams(
              files: [XFile(widget.issue.localPdfPath!)],
              text: 'ØµØ­ÙŠÙØ© Ø§Ù„Ø¹Ø±Ø¨ - ${widget.issue.title}',
              sharePositionOrigin: origin,
            )
          : ShareParams(
              text:
                  'ØµØ­ÙŠÙØ© Ø§Ù„Ø¹Ø±Ø¨ - ${widget.issue.title}\n${widget.remotePdfUrl}',
              sharePositionOrigin: origin,
            );
      await SharePlus.instance.share(params);
    } catch (error) {
      _showMessage('ØªØ¹Ø°Ø±Øª Ù…Ø´Ø§Ø±ÙƒØ© Ø§Ù„Ø¹Ø¯Ø¯: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _printPdf() async {
    if (!_hasLocalPdf || _working) return;
    setState(() => _working = true);
    try {
      final bytes = await File(widget.issue.localPdfPath!).readAsBytes();
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: widget.issue.title,
      );
    } catch (error) {
      _showMessage('ØªØ¹Ø°Ø±Øª Ø·Ø¨Ø§Ø¹Ø© Ø§Ù„Ø¹Ø¯Ø¯: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _deletePdf() async {
    if (!_hasLocalPdf || _working) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ø­Ø°Ù Ø§Ù„Ø¹Ø¯Ø¯ Ø§Ù„Ù…Ø­ÙÙˆØ¸'),
        content: Text('Ù‡Ù„ ØªØ±ÙŠØ¯ Ø­Ø°Ù ${widget.issue.title} Ù…Ù† Ø§Ù„Ø¬Ù‡Ø§Ø²ØŸ'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Ø¥Ù„ØºØ§Ø¡'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Ø­Ø°Ù'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _working = true);
    try {
      final file = File(widget.issue.localPdfPath!);
      if (await file.exists()) await file.delete();
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      _showMessage('ØªØ¹Ø°Ø± Ø­Ø°Ù Ø§Ù„Ø¹Ø¯Ø¯: $error');
      if (mounted) setState(() => _working = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _retry() => setState(() => _loadError = null);

  @override
  Widget build(BuildContext context) {
    final localPath = widget.issue.localPdfPath;
    final remoteUrl = widget.remotePdfUrl;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.issue.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: _working ? null : _sharePdf,
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Ù…Ø´Ø§Ø±ÙƒØ© Ø§Ù„Ø¹Ø¯Ø¯',
          ),
          if (_hasLocalPdf)
            IconButton(
              onPressed: _working ? null : _printPdf,
              icon: const Icon(Icons.print_outlined),
              tooltip: 'Ø·Ø¨Ø§Ø¹Ø© Ø§Ù„Ø¹Ø¯Ø¯',
            ),
          if (_hasLocalPdf)
            IconButton(
              onPressed: _working ? null : _deletePdf,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Ø­Ø°Ù Ø§Ù„Ø¹Ø¯Ø¯ Ø§Ù„Ù…Ø­ÙÙˆØ¸',
            ),
        ],
      ),
      body: Stack(
        children: [
          if (_loadError != null)
            _PdfError(message: _loadError!, onRetry: _retry)
          else if (localPath != null)
            SfPdfViewer.file(
              File(localPath),
              key: _viewerKey,
              onDocumentLoadFailed: (details) =>
                  setState(() => _loadError = details.description),
              canShowScrollHead: true,
              canShowScrollStatus: true,
              enableDoubleTapZooming: true,
            )
          else if (remoteUrl != null)
            SfPdfViewer.network(
              remoteUrl,
              key: _viewerKey,
              onDocumentLoadFailed: (details) =>
                  setState(() => _loadError = details.description),
              canShowScrollHead: true,
              canShowScrollStatus: true,
              enableDoubleTapZooming: true,
            )
          else
            _PdfError(
              message: 'Ù„Ø§ ÙŠØªÙˆÙØ± Ù…Ù„Ù PDF Ù„Ù‡Ø°Ø§ Ø§Ù„Ø¹Ø¯Ø¯.',
              onRetry: () => Navigator.pop(context),
            ),
          if (_working)
            const ColoredBox(
              color: Color(0x33000000),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class _PdfError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _PdfError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.picture_as_pdf_outlined,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Ø¥Ø¹Ø§Ø¯Ø© Ø§Ù„Ù…Ø­Ø§ÙˆÙ„Ø©'),
          ),
        ],
      ),
    ),
  );
}
