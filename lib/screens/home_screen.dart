import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../core/app_localizations.dart';

import '../providers/image_selection_provider.dart';
import '../providers/compression_provider.dart';
import '../providers/settings_provider.dart';
import '../models/compression_settings.dart';

import '../core/di.dart';
import '../services/ad_service.dart';
import '../widgets/image_comparison_widget.dart';
import '../widgets/keyboard_shortcuts_widget.dart';
import '../services/analytics_service.dart';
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
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();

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
    
    Future.delayed(const Duration(seconds: 1), () {
      _adService.showAppOpenAd();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardShortcutsWidget(
      onSingleSelect: () => context.read<ImageSelectionProvider>().pickSingleImage(),
      // onMultipleSelect: () => context.read<ImageSelectionProvider>().pickMultipleImages(), // 다중 선택 기능 비활성화
      onCompress: _handleCompress,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFC),
        body: SafeArea(
          child: Column(
            children: [
              if (_adService.bannerAd != null)
                Container(
                  width: _adService.bannerAd!.size.width.toDouble(),
                  height: _adService.bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _adService.bannerAd!),
                ),
              
              _buildHeader(),
              _buildInfoCard(),
              
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      _buildImageSelectorCard(),
                      const SizedBox(height: 20),
                      
                      Consumer<ImageSelectionProvider>(
                        builder: (context, imageProvider, child) {
                          if (imageProvider.state.hasImages) {
                            return Column(
                              children: [
                                _buildSettingsCard(),
                                const SizedBox(height: 16),
                                _buildReadyCard(),
                                const SizedBox(height: 20),
                                _buildCompressButton(),
                                const SizedBox(height: 20),
                                Consumer<CompressionProvider>(
                                  builder: (context, compressionProvider, child) {
                                    if (compressionProvider.state.hasResult) {
                                      return _buildResultSection(imageProvider, compressionProvider);
                                    }
                                    return const SizedBox.shrink();
                                  },
                                ),
                              ],
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
              
              if (_adService.bottomBannerAd != null)
                Container(
                  width: _adService.bottomBannerAd!.size.width.toDouble(),
                  height: _adService.bottomBannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _adService.bottomBannerAd!),
                ),
            ],
          ),
        ),
        floatingActionButton: _buildFAB(),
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
                  AppLocalizations.of(context)!.imageCompression,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Consumer<CompressionProvider>(
              builder: (context, compressionProvider, child) {
                final savedCount = compressionProvider.savedImages.length;
                return Stack(
                  children: [
                    IconButton(
                      onPressed: _showSavedImages,
                      icon: Icon(Icons.folder_outlined, color: Colors.grey.shade700),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    if (savedCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 20,
                            minHeight: 20,
                          ),
                          child: Text(
                            savedCount > 99 ? '99+' : savedCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade50, Colors.blue.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purple.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.compressionInfo,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSelectorCard() {
    return Consumer<ImageSelectionProvider>(
      builder: (context, provider, child) {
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
                      AppLocalizations.of(context)!.selectImage,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // 단일 선택만 활성화
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: provider.state.isLoading ? null : () {
                      context.read<CompressionProvider>().reset();
                      provider.pickSingleImage();
                    },
                    icon: const Icon(Icons.photo, size: 20),
                    label: Text(AppLocalizations.of(context)!.selectImage),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                // 다중 선택 기능 주석처리
                // Row(
                //   children: [
                //     Expanded(
                //       child: OutlinedButton.icon(
                //         onPressed: provider.state.isLoading ? null : () {
                //           context.read<CompressionProvider>().reset();
                //           provider.pickSingleImage();
                //         },
                //         icon: const Icon(Icons.photo, size: 20),
                //         label: const Text('단일 선택'),
                //         style: OutlinedButton.styleFrom(
                //           padding: const EdgeInsets.symmetric(vertical: 16),
                //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                //         ),
                //       ),
                //     ),
                //     const SizedBox(width: 12),
                //     Expanded(
                //       child: FilledButton.icon(
                //         onPressed: provider.state.isLoading ? null : () {
                //           context.read<CompressionProvider>().reset();
                //           provider.pickMultipleImages();
                //         },
                //         icon: const Icon(Icons.photo_library, size: 20),
                //         label: const Text('다중 선택 (5개)'),
                //         style: FilledButton.styleFrom(
                //           padding: const EdgeInsets.symmetric(vertical: 16),
                //           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                //         ),
                //       ),
                //     ),
                //   ],
                // ),
                if (provider.state.hasImages) ...[
                  const SizedBox(height: 16),
                  _buildSelectedImagesInfo(provider),
                ],
                if (provider.state.hasError) ...[
                  const SizedBox(height: 16),
                  _buildErrorCard(provider.state.errorMessage!),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectedImagesInfo(ImageSelectionProvider provider) {
    return Container(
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
                '${AppLocalizations.of(context)!.selected}: ${provider.state.selectedImages.length}${AppLocalizations.of(context)!.images} (${provider.totalSizeText})',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (provider.state.selectedImageInfo != null) ...[
            _buildImageInfoGrid(provider.state.selectedImageInfo!),
            const SizedBox(height: 12),
          ],
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: provider.state.selectedImages.length,
              itemBuilder: (context, index) {
                final image = provider.state.selectedImages[index];
                final isSelected = provider.state.selectedImageIndex == index;
                return GestureDetector(
                  onTap: () => provider.selectImageAtIndex(index),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected ? Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 3,
                      ) : null,
                    ),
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
    );
  }

  Widget _buildSettingsCard() {
    return Consumer<SettingsProvider>(
      builder: (context, provider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: provider.toggleAdvancedMode,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.tune, size: 16, color: Colors.purple.shade600),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context)!.advancedSettings,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          provider.isAdvancedMode ? Icons.expand_less : Icons.expand_more,
                          color: Colors.grey.shade600,
                        ),
                      ],
                    ),
                  ),
                ),
                if (provider.isAdvancedMode) ...[
                  const SizedBox(height: 16),
                  _buildQualitySlider(provider),
                  const SizedBox(height: 20),
                  _buildResolutionSettings(provider),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQualitySlider(SettingsProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppLocalizations.of(context)!.compressionQuality,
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
                '${provider.quality}%',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Slider(
          value: provider.quality.toDouble(),
          min: 10,
          max: 100,
          divisions: 9,
          onChanged: (value) => provider.updateQuality(value.round()),
        ),
      ],
    );
  }

  Widget _buildResolutionSettings(SettingsProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.resolutionAdjust,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _widthController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.width,
                  hintText: 'e.g: 1920',
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final width = value.isEmpty ? null : int.tryParse(value);
                  provider.updateTargetWidth(width);
                },
              ),
            ),
            const SizedBox(width: 12),
            const Text('×'),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _heightController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.height,
                  hintText: 'e.g: 1080',
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final height = value.isEmpty ? null : int.tryParse(value);
                  provider.updateTargetHeight(height);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReadyCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle_outline, size: 20, color: Colors.green.shade700),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.compressionReady,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.readyInfo,
            style: TextStyle(
              fontSize: 12,
              color: Colors.green.shade700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompressButton() {
    return Consumer2<ImageSelectionProvider, CompressionProvider>(
      builder: (context, imageProvider, compressionProvider, child) {
        final isCompressing = compressionProvider.state.isCompressing;
        final isEmpty = !imageProvider.state.hasImages;
        
        return Container(
          width: double.infinity,
          height: 64,
          decoration: BoxDecoration(
            gradient: isEmpty || isCompressing ? null : const LinearGradient(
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
            onPressed: isEmpty || isCompressing ? null : _handleCompress,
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
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(AppLocalizations.of(context)!.compressing, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.auto_awesome, size: 28),
                      const SizedBox(width: 12),
                      Text(AppLocalizations.of(context)!.startCompression, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildResultSection(ImageSelectionProvider imageProvider, CompressionProvider compressionProvider) {
    if (compressionProvider.state.result!.compressedFiles.isNotEmpty) {
      if (imageProvider.state.selectedImages.length == 1) {
        return Column(
          children: [
            ImageComparisonWidget(
              originalImage: imageProvider.state.selectedImages.first,
              compressedImage: compressionProvider.state.result!.compressedFiles.first,
              originalSize: imageProvider.totalSizeText,
              compressedSize: compressionProvider.compressedSizeText,
              savedPercent: compressionProvider.state.result!.savedPercent,
            ),
            const SizedBox(height: 16),
            _buildSingleImageDetailCard(imageProvider, compressionProvider),
          ],
        );
      } else {
        return _buildMultipleResultCard(imageProvider, compressionProvider);
      }
    }
    return _buildResultCard(compressionProvider);
  }

  Widget _buildResultCard(CompressionProvider provider) {
    final result = provider.state.result!;
    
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
                  AppLocalizations.of(context)!.resultPreview,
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
                  color: result.savedPercent > 0 ? Colors.green.shade50 : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: result.savedPercent > 0 ? Colors.green.shade200 : Colors.blue.shade200
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(AppLocalizations.of(context)!.original, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                        const SizedBox(height: 4),
                        Consumer<ImageSelectionProvider>(
                          builder: (context, imageProvider, child) {
                            return Text(imageProvider.totalSizeText, style: TextStyle(color: Colors.grey.shade600));
                          },
                        ),
                      ],
                    ),
                    Icon(
                      result.savedPercent > 0 ? Icons.arrow_forward : Icons.smart_toy,
                      color: result.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600
                    ),
                    Column(
                      children: [
                        Text(
                          result.savedPercent > 0 ? AppLocalizations.of(context)!.compressed : AppLocalizations.of(context)!.optimized,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: result.savedPercent > 0 ? Colors.green.shade700 : Colors.blue.shade700
                          )
                        ),
                        const SizedBox(height: 4),
                        Text(
                          provider.compressedSizeText,
                          style: TextStyle(
                            color: result.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600
                          )
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              
              // 이미지 정보 비교
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Consumer<ImageSelectionProvider>(
                builder: (context, imageProvider, child) {
                  print('DEBUG: selectedImageInfo = ${imageProvider.state.selectedImageInfo}');
                  print('DEBUG: compressedImageInfo = ${result.compressedImageInfo}');
                  
                  if (imageProvider.state.selectedImageInfo != null && result.compressedImageInfo != null) {
                    return _buildDetailedImageInfo(
                      imageProvider.state.selectedImageInfo!,
                      result.compressedImageInfo!
                    );
                  } else if (imageProvider.state.selectedImageInfo != null) {
                    // 압축된 이미지 정보가 없으면 원본 정보만 표시
                    return _buildOriginalImageInfo(imageProvider.state.selectedImageInfo!);
                  }
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.loadingImageInfo,
                      style: TextStyle(color: Colors.orange.shade700),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => provider.shareCompressedImage(),
                      icon: const Icon(Icons.share),
                      label: Text(AppLocalizations.of(context)!.share),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showSavedImages,
                      icon: const Icon(Icons.folder),
                      label: Text(AppLocalizations.of(context)!.saved),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _resetToInitialState,
                  icon: const Icon(Icons.refresh),
                  label: Text(AppLocalizations.of(context)!.startNew),
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Colors.red.shade700, fontSize: 12),
            ),
          ),
          IconButton(
            onPressed: () => context.read<ImageSelectionProvider>().clearError(),
            icon: Icon(Icons.close, color: Colors.red.shade700, size: 16),
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return _adService.bottomBannerAd != null
        ? Padding(
            padding: EdgeInsets.only(
              bottom: _adService.bottomBannerAd!.size.height.toDouble() + 16,
            ),
            child: FloatingActionButton(
              onPressed: () {
                context.read<CompressionProvider>().reset();
                context.read<ImageSelectionProvider>().pickSingleImage();
              },
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.add_photo_alternate),
            ),
          )
        : FloatingActionButton(
            onPressed: () {
              context.read<CompressionProvider>().reset();
              context.read<ImageSelectionProvider>().pickSingleImage();
            },
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: const Icon(Icons.add_photo_alternate),
          );
  }

  void _handleCompress() {
    final imageProvider = context.read<ImageSelectionProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final compressionProvider = context.read<CompressionProvider>();
    
    if (imageProvider.state.hasImages) {
      compressionProvider.compressImages(
        imageProvider.state.selectedImages,
        settingsProvider.compressionSettings,
      );
    }
  }

  Widget _buildImageInfoGrid(ImageMetadata imageInfo) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildInfoItem(AppLocalizations.of(context)!.resolution, '${imageInfo.width} × ${imageInfo.height}'),
              const SizedBox(width: 16),
              _buildInfoItem(AppLocalizations.of(context)!.format, imageInfo.format),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildInfoItem(AppLocalizations.of(context)!.megapixels, '${imageInfo.megapixels}MP'),
              const SizedBox(width: 16),
              _buildInfoItem(AppLocalizations.of(context)!.fileSize, _formatFileSize(imageInfo.fileSize)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }


  


  Widget _buildMultipleImageInfo(ImageSelectionProvider provider) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppLocalizations.of(context)!.selectedImages} ${provider.state.selectedImages.length}${AppLocalizations.of(context)!.images}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${AppLocalizations.of(context)!.totalSize}: ${provider.totalSizeText}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Widget _buildMultipleResultCard(ImageSelectionProvider imageProvider, CompressionProvider compressionProvider) {
    final result = compressionProvider.state.result!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.done_all, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.multipleCompressionComplete,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // 전체 통계
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: result.savedPercent > 0 ? Colors.green.shade50 : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: result.savedPercent > 0 ? Colors.green.shade200 : Colors.blue.shade200
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLocalizations.of(context)!.totalImages, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                          Text('${imageProvider.state.selectedImages.length}${AppLocalizations.of(context)!.images}', style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(AppLocalizations.of(context)!.originalSize, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                          Text(imageProvider.totalSizeText, style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppLocalizations.of(context)!.compressedSize, style: TextStyle(fontWeight: FontWeight.w600, color: Colors.green.shade700)),
                          Text(compressionProvider.compressedSizeText, style: TextStyle(color: Colors.green.shade600)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: result.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          result.savedPercent > 0 ? '-${result.savedPercent}%' : AppLocalizations.of(context)!.optimized,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // 압축된 이미지 목록
            Text(
              AppLocalizations.of(context)!.compressedImages,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: result.compressedFiles.length,
                itemBuilder: (context, index) {
                  final compressedFile = result.compressedFiles[index];
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        compressedFile,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
            
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => compressionProvider.shareCompressedImage(),
                    icon: const Icon(Icons.share),
                    label: Text(AppLocalizations.of(context)!.share),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _showSavedImages,
                    icon: const Icon(Icons.folder),
                    label: Text(AppLocalizations.of(context)!.saved),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _resetToInitialState,
                icon: const Icon(Icons.refresh),
                label: Text(AppLocalizations.of(context)!.startNew),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedImageInfo(ImageMetadata original, ImageMetadata compressed) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.detailedImageInfo,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // 원본 이미지 정보
          _buildImageDetailSection(AppLocalizations.of(context)!.originalImage, original, Colors.blue.shade600),
          const SizedBox(height: 12),
          
          // 압축된 이미지 정보
          _buildImageDetailSection(AppLocalizations.of(context)!.compressedImage, compressed, Colors.green.shade600),
          
          const SizedBox(height: 12),
          
          // 압축 요약 정보
          _buildCompressionSummary(original, compressed),
        ],
      ),
    );
  }
  
  Widget _buildImageDetailSection(String title, ImageMetadata imageInfo, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                title.contains(AppLocalizations.of(context)!.originalImage) ? Icons.image : Icons.compress,
                color: color,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          
          // 주요 정보 (해상도, 형식, 크기)
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.photo_size_select_actual, size: 14, color: color),
                    const SizedBox(width: 6),
                    Text(
                      '${AppLocalizations.of(context)!.resolution}: ${imageInfo.width} × ${imageInfo.height}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.image_outlined, size: 14, color: color),
                    const SizedBox(width: 6),
                    Text(
                      '${AppLocalizations.of(context)!.format}: ${imageInfo.format}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.storage, size: 14, color: color),
                    const SizedBox(width: 6),
                    Text(
                      _formatFileSize(imageInfo.fileSize),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // 추가 정보
          Row(
            children: [
              Expanded(
                child: _buildDetailItem(AppLocalizations.of(context)!.megapixels, '${imageInfo.megapixels}MP'),
              ),
              Expanded(
                child: _buildDetailItem(AppLocalizations.of(context)!.ratio, imageInfo.aspectRatio.toStringAsFixed(2)),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
  
  Widget _buildCompressionSummary(ImageMetadata original, ImageMetadata compressed) {
    final resolutionChanged = original.width != compressed.width || original.height != compressed.height;
    final formatChanged = original.format != compressed.format;
    final sizeReduction = ((original.fileSize - compressed.fileSize) / original.fileSize * 100).round();
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade50, Colors.green.shade50],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.purple.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, color: Colors.purple.shade700, size: 16),
              const SizedBox(width: 6),
              Text(
                AppLocalizations.of(context)!.compressionSummary,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.purple.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          
          if (resolutionChanged)
            _buildSummaryItem(
              Icons.photo_size_select_actual,
              AppLocalizations.of(context)!.resolutionChanged,
              '${original.width}×${original.height} → ${compressed.width}×${compressed.height}',
              Colors.blue.shade600,
            ),
          
          if (formatChanged)
            _buildSummaryItem(
              Icons.transform,
              AppLocalizations.of(context)!.formatConversion,
              '${original.format} → ${compressed.format}',
              Colors.orange.shade600,
            ),
          
          _buildSummaryItem(
            Icons.compress,
            AppLocalizations.of(context)!.sizeSaved,
            '${_formatFileSize(original.fileSize)} → ${_formatFileSize(compressed.fileSize)} (-$sizeReduction%)',
            Colors.green.shade600,
          ),
        ],
      ),
    );
  }
  
  Widget _buildSummaryItem(IconData icon, String title, String description, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleImageDetailCard(ImageSelectionProvider imageProvider, CompressionProvider compressionProvider) {
    final result = compressionProvider.state.result!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.detailedImageInfo,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            if (imageProvider.state.selectedImageInfo != null && result.compressedImageInfo != null) 
              _buildDetailedImageInfo(
                imageProvider.state.selectedImageInfo!,
                result.compressedImageInfo!
              )
            else if (imageProvider.state.selectedImageInfo != null)
              _buildOriginalImageInfo(imageProvider.state.selectedImageInfo!)
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Text(
                  AppLocalizations.of(context)!.loadingImageInfo,
                  style: TextStyle(color: Colors.orange.shade700),
                ),
              ),
            
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => compressionProvider.shareCompressedImage(),
                    icon: const Icon(Icons.share),
                    label: Text(AppLocalizations.of(context)!.share),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _showSavedImages,
                    icon: const Icon(Icons.folder),
                    label: Text(AppLocalizations.of(context)!.saved),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _resetToInitialState,
                icon: const Icon(Icons.refresh),
                label: Text(AppLocalizations.of(context)!.startNew),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOriginalImageInfo(ImageMetadata original) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.originalImageInfo,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildImageDetailSection(AppLocalizations.of(context)!.originalImage, original, Colors.blue.shade600),
          
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.read<CompressionProvider>().shareCompressedImage(),
                  icon: const Icon(Icons.share),
                  label: Text(AppLocalizations.of(context)!.share),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _showSavedImages,
                  icon: const Icon(Icons.folder),
                  label: Text(AppLocalizations.of(context)!.saved),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _resetToInitialState,
              icon: const Icon(Icons.refresh),
              label: Text(AppLocalizations.of(context)!.startNew),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _resetToInitialState() {
    context.read<CompressionProvider>().reset();
    context.read<ImageSelectionProvider>().reset();
  }

  void _showSavedImages() async {
    AnalyticsService.logSavedImagesViewed();
    
    // 저장된 이미지 목록 새로고침
    final compressionProvider = context.read<CompressionProvider>();
    await compressionProvider.refreshSavedImages();
    
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SavedImagesScreen()),
    );
  }
}