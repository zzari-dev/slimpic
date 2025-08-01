import 'dart:io';
import 'package:flutter/material.dart';
import '../models/compression_settings.dart';
import '../services/image_service.dart';

class SmartSuggestionsWidget extends StatelessWidget {
  final List<File> selectedImages;
  final Function(CompressionSettings) onSuggestionApplied;

  const SmartSuggestionsWidget({
    super.key,
    required this.selectedImages,
    required this.onSuggestionApplied,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedImages.isEmpty) return const SizedBox.shrink();

    final suggestions = _generateSuggestions();
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_fix_high, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '스마트 제안',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...suggestions.map((suggestion) => _buildSuggestionTile(context, suggestion)),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionTile(BuildContext context, SmartSuggestion suggestion) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => onSuggestionApplied(suggestion.settings),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: suggestion.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: suggestion.color.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(suggestion.icon, color: suggestion.color, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      suggestion.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: suggestion.color,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      suggestion.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: suggestion.color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  suggestion.benefit,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<SmartSuggestion> _generateSuggestions() {
    final suggestions = <SmartSuggestion>[];
    
    // 파일 크기 분석
    final totalSize = selectedImages.fold<int>(0, (sum, file) => sum + file.lengthSync());
    final avgSize = totalSize / selectedImages.length;
    
    // 대용량 파일 감지
    if (avgSize > 5 * 1024 * 1024) { // 5MB 이상
      suggestions.add(SmartSuggestion(
        title: '고압축 모드 추천',
        description: '대용량 이미지가 감지되었습니다',
        benefit: '최대 80% 절약',
        icon: Icons.compress,
        color: Colors.red,
        settings: const CompressionSettings(
          quality: 60,
          outputFormat: 'jpg',
          targetWidth: 1200,
          maintainAspectRatio: true,
        ),
      ));
    }
    
    // 다중 파일 감지
    if (selectedImages.length > 5) {
      suggestions.add(SmartSuggestion(
        title: '배치 최적화',
        description: '여러 파일을 효율적으로 처리합니다',
        benefit: '시간 절약',
        icon: Icons.batch_prediction,
        color: Colors.blue,
        settings: const CompressionSettings(
          quality: 75,
          outputFormat: 'jpg',
          targetWidth: 1080,
          maintainAspectRatio: true,
        ),
      ));
    }
    
    // 소셜미디어 최적화
    if (selectedImages.length <= 3 && avgSize > 2 * 1024 * 1024) {
      suggestions.add(SmartSuggestion(
        title: '소셜미디어 최적화',
        description: 'Instagram, 카톡에 최적화된 설정',
        benefit: '빠른 업로드',
        icon: Icons.share,
        color: Colors.green,
        settings: const CompressionSettings(
          quality: 75,
          outputFormat: 'jpg',
          targetWidth: 1080,
          maintainAspectRatio: true,
        ),
      ));
    }
    
    return suggestions;
  }
}

class SmartSuggestion {
  final String title;
  final String description;
  final String benefit;
  final IconData icon;
  final Color color;
  final CompressionSettings settings;

  SmartSuggestion({
    required this.title,
    required this.description,
    required this.benefit,
    required this.icon,
    required this.color,
    required this.settings,
  });
}