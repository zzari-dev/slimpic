import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/compression_provider.dart';
import '../core/constants.dart';
import '../core/app_localizations.dart';

class SavedImagesScreen extends StatefulWidget {
  const SavedImagesScreen({super.key});

  @override
  State<SavedImagesScreen> createState() => _SavedImagesScreenState();
}

class _SavedImagesScreenState extends State<SavedImagesScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<CompressionProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFC),
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.savedImages),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: provider.savedImages.isEmpty
              ? _buildEmptyState(context)
              : _buildImageGrid(provider.savedImages),
        );
      },
    );
  }

  Widget _buildImageGrid(List<File> savedImages) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1,
      ),
      itemCount: savedImages.length,
      itemBuilder: (context, index) {
        final image = savedImages[index];
        return GestureDetector(
          onTap: () => _showFullImage(image),
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: Image.file(
              image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.broken_image),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showFullImage(File image) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullImageScreen(image: image),
      ),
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
            AppLocalizations.of(context)!.noSavedImages,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.compressToSeeImages,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
        ],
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
            tooltip: AppLocalizations.of(context)!.share,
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