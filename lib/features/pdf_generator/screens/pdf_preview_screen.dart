import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import '../../../theme/app_colors.dart';

class PdfPreviewScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final String pdfFileName;
  final Future<Uint8List> Function(PdfPageFormat) buildPdf;

  const PdfPreviewScreen({
    super.key, 
    required this.title,
    required this.subtitle,
    required this.pdfFileName,
    required this.buildPdf,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Vista Previa',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          // Barra informativa sutil
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
            color: AppColors.primaryContainer.withValues(alpha: 0.08),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: AppColors.primaryContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$title — $subtitle',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Vista previa del PDF
          Expanded(
            child: PdfPreview(
              build: buildPdf,
              canChangeOrientation: false,
              canChangePageFormat: false,
              canDebug: false,
              pdfFileName: pdfFileName,
              loadingWidget: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      color: AppColors.primaryContainer,
                      strokeWidth: 2,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Generando documento...',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
