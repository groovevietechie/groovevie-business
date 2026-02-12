import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ionicons/ionicons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:ui' as ui;
import 'package:groovevie_business/features/business/providers/business_provider.dart';

Color _hexToColor(String hex) {
  hex = hex.replaceAll('#', '');
  if (hex.length == 6) {
    hex = 'FF$hex';
  }
  return Color(int.parse(hex, radix: 16));
}

Color _getContrastingColor(Color color) {
  // Calculate luminance
  double luminance = (0.299 * color.red + 0.587 * color.green + 0.114 * color.blue) / 255;
  return luminance > 0.5 ? Colors.black : Colors.white;
}

// Custom painter for restaurant doodles
class RestaurantDoodlePainter extends CustomPainter {
  final Color doodleColor;

  RestaurantDoodlePainter(this.doodleColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = doodleColor.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = doodleColor.withOpacity(0.06)
      ..style = PaintingStyle.fill;

    // Fork (top left)
    _drawFork(canvas, Offset(size.width * 0.15, size.height * 0.12), 25, paint);

    // Knife (top right)
    _drawKnife(canvas, Offset(size.width * 0.82, size.height * 0.15), 30, paint);

    // Wine glass (bottom left)
    _drawWineGlass(canvas, Offset(size.width * 0.12, size.height * 0.75), 28, paint, fillPaint);

    // Pizza slice (top center-right)
    _drawPizzaSlice(canvas, Offset(size.width * 0.75, size.height * 0.08), 22, paint, fillPaint);

    // Coffee cup (bottom right)
    _drawCoffeeCup(canvas, Offset(size.width * 0.88, size.height * 0.78), 24, paint, fillPaint);

    // Plate (middle left)
    _drawPlate(canvas, Offset(size.width * 0.08, size.height * 0.45), 20, paint);

    // Chef hat (middle right)
    _drawChefHat(canvas, Offset(size.width * 0.9, size.height * 0.42), 26, paint, fillPaint);

    // Spoon (bottom center-left)
    _drawSpoon(canvas, Offset(size.width * 0.2, size.height * 0.85), 20, paint);

    // Burger (top center-left)
    _drawBurger(canvas, Offset(size.width * 0.25, size.height * 0.08), 26, paint, fillPaint);

    // Fries (middle bottom)
    _drawFries(canvas, Offset(size.width * 0.45, size.height * 0.82), 18, paint, fillPaint);

    // Ice cream cone (bottom center)
    _drawIceCreamCone(canvas, Offset(size.width * 0.6, size.height * 0.78), 22, paint, fillPaint);

    // Cocktail glass (top center)
    _drawCocktailGlass(canvas, Offset(size.width * 0.55, size.height * 0.12), 24, paint, fillPaint);
  }

  void _drawFork(Canvas canvas, Offset position, double size, Paint paint) {
    final path = Path();
    // Handle
    path.moveTo(position.dx, position.dy);
    path.lineTo(position.dx, position.dy + size * 0.7);
    
    // Prongs
    for (int i = 0; i < 4; i++) {
      final x = position.dx - size * 0.15 + (i * size * 0.1);
      path.moveTo(x, position.dy + size * 0.7);
      path.lineTo(x, position.dy + size);
    }
    canvas.drawPath(path, paint);
  }

  void _drawKnife(Canvas canvas, Offset position, double size, Paint paint) {
    final path = Path();
    // Handle
    path.moveTo(position.dx, position.dy + size * 0.4);
    path.lineTo(position.dx, position.dy + size);
    
    // Blade
    path.moveTo(position.dx, position.dy + size * 0.4);
    path.lineTo(position.dx - size * 0.1, position.dy);
    path.lineTo(position.dx + size * 0.1, position.dy);
    path.lineTo(position.dx, position.dy + size * 0.4);
    
    canvas.drawPath(path, paint);
  }

  void _drawWineGlass(Canvas canvas, Offset position, double size, Paint paint, Paint fillPaint) {
    final path = Path();
    // Cup
    path.moveTo(position.dx - size * 0.3, position.dy);
    path.quadraticBezierTo(position.dx, position.dy + size * 0.4, position.dx + size * 0.3, position.dy);
    
    // Stem
    path.moveTo(position.dx, position.dy + size * 0.4);
    path.lineTo(position.dx, position.dy + size * 0.7);
    
    // Base
    path.moveTo(position.dx - size * 0.25, position.dy + size * 0.7);
    path.lineTo(position.dx + size * 0.25, position.dy + size * 0.7);
    
    canvas.drawPath(path, paint);
  }

