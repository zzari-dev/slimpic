import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/app_provider.dart';
import '../models/compression_settings.dart';
import '../core/di.dart';
import '../services/ad_service.dart';
import '../widgets/smart_compression_info.dart';
import '../widgets/quick_actions_widget.dart';
import '../widgets/image_comparison_widget.dart';
import '../widgets/help_tooltip_widget.dart';
import '../widgets/smart_suggestions_widget.dart';
import '../widgets/floating_action_menu.dart';
import '../widgets/keyboard_shortcuts_widget.dart';
import '../services/tutorial_service.dart';
import 'saved_images_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final AdService _adService = getIt<AdService>();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    
    // 앱 열기 광고 표시
    Future.delayed(const Duration(seconds: 1), () {
      _adService.showAppOpenAd();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        // 에러 처리
        if (provider.state.status == CompressionStatus.error) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showErrorSnackBar(provider.state.errorMessage ?? '알 수 없는 오류');
            provider.clearError();
          });
        }

        // 성공 처리
        if (provider.state.status == CompressionStatus.completed && provider.state.result != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showSuccessSnackBar(
              '${provider.state.result!.compressedFiles.length}개 압축 완료! ${provider.state.result!.savedPercent}% 용량 절약',
            );
          });
        }

        return KeyboardShortcutsWidget(
          onSingleSelect: provider.pickSingleImage,
          onMultiSelect: provider.pickMultipleImages,
          onCompress: provider.compressImages,
          child: Scaffold(
            backgroundColor: const Color(0xFFFAFAFC),
            body: SafeArea(
            child: Column(
              children: [
                // 상단 배너 광고
                if (_adService.bannerAd != null)
                  Container(
                    width: _adService.bannerAd!.size.width.toDouble(),
                    height: _adService.bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _adService.bannerAd!),
                  ),
                
                // 헤더
                _buildHeader(),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        _buildImageSelectorCard(provider),
                        const SizedBox(height: 20),
                        
                        // 스마트 제안
                        if (provider.state.selectedImages.isNotEmpty)
                          SmartSuggestionsWidget(
                            selectedImages: provider.state.selectedImages,
                            onSuggestionApplied: provider.updateSettings,
                          ),
                        const SizedBox(height: 20),
                        
                        // 빠른 작업 위젯
                        QuickActionsWidget(provider: provider),
                        const SizedBox(height: 20),
                        
                        if (provider.state.selectedImages.isNotEmpty) ...[
                          _buildSettingsCard(provider),
                          const SizedBox(height: 20),
                          const SmartCompressionInfo(),
                          const SizedBox(height: 20),
                          _buildCompressButton(provider),
                          const SizedBox(height: 20),
                          if (provider.state.compressedImage != null && provider.state.selectedImages.isNotEmpty)
                            ImageComparisonWidget(
                              originalImage: provider.state.selectedImages.first,
                              compressedImage: provider.state.compressedImage!,
                              originalSize: provider.originalSizeText,
                              compressedSize: provider.compressedSizeText,
                              savedPercent: provider.state.result?.savedPercent ?? 0,
                            ),
                          const SizedBox(height: 20),
                          _buildResultCard(provider),
                        ],
                        
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
                
                // 하단 배너 광고
                if (_adService.bottomBannerAd != null)
                  Container(
                    width: _adService.bottomBannerAd!.size.width.toDouble(),
                    height: _adService.bottomBannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _adService.bottomBannerAd!),
                  ),
              ],
            ),
            ),
            floatingActionButton: FloatingActionMenu(
            onSingleSelect: provider.pickSingleImage,
            onMultiSelect: provider.pickMultipleImages,
            onCamera: () => _showComingSoon('카메라 기능'),
            onFolder: () => _showComingSoon('폴더 선택 기능'),
            ),
          ),
        );
      },
    );
  }
  
  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature은 곷 추가될 예정입니다'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF8B5CF6), Color(0xFFA855F7), Color(0xFFEC4899)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SlimPic',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                Text(
                  '이미지를 스마트하게 압축하세요',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            IconButton(
              onPressed: () => _showSavedImages(),
              icon: Icon(Icons.folder_outlined, color: Colors.grey.shade700),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSelectorCard(AppProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.photo_library, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '이미지 선택',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: provider.pickSingleImage,
                    icon: const Icon(Icons.photo, size: 20),
                    label: const Text('단일 선택'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: provider.pickMultipleImages,
                    icon: const Icon(Icons.photo_library, size: 20),
                    label: const Text('다중 선택'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            if (provider.state.selectedImages.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '선택됨: ${provider.originalSizeText}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 80,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: provider.state.selectedImages.length,
                        itemBuilder: (context, index) {
                          final image = provider.state.selectedImages[index];
                          return Container(
                            margin: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => _showImagePreview(image),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  image,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard(AppProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                HelpTooltipWidget(
                  message: '용도에 맞는 프리셋을 선택하거나 직접 설정을 조절할 수 있습니다.',
                  child: Text(
                    '압축 설정',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // 프리셋 선택
            _buildPresetSelector(provider),
            const SizedBox(height: 20),
            
            // 포맷 선택
            _buildFormatSelector(provider),
            const SizedBox(height: 20),
            
            // 품질 조절
            if (provider.state.settings.outputFormat != 'png')
              _buildQualitySlider(provider),
              
            const SizedBox(height: 20),
            
            // 해상도 설정
            _buildResolutionSettings(provider),
          ],
        ),
      ),
    );
  }

  Widget _buildFormatSelector(AppProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '출력 형식',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: provider.state.settings.outputFormat,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'jpg', child: Text('JPEG (작은 용량)')),
                DropdownMenuItem(value: 'png', child: Text('PNG (투명 지원)')),
              ],
              onChanged: (value) {
                if (value != null) {
                  provider.updateSettings(
                    provider.state.settings.copyWith(outputFormat: value),
                  );
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQualitySlider(AppProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '압축 품질',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${provider.state.settings.quality}%',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
          ),
          child: Slider(
            value: provider.state.settings.quality.toDouble(),
            min: 10,
            max: 100,
            divisions: 9,
            onChanged: (value) {
              provider.updateSettings(
                provider.state.settings.copyWith(quality: value.round()),
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('작게', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            Text('크게', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ],
        ),
      ],
    );
  }

  Widget _buildCompressButton(AppProvider provider) {
    final isCompressing = provider.state.status == CompressionStatus.compressing;
    final isEmpty = provider.state.selectedImages.isEmpty;
    
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        gradient: isEmpty || isCompressing ? null : const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B5CF6), Color(0xFFA855F7), Color(0xFFEC4899)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: isEmpty || isCompressing ? null : [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: FilledButton(
        onPressed: isEmpty || isCompressing ? null : provider.compressImages,
        style: FilledButton.styleFrom(
          backgroundColor: isEmpty || isCompressing ? Colors.grey.shade300 : Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: isCompressing
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Text('압축 중...', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.auto_awesome, size: 28),
                  const SizedBox(width: 12),
                  const Text('이미지 압축 시작', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ],
              ),
      ),
    );
  }

  Widget _buildResultCard(AppProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.compare, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '결과 미리보기',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            if (provider.state.compressedImage != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: provider.state.result!.savedPercent > 0 ? Colors.green.shade50 : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: provider.state.result!.savedPercent > 0 ? Colors.green.shade200 : Colors.blue.shade200
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text('원본', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                            const SizedBox(height: 4),
                            Text(provider.originalSizeText, style: TextStyle(color: Colors.grey.shade600)),
                          ],
                        ),
                        Icon(
                          provider.state.result!.savedPercent > 0 ? Icons.arrow_forward : Icons.smart_toy,
                          color: provider.state.result!.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600
                        ),
                        Column(
                          children: [
                            Text(
                              provider.state.result!.savedPercent > 0 ? '압축됨' : '최적화됨',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: provider.state.result!.savedPercent > 0 ? Colors.green.shade700 : Colors.blue.shade700
                              )
                            ),
                            const SizedBox(height: 4),
                            Text(
                              provider.compressedSizeText,
                              style: TextStyle(
                                color: provider.state.result!.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600
                              )
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (provider.state.result!.savedPercent == 0) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.info_outline, size: 16, color: Colors.blue.shade700),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '이미 최적화된 이미지입니다',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _shareImage(provider.state.compressedImage!),
                      icon: const Icon(Icons.share),
                      label: const Text('공유'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showSavedImages,
                      icon: const Icon(Icons.folder),
                      label: const Text('저장됨'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showSavedImages() {
    final provider = context.read<AppProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SavedImagesScreen(savedImages: provider.state.savedImages),
      ),
    );
  }

  void _showImagePreview(File image) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: Image.file(image),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _shareImage(File image) async {
    await Share.shareXFiles([XFile(image.path)]);
  }

  void _showSuccessSnackBar(String message) {
    final provider = context.read<AppProvider>();
    final isOptimized = provider.state.result?.savedPercent == 0;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isOptimized ? Icons.smart_toy : Icons.check_circle,
              color: Colors.white,
              size: 20
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isOptimized ? '스마트 최적화 완료! 원본이 이미 최적 상태입니다' : message
              )
            ),
          ],
        ),
        backgroundColor: isOptimized ? Colors.blue.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: SnackBarAction(
          label: '보기',
          textColor: Colors.white,
          onPressed: _showSavedImages,
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}