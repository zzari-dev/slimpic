import 'dart:io';
import 'package:flutter/material.dart';
import '../core/app_localizations.dart';

class ImageComparisonWidget extends StatefulWidget {
  final File originalImage;
  final File compressedImage;
  final String originalSize;
  final String compressedSize;
  final int savedPercent;

  const ImageComparisonWidget({
    super.key,
    required this.originalImage,
    required this.compressedImage,
    required this.originalSize,
    required this.compressedSize,
    required this.savedPercent,
  });

  @override
  State<ImageComparisonWidget> createState() => _ImageComparisonWidgetState();
}

class _ImageComparisonWidgetState extends State<ImageComparisonWidget> {
  double _sliderValue = 0.5;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.compare_arrows, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.imageComparison,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // 이미지 비교 뷰
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        // 압축된 이미지 (배경)
                        Positioned.fill(
                          child: Image.file(
                            widget.compressedImage,
                            fit: BoxFit.cover,
                          ),
                        ),
                        // 원본 이미지 (슬라이더로 제어)
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          width: constraints.maxWidth * _sliderValue,
                          child: ClipRect(
                            child: Image.file(
                              widget.originalImage,
                              fit: BoxFit.cover,
                              alignment: Alignment.centerLeft,
                            ),
                          ),
                        ),
                        // 구분선
                        Positioned(
                          left: constraints.maxWidth * _sliderValue - 1,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 2,
                            color: Colors.white,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 80),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              width: 20,
                              child: Icon(
                                Icons.drag_indicator,
                                color: Colors.grey.shade600,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                        // 라벨
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.original,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              AppLocalizations.of(context)!.compressed,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // 슬라이더
            Slider(
              value: _sliderValue,
              onChanged: (value) {
                setState(() {
                  _sliderValue = value;
                });
              },
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            
            const SizedBox(height: 16),
            
            // 통계 정보
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.savedPercent > 0 ? Colors.green.shade50 : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.savedPercent > 0 ? Colors.green.shade200 : Colors.blue.shade200,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        AppLocalizations.of(context)!.original,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.originalSize,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.arrow_forward,
                    color: widget.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600,
                  ),
                  Column(
                    children: [
                      Text(
                        AppLocalizations.of(context)!.compressed,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.compressedSize,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: widget.savedPercent > 0 ? Colors.green.shade700 : Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: widget.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.savedPercent > 0 ? '-${widget.savedPercent}%' : AppLocalizations.of(context)!.optimized,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}