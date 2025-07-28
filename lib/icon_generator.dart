import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

class IconGenerator {
  static Future<void> generateAppIcon() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = const Size(1024, 1024);
    
    // 배경 그라데이션
    final gradient = RadialGradient(
      colors: [
        Colors.blue.shade400,
        Colors.blue.shade700,
      ],
    );
    
    final paint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    
    // 원형 배경
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2,
      paint,
    );
    
    // 압축 아이콘 그리기
    _drawCompressionIcon(canvas, size);
    
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.toInt(), size.height.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    
    if (byteData != null) {
      final file = File('assets/icon/app_icon.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      print('앱 아이콘이 생성되었습니다: ${file.path}');
    }
  }
  
  static void _drawCompressionIcon(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final iconSize = size.width * 0.6;
    
    // 큰 이미지 (왼쪽)
    final bigImageRect = Rect.fromCenter(
      center: Offset(center.dx - iconSize * 0.2, center.dy),
      width: iconSize * 0.3,
      height: iconSize * 0.25,
    );
    
    final bigImagePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(bigImageRect, const Radius.circular(8)),
      bigImagePaint,
    );
    
    // 화살표
    final arrowPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    
    final arrowStart = Offset(center.dx - iconSize * 0.05, center.dy);
    final arrowEnd = Offset(center.dx + iconSize * 0.05, center.dy);
    
    canvas.drawLine(arrowStart, arrowEnd, arrowPaint);
    
    // 화살표 머리
    final arrowHeadPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final arrowHeadPath = Path();
    arrowHeadPath.moveTo(arrowEnd.dx - 15, arrowEnd.dy - 10);
    arrowHeadPath.lineTo(arrowEnd.dx, arrowEnd.dy);
    arrowHeadPath.lineTo(arrowEnd.dx - 15, arrowEnd.dy + 10);
    arrowHeadPath.close();
    
    canvas.drawPath(arrowHeadPath, arrowHeadPaint);
    
    // 작은 이미지 (오른쪽)
    final smallImageRect = Rect.fromCenter(
      center: Offset(center.dx + iconSize * 0.2, center.dy),
      width: iconSize * 0.2,
      height: iconSize * 0.16,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(smallImageRect, const Radius.circular(6)),
      bigImagePaint,
    );
    
    // "SLIM" 텍스트
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'SLIM',
        style: TextStyle(
          color: Colors.white,
          fontSize: iconSize * 0.08,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy + iconSize * 0.2,
      ),
    );
  }
}

// 아이콘 생성을 위한 위젯
class IconGeneratorWidget extends StatelessWidget {
  const IconGeneratorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('아이콘 생성기')),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            await IconGenerator.generateAppIcon();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('아이콘이 생성되었습니다!')),
            );
          },
          child: const Text('앱 아이콘 생성'),
        ),
      ),
    );
  }
}