  void _drawPizzaSlice(Canvas canvas, Offset position, double size, Paint paint, Paint fillPaint) {
    final path = Path();
    path.moveTo(position.dx, position.dy + size);
    path.lineTo(position.dx - size * 0.4, position.dy);
    path.lineTo(position.dx + size * 0.4, position.dy);
    path.close();
    
    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, paint);
    
    // Pepperoni dots
    canvas.drawCircle(Offset(position.dx - size * 0.1, position.dy + size * 0.4), size * 0.08, paint);
    canvas.drawCircle(Offset(position.dx + size * 0.15, position.dy + size * 0.5), size * 0.08, paint);
  }

  void _drawCoffeeCup(Canvas canvas, Offset position, double size, Paint paint, Paint fillPaint) {
    final rect = Rect.fromLTWH(position.dx - size * 0.3, position.dy, size * 0.6, size * 0.5);
    canvas.drawRect(rect, fillPaint);
    canvas.drawRect(rect, paint);
    
    // Handle
    final handlePath = Path();
    handlePath.moveTo(position.dx + size * 0.3, position.dy + size * 0.1);
    handlePath.quadraticBezierTo(
      position.dx + size * 0.5, position.dy + size * 0.25,
      position.dx + size * 0.3, position.dy + size * 0.4
    );
    canvas.drawPath(handlePath, paint);
    
    // Steam
    for (int i = 0; i < 2; i++) {
      final x = position.dx - size * 0.1 + (i * size * 0.2);
      final steamPath = Path();
      steamPath.moveTo(x, position.dy);
      steamPath.quadraticBezierTo(x + size * 0.05, position.dy - size * 0.15, x, position.dy - size * 0.25);
      canvas.drawPath(steamPath, paint);
    }
  }

  void _drawPlate(Canvas canvas, Offset position, double size, Paint paint) {
    canvas.drawCircle(position, size, paint);
    canvas.drawCircle(position, size * 0.7, paint);
  }

  void _drawChefHat(Canvas canvas, Offset position, double size, Paint paint, Paint fillPaint) {
    final path = Path();
    // Top puff
    for (int i = 0; i < 3; i++) {
      final x = position.dx - size * 0.3 + (i * size * 0.3);
      canvas.drawCircle(Offset(x, position.dy - size * 0.2), size * 0.2, fillPaint);
      canvas.drawCircle(Offset(x, position.dy - size * 0.2), size * 0.2, paint);
    }
    
    // Base
    path.moveTo(position.dx - size * 0.4, position.dy);
    path.lineTo(position.dx - size * 0.3, position.dy + size * 0.3);
    path.lineTo(position.dx + size * 0.3, position.dy + size * 0.3);
    path.lineTo(position.dx + size * 0.4, position.dy);
    
    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, paint);
  }

  void _drawSpoon(Canvas canvas, Offset position, double size, Paint paint) {
    // Bowl
    canvas.drawOval(
      Rect.fromCenter(center: position, width: size * 0.4, height: size * 0.3),
      paint
    );

    // Handle
    final path = Path();
    path.moveTo(position.dx, position.dy + size * 0.15);
    path.lineTo(position.dx + size * 0.1, position.dy + size);
    canvas.drawPath(path, paint);
  }

  void _drawBurger(Canvas canvas, Offset position, double size, Paint paint, Paint fillPaint) {
    // Bun top
    canvas.drawOval(
      Rect.fromCenter(center: Offset(position.dx, position.dy - size * 0.2), width: size * 0.8, height: size * 0.3),
      fillPaint
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(position.dx, position.dy - size * 0.2), width: size * 0.8, height: size * 0.3),
      paint
    );

    // Patty
    canvas.drawRect(
      Rect.fromCenter(center: position, width: size * 0.7, height: size * 0.2),
      fillPaint
    );
    canvas.drawRect(
      Rect.fromCenter(center: position, width: size * 0.7, height: size * 0.2),
      paint
    );

    // Bun bottom
    canvas.drawOval(
      Rect.fromCenter(center: Offset(position.dx, position.dy + size * 0.2), width: size * 0.8, height: size * 0.3),
      fillPaint
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(position.dx, position.dy + size * 0.2), width: size * 0.8, height: size * 0.3),
      paint
    );

    // Lettuce
    final lettucePath = Path();
    lettucePath.moveTo(position.dx - size * 0.35, position.dy - size * 0.1);
    lettucePath.quadraticBezierTo(position.dx, position.dy - size * 0.25, position.dx + size * 0.35, position.dy - size * 0.1);
    canvas.drawPath(lettucePath, paint);
  }

  void _drawFries(Canvas canvas, Offset position, double size, Paint paint, Paint fillPaint) {
    // Container
    canvas.drawRect(
      Rect.fromCenter(center: position, width: size * 0.6, height: size * 0.8),
      fillPaint
    );
    canvas.drawRect(
      Rect.fromCenter(center: position, width: size * 0.6, height: size * 0.8),
      paint
    );

    // Fries
    for (int i = 0; i < 5; i++) {
      final x = position.dx - size * 0.2 + (i * size * 0.08);
      final y = position.dy - size * 0.3 + (i % 2) * size * 0.1;
      canvas.drawRect(
        Rect.fromLTWH(x, y, size * 0.06, size * 0.4),
        fillPaint
      );
      canvas.drawRect(
        Rect.fromLTWH(x, y, size * 0.06, size * 0.4),
        paint
      );
    }
  }

  void _drawIceCreamCone(Canvas canvas, Offset position, double size, Paint paint, Paint fillPaint) {
    // Cone
    final conePath = Path();
    conePath.moveTo(position.dx, position.dy + size * 0.5);
    conePath.lineTo(position.dx - size * 0.2, position.dy - size * 0.1);
    conePath.lineTo(position.dx + size * 0.2, position.dy - size * 0.1);
    conePath.close();
    canvas.drawPath(conePath, fillPaint);
    canvas.drawPath(conePath, paint);

    // Ice cream scoops
    canvas.drawCircle(Offset(position.dx, position.dy - size * 0.2), size * 0.15, fillPaint);
    canvas.drawCircle(Offset(position.dx, position.dy - size * 0.2), size * 0.15, paint);
    canvas.drawCircle(Offset(position.dx - size * 0.08, position.dy - size * 0.35), size * 0.12, fillPaint);
    canvas.drawCircle(Offset(position.dx - size * 0.08, position.dy - size * 0.35), size * 0.12, paint);
  }

  void _drawCocktailGlass(Canvas canvas, Offset position, double size, Paint paint, Paint fillPaint) {
    // Glass
    final glassPath = Path();
    glassPath.moveTo(position.dx - size * 0.15, position.dy);
    glassPath.lineTo(position.dx - size * 0.25, position.dy + size * 0.4);
    glassPath.lineTo(position.dx + size * 0.25, position.dy + size * 0.4);
    glassPath.lineTo(position.dx + size * 0.15, position.dy);
    glassPath.close();
    canvas.drawPath(glassPath, fillPaint);
    canvas.drawPath(glassPath, paint);
    

    // Stem
    final stemPath = Path();
    stemPath.moveTo(position.dx, position.dy + size * 0.4);
    stemPath.lineTo(position.dx, position.dy + size * 0.6);
    canvas.drawPath(stemPath, paint);

    // Base
    canvas.drawOval(
      Rect.fromCenter(center: Offset(position.dx, position.dy + size * 0.6), width: size * 0.3, height: size * 0.1),
      paint
    );

    // Liquid
    final liquidPath = Path();
    liquidPath.moveTo(position.dx - size * 0.12, position.dy + size * 0.05);
    liquidPath.lineTo(position.dx - size * 0.2, position.dy + size * 0.35);
    liquidPath.lineTo(position.dx + size * 0.2, position.dy + size * 0.35);
    liquidPath.lineTo(position.dx + size * 0.12, position.dy + size * 0.05);
    liquidPath.close();
    canvas.drawPath(liquidPath, fillPaint);
    canvas.drawPath(liquidPath, paint);
  }


  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class QRScreen extends ConsumerStatefulWidget {
  const QRScreen({super.key});

  @override
  ConsumerState<QRScreen> createState() => _QRScreenState();
}

