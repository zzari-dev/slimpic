import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class SavedImagesScreen extends StatelessWidget {
  final List<File> savedImages;
  
  const SavedImagesScreen({super.key, required this.savedImages});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: AppBar(
        title: const Text('저장된 이미지'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: savedImages.isEmpty
          ? _buildEmptyState(context)
          : _buildImageGrid(context),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.photo_library_outlined, size: 64, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 24),
          Text(
            '저장된 이미지가 없습니다',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '이미지를 압축하면 여기에 표시됩니다',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        itemCount: savedImages.length,
        itemBuilder: (context, index) {
          final image = savedImages[index];
          return _buildImageCard(context, image);
        },
      ),
    );
  }

  Widget _buildImageCard(BuildContext context, File image) {
    return GestureDetector(
      onTap: () => _showFullImage(context, image),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Hero(
                tag: image.path,
                child: Image.file(
                  image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade200,
                      child: Icon(Icons.broken_image, color: Colors.grey.shade400),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                image.path.split('/').last,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullImage(BuildContext context, File image) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullImageScreen(image: image),
      ),
    );
  }
}

class FullImageScreen extends StatelessWidget {
  final File image;
  
  const FullImageScreen({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _shareImage(),
            icon: const Icon(Icons.share),
            tooltip: '공유',
          ),
        ],
      ),
      body: Center(
        child: Hero(
          tag: image.path,
          child: InteractiveViewer(
            child: Image.file(
              image,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade800,
                  child: const Icon(Icons.broken_image, color: Colors.white, size: 64),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _shareImage() async {
    try {
      await Share.shareXFiles([XFile(image.path)]);
    } catch (e) {
      // 공유 실패 무시
    }
  }
}