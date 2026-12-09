import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

class PageThumbnail extends StatefulWidget {
  final Uint8List pdfBytes;
  final int pageIndex;
  final double width;
  final double height;

  const PageThumbnail({
    super.key,
    required this.pdfBytes,
    required this.pageIndex,
    this.width = 80,
    this.height = 110,
  });

  @override
  State<PageThumbnail> createState() => _PageThumbnailState();
}

class _PageThumbnailState extends State<PageThumbnail> {
  Uint8List? _png;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _render();
  }

  Future<void> _render() async {
    try {
      await for (final raster in Printing.raster(
        widget.pdfBytes,
        pages: [widget.pageIndex],
        dpi: 72,
      )) {
        if (!mounted) return;
        final png = await raster.toPng();
        setState(() {
          _png = png;
          _loading = false;
        });
        return;
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: _loading
            ? const ColoredBox(
                color: Color(0xFFE5E7EB),
                child: Center(
                  child: SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            : _png != null
                ? Image.memory(_png!, fit: BoxFit.cover)
                : const ColoredBox(
                    color: Color(0xFFE5E7EB),
                    child: Icon(Icons.picture_as_pdf_outlined, color: Colors.grey),
                  ),
      ),
    );
  }
}