class _QRScreenState extends ConsumerState<QRScreen> {
  final GlobalKey _qrKey = GlobalKey();
  bool _isExporting = false;

  String _getQRData(String slug) {
    // Web app URL: Direct link to business menu page
    return 'https://groovevie.com/b/$slug';
  }

  Future<Uint8List?> _captureQRImage() async {
    try {
      final boundary = _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error capturing QR: $e');
      return null;
    }
  }

  Future<void> _exportAsPNG(String businessName, String slug) async {
    setState(() => _isExporting = true);

    try {
      final qrImage = await _captureQRImage();
      if (qrImage == null) throw Exception('Failed to capture QR code');

      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/qr_${slug}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(qrImage);

      await Share.shareXFiles(
        [XFile(filePath)],
        subject: '$businessName - QR Code',
        text: 'Scan to view menu and order',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QR code shared successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportAsPDF(String businessName, String slug, String? address, String? phone, String themeColorHex) async {
    setState(() => _isExporting = true);

    try {
      final pdf = pw.Document();
      final qrData = _getQRData(slug);
      final pdfThemeColor = PdfColor.fromHex(themeColorHex);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) {
            return pw.Center(
              child: pw.Container(
                padding: const pw.EdgeInsets.all(40),
                decoration: pw.BoxDecoration(
                  color: pdfThemeColor,
                  border: pw.Border.all(color: pdfThemeColor, width: 2),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(16)),
                ),
                child: pw.Column(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Text(
                      businessName,
                      style: pw.TextStyle(
                        fontSize: 32,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 20),
                    pw.Text(
                      'Scan to View Menu & Order',
                      style: const pw.TextStyle(fontSize: 18, color: PdfColors.white),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 40),
                    pw.Container(
                      width: 300,
                      height: 300,
                      child: pw.BarcodeWidget(
                        data: qrData,
                        barcode: pw.Barcode.qrCode(),
                        drawText: false,
                      ),
                    ),
                    pw.SizedBox(height: 40),
                    if (address != null) ...[
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Text('📍 ', style: const pw.TextStyle(fontSize: 16, color: PdfColors.white)),
                          pw.Text(address, style: const pw.TextStyle(fontSize: 14, color: PdfColors.white)),
                        ],
                      ),
                      pw.SizedBox(height: 8),
                    ],
                    if (phone != null) ...[
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Text('📞 ', style: const pw.TextStyle(fontSize: 16, color: PdfColors.white)),
                          pw.Text(phone, style: const pw.TextStyle(fontSize: 14, color: PdfColors.white)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      );

      final directory = await getTemporaryDirectory();
      final filePath = '${directory.path}/qr_poster_${slug}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File(filePath);
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles(
        [XFile(filePath)],
        subject: '$businessName - QR Code Poster',
        text: 'QR code poster for printing',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF poster shared successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final businessState = ref.watch(businessProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code'),
      ),
      body: businessState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Ionicons.alert_circle, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error', style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
        data: (business) {
          if (business == null) {
            return const Center(child: Text('No business profile'));
          }

          final qrData = _getQRData(business.slug);
          final themeColor = _hexToColor(business.themeColorHex);
          final textColor = _getContrastingColor(themeColor);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // QR Poster Preview
                RepaintBoundary(
                  key: _qrKey,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: themeColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: themeColor, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Doodle background
                        Positioned.fill(
                          child: CustomPaint(
                            painter: RestaurantDoodlePainter(textColor),
                          ),
                        ),
                        // Content
                        Column(
                          children: [
                            // Business Logo Placeholder
                            if (business.logoUrl != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  business.logoUrl!,
                                  height: 80,
                                  width: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stack) =>
                                      const Icon(Ionicons.business, size: 80),
                                ),
                              )
                            else
                              Icon(Ionicons.business, size: 80, color: textColor.withOpacity(0.3)),
                            const SizedBox(height: 24),

                            // Business Name
                            Text(
                              business.name,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),

                            // Call to Action
                            Text(
                              'Scan to View Menu & Order',
                              style: TextStyle(
                                fontSize: 16,
                                color: textColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),

                            // QR Code
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: QrImageView(
                                data: qrData,
                                version: QrVersions.auto,
                                size: 250,
                                backgroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Business Info
                            if (business.address != null) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Ionicons.location, size: 16, color: textColor.withOpacity(0.8)),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      business.address!,
                                      style: TextStyle(fontSize: 14, color: textColor),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (business.phone != null) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Ionicons.call, size: 16, color: textColor.withOpacity(0.8)),
                                  const SizedBox(width: 8),
                                  Text(
                                    business.phone!,
                                    style: TextStyle(fontSize: 14, color: textColor),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // QR Link Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Ionicons.information_circle, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'QR Code Information',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Link: $qrData',
                        style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'This QR code links directly to your business menu. Customers can scan it to view your menu and place orders.',
                        style: TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Export Buttons
                const Text(
                  'Export Options',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: _isExporting
                      ? null
                      : () => _exportAsPDF(
                            business.name,
                            business.slug,
                            business.address,
                            business.phone,
                            business.themeColorHex,
                          ),
                  icon: _isExporting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Ionicons.document_text),
                  label: const Text('Export as PDF (for printing)'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: _isExporting
                      ? null
                      : () => _exportAsPNG(business.name, business.slug),
                  icon: const Icon(Ionicons.image),
                  label: const Text('Share as PNG'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
                const SizedBox(height: 24),

                // Tips
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Ionicons.bulb, size: 20, color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Tips',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '• Print the PDF poster and display it at your restaurant\n'
                        '• Place QR codes on tables, menus, or at the entrance\n'
                        '• Share the PNG on social media\n'
                        '• The QR code contains only your business link (no table info)',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}