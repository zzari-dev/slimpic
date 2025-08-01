import 'dart:io';
import 'package:flutter/material.dart';

class DragDropWidget extends StatefulWidget {
  final Function(List<File>) onFilesDropped;
  final Widget child;

  const DragDropWidget({
    super.key,
    required this.onFilesDropped,
    required this.child,
  });

  @override
  State<DragDropWidget> createState() => _DragDropWidgetState();
}

class _DragDropWidgetState extends State<DragDropWidget>
    with SingleTickerProviderStateMixin {
  bool _isDragOver = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: _isDragOver
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    )
                  : null,
            ),
            child: Stack(
              children: [
                widget.child,
                if (_isDragOver)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_upload,
                              size: 48,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '이미지를 여기에 놓으세요',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'JPG, PNG, HEIC, WEBP 지원',
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onDragEnter() {
    setState(() => _isDragOver = true);
    _animationController.forward();
  }

  void _onDragLeave() {
    setState(() => _isDragOver = false);
    _animationController.reverse();
  }

  void _onDragDone(List<String> paths) {
    setState(() => _isDragOver = false);
    _animationController.reverse();
    
    final imageFiles = paths
        .where((path) => _isImageFile(path))
        .map((path) => File(path))
        .toList();
    
    if (imageFiles.isNotEmpty) {
      widget.onFilesDropped(imageFiles);
    }
  }

  bool _isImageFile(String path) {
    final extension = path.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'heic', 'webp'].contains(extension);
  }
}