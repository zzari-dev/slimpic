import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import '../providers/app_provider_v2.dart';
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
  bool _isAdvancedExpanded = false;
  int _selectedImageIndex = 0;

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
    _widthController.dispose();
    _heightController.dispose();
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
            if (provider.state.result!.compressedFiles.isNotEmpty) {
              _showSuccessSnackBar(
                '${provider.state.result!.compressedFiles.length}개 압축 완료! ${provider.state.result!.savedPercent}% 용량 절약',
              );
            } else if (provider.state.result!.errorMessage != null) {
              // 최적화 상태 메시지
              _showOptimizedSnackBar(provider.state.result!.errorMessage!);
            }
          });
        }

        return KeyboardShortcutsWidget(
          onSingleSelect: provider.pickSingleImage,
          onMultipleSelect: provider.pickMultipleImages,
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
                
                // 이미지 압축 설명
                _buildInfoCard(),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        _buildImageSelectorCard(provider),
                        const SizedBox(height: 20),
                        
                        if (provider.state.selectedImages.isNotEmpty) ...[
                          _buildSettingsCard(provider),
                          const SizedBox(height: 16),
                          
                          // 압축 전 안내
                          Container(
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
                                      '압축 준비 완료',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '• 압축된 이미지는 DCIM/SlimPic 폴더에 저장됩니다\n'
                                  '• 원본보다 크기가 작아질 때까지 자동 조정됩니다\n'
                                  '• 이미지 품질과 크기가 최적화됩니다',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.green.shade700,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          _buildCompressButton(provider),
                          const SizedBox(height: 20),
                          if (provider.state.result != null && provider.state.result!.compressedFiles.isNotEmpty) ...[
                            if (provider.state.selectedImages.length == 1)
                              ImageComparisonWidget(
                                originalImage: provider.state.selectedImages.first,
                                compressedImage: provider.state.result!.compressedFiles.first,
                                originalSize: provider.originalSizeText,
                                compressedSize: provider.compressedSizeText,
                                savedPercent: provider.state.result!.savedPercent,
                              )
                            else
                              _buildMultipleComparisonWidget(provider),
                          ],
                          if (provider.state.result != null) ...[
                            const SizedBox(height: 20),
                            _buildResultCard(provider),
                          ],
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
            floatingActionButton: _adService.bottomBannerAd != null
                ? Padding(
                    padding: EdgeInsets.only(
                      bottom: _adService.bottomBannerAd!.size.height.toDouble() + 16,
                    ),
                    child: FloatingActionButton(
                      onPressed: provider.pickSingleImage,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: const Icon(Icons.add_photo_alternate),
                    ),
                  )
                : FloatingActionButton(
                    onPressed: provider.pickSingleImage,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: const Icon(Icons.add_photo_alternate),
                  ),
          ),
        );
      },
    );
  }
  


  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.purple.shade50, Colors.blue.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purple.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.info_outline, color: Colors.purple.shade700, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                '이미지 압축 안내',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.purple.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '• 이미지 크기를 줄여서 DCIM/SlimPic 폴더에 저장\n'
            '• HEIC, RAW → JPEG 변환으로 호환성 향상\n'
            '• 원본보다 크기가 작아질 때까지 자동 조정\n'
            '• 갤러리에서 압축된 이미지 즉시 확인 가능',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildBenefitChip('자동 압축', Icons.auto_awesome),
              const SizedBox(width: 8),
              _buildBenefitChip('형식 변환', Icons.transform),
              const SizedBox(width: 8),
              _buildBenefitChip('갤러리 저장', Icons.photo_library),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.purple.shade600),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.purple.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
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
                  '이미지 압축',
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
                  child: FilledButton.icon(
                    onPressed: provider.pickMultipleImages,
                    icon: const Icon(Icons.photo_library, size: 20),
                    label: const Text('다중 선택 (5개)'),
                    style: FilledButton.styleFrom(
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
                    Column(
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
                              '선택됨: ${provider.state.selectedImages.length}개 (${provider.originalSizeText})',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // 다중 선택 시 선택된 이미지 상세 정보 표시
                        if (provider.state.selectedImages.length > 1) ...[
                          _buildSelectedImageDetail(provider),
                          const SizedBox(height: 8),
                          _buildMultipleImageInfo(provider),
                          const SizedBox(height: 8),
                        ] else if (provider.state.selectedImageInfo != null) ...[
                          _buildImageInfoGrid(provider.state.selectedImageInfo!),
                          const SizedBox(height: 8),
                        ],
                        Text(
                          '경로: ${provider.state.selectedImages.first.path}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 11,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
            
            
            // 고급 설정 토글
            InkWell(
              onTap: () {
                setState(() {
                  _isAdvancedExpanded = !_isAdvancedExpanded;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune,
                      size: 16,
                      color: const Color.fromARGB(255, 71, 30, 66),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '고급 설정',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      _isAdvancedExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
              ),
            ),
            
            // 고급 설정 내용
            if (_isAdvancedExpanded) ...[
              const SizedBox(height: 16),
              
              // 압축 안내
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.blue.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '품질이 낮을수록 파일 크기가 작아지지만 화질이 떨어집니다. 80% 권장',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 품질 조절
              _buildQualitySlider(provider),
                
              const SizedBox(height: 20),
              
              // 해상도 설정
              _buildResolutionSettings(provider),
            ],
          ],
        ),
      ),
    );
  }



  Widget _buildResolutionSettings(AppProvider provider) {
    // 컨트롤러 값 업데이트
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_widthController.text != (provider.state.settings.targetWidth?.toString() ?? '')) {
        _widthController.text = provider.state.settings.targetWidth?.toString() ?? '';
      }
      if (_heightController.text != (provider.state.settings.targetHeight?.toString() ?? '')) {
        _heightController.text = provider.state.settings.targetHeight?.toString() ?? '';
      }
    });
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '해상도 조절',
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
                  labelText: '너비',
                  hintText: '예: 1920',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final width = value.isEmpty ? null : int.tryParse(value);
                  provider.updateSettings(
                    provider.state.settings.copyWith(targetWidth: width),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Text('×', style: TextStyle(color: Colors.grey.shade600, fontSize: 18)),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _heightController,
                decoration: InputDecoration(
                  labelText: '높이',
                  hintText: '예: 1080',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  final height = value.isEmpty ? null : int.tryParse(value);
                  provider.updateSettings(
                    provider.state.settings.copyWith(targetHeight: height),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Checkbox(
              value: provider.state.settings.maintainAspectRatio,
              onChanged: (value) {
                provider.updateSettings(
                  provider.state.settings.copyWith(maintainAspectRatio: value ?? true),
                );
              },
            ),
            Text(
              '비율 유지',
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ],
        ),
        // 현재 이미지 해상도 표시
        if (provider.state.selectedImages.isNotEmpty)
          FutureBuilder<String>(
            future: _getImageResolution(provider.state.selectedImages.first),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '원본 해상도: ${snapshot.data}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '비워두면 원본 해상도를 유지합니다',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
            ],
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
                  color: result.savedPercent > 0 ? Colors.green.shade50 : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: result.savedPercent > 0 ? Colors.green.shade200 : Colors.blue.shade200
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
                          result.savedPercent > 0 ? Icons.arrow_forward : Icons.smart_toy,
                          color: result.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600
                        ),
                        Column(
                          children: [
                            Text(
                              result.savedPercent > 0 ? '압축됨' : '최적화됨',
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
                    if (result.savedPercent == 0) ...[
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
              
              // 이미지 정보 비교
              if (provider.state.selectedImageInfo != null && result.compressedImageInfo != null) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  '이미지 정보 비교',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _buildComparisonGrid(provider.state.selectedImageInfo!, result.compressedImageInfo!),
              ],
              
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

  Widget _buildComparisonGrid(ImageMetadata original, ImageMetadata compressed) {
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('원본', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.blue.shade700)),
                    const SizedBox(height: 4),
                    Text('${original.width} × ${original.height}', style: const TextStyle(fontSize: 11)),
                    Text('${original.format}', style: const TextStyle(fontSize: 11)),
                    Text('${original.megapixels}MP', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, size: 16, color: Colors.grey.shade600),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('압축후', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green.shade700)),
                    const SizedBox(height: 4),
                    Text('${compressed.width} × ${compressed.height}', style: const TextStyle(fontSize: 11)),
                    Text('${compressed.format}', style: const TextStyle(fontSize: 11)),
                    Text('${compressed.megapixels}MP', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSavedImages() {
    final provider = context.read<AppProvider>();
    AnalyticsService.logSavedImagesViewed();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SavedImagesScreen(),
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
    AnalyticsService.logImageShared();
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

  void _showOptimizedSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.smart_toy, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.blue.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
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
  
  Widget _buildSelectedImageDetail(AppProvider provider) {
    // 안전한 인덱스 체크
    final safeIndex = _selectedImageIndex < provider.state.selectedImages.length 
        ? _selectedImageIndex 
        : 0;
    
    final selectedImage = provider.state.selectedImages[safeIndex];
    
    return FutureBuilder<ImageMetadata>(
      future: _analyzeSelectedImage(selectedImage),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return _buildImageInfoGrid(snapshot.data!);
        }
        return Container(
          padding: const EdgeInsets.all(16),
          child: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Future<ImageMetadata> _analyzeSelectedImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    final stat = await imageFile.stat();
    
    return ImageMetadata(
      filePath: imageFile.path,
      width: image?.width ?? 0,
      height: image?.height ?? 0,
      format: imageFile.path.split('.').last.toUpperCase(),
      fileSize: bytes.length,
      megapixels: ((image?.width ?? 0) * (image?.height ?? 0) / 1000000).toStringAsFixed(1),
      aspectRatio: (image?.width ?? 0) / (image?.height ?? 1),
      fileName: imageFile.path.split('/').last,
      dateModified: stat.modified,
    );
  }

  Widget _buildMultipleImageInfo(AppProvider provider) {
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
            '선택된 이미지 ${provider.state.selectedImages.length}개',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: provider.state.selectedImages.length,
              itemBuilder: (context, index) {
                final image = provider.state.selectedImages[index];
                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedImageIndex = index;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: _selectedImageIndex == index 
                                ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2)
                                : null,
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
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _formatFileSize(image.lengthSync()),
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageInfoGrid(ImageMetadata imageInfo) {
    final willConvert = _willConvertFormat(imageInfo.format);
    final outputFormat = _getOutputFormat(imageInfo.format);
    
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
              _buildInfoItem('해상도', '${imageInfo.width} × ${imageInfo.height}'),
              const SizedBox(width: 16),
              _buildInfoItem('형식', willConvert ? '${imageInfo.format} → $outputFormat' : imageInfo.format),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildInfoItem('메가픽셀', '${imageInfo.megapixels}MP'),
              const SizedBox(width: 16),
              _buildInfoItem('비율', '${imageInfo.aspectRatio.toStringAsFixed(2)}:1'),
            ],
          ),
          if (imageInfo.dateModified != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                _buildInfoItem('수정일', _formatDate(imageInfo.dateModified!)),
                const SizedBox(width: 16),
                _buildInfoItem('파일명', imageInfo.fileName),
              ],
            ),
          ],
          if (willConvert) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: Colors.blue.shade700),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _getConversionMessage(imageInfo.format),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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

  Widget _buildMultipleComparisonWidget(AppProvider provider) {
    final result = provider.state.result!;
    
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
                  '압축 결과 비교',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // 전체 통계
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: result.savedPercent > 0 ? Colors.green.shade50 : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: result.savedPercent > 0 ? Colors.green.shade200 : Colors.blue.shade200,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text('원본 ${provider.state.selectedImages.length}개', 
                           style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                      const SizedBox(height: 4),
                      Text(provider.originalSizeText, style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                  Icon(
                    result.savedPercent > 0 ? Icons.arrow_forward : Icons.smart_toy,
                    color: result.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600,
                  ),
                  Column(
                    children: [
                      Text(
                        result.savedPercent > 0 ? '압축됨 ${result.compressedFiles.length}개' : '최적화됨',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: result.savedPercent > 0 ? Colors.green.shade700 : Colors.blue.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        provider.compressedSizeText,
                        style: TextStyle(
                          color: result.savedPercent > 0 ? Colors.green.shade600 : Colors.blue.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // 개별 이미지 결과
            Text(
              '개별 이미지 결과',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: result.compressedFiles.length,
                itemBuilder: (context, index) {
                  final compressedFile = result.compressedFiles[index];
                  final originalFile = provider.state.selectedImages[index];
                  
                  return Container(
                    margin: const EdgeInsets.only(right: 12),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => _showImagePreview(compressedFile),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              compressedFile,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _formatFileSize(compressedFile.lengthSync()),
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  bool _willConvertFormat(String format) {
    const convertFormats = ['HEIC', 'HEIF', 'RAW', 'CR2', 'NEF', 'ARW', 'DNG'];
    return convertFormats.contains(format.toUpperCase());
  }

  String _getOutputFormat(String format) {
    const convertFormats = ['HEIC', 'HEIF', 'RAW', 'CR2', 'NEF', 'ARW', 'DNG'];
    return convertFormats.contains(format.toUpperCase()) ? 'JPEG' : format;
  }

  String _getConversionMessage(String format) {
    switch (format.toUpperCase()) {
      case 'HEIC':
      case 'HEIF':
        return '호환성을 위해 JPEG로 변환됩니다';
      case 'RAW':
      case 'CR2':
      case 'NEF':
      case 'ARW':
      case 'DNG':
        return '용량 절약을 위해 JPEG로 변환됩니다';
      default:
        return '원본 형식으로 압축됩니다';
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<String> _getImageResolution(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image != null) {
        return '${image.width} × ${image.height}';
      }
    } catch (e) {
      // 이미지 디코딩 실패
    }
    return '알 수 없음';
  }
}