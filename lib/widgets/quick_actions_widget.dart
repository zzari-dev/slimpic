import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/app_provider.dart';

class QuickActionsWidget extends StatelessWidget {
  final AppProvider provider;

  const QuickActionsWidget({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flash_on, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '빠른 작업',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.5,
              children: [
                _buildQuickAction(
                  context,
                  icon: Icons.camera_alt,
                  title: '카메라',
                  subtitle: '촬영 후 압축',
                  onTap: () => _takePhoto(context),
                ),
                _buildQuickAction(
                  context,
                  icon: Icons.folder,
                  title: '폴더',
                  subtitle: '폴더 전체 압축',
                  onTap: () => _pickFolder(context),
                ),
                _buildQuickAction(
                  context,
                  icon: Icons.auto_awesome,
                  title: '스마트 압축',
                  subtitle: '자동 최적화',
                  onTap: () => _smartCompress(context),
                ),
                _buildQuickAction(
                  context,
                  icon: Icons.batch_prediction,
                  title: '배치 처리',
                  subtitle: '대량 압축',
                  onTap: () => _batchProcess(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _takePhoto(BuildContext context) {
    // 카메라 촬영 후 압축 기능
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('카메라 기능은 곧 추가될 예정입니다')),
    );
  }

  void _pickFolder(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.image,
      );
      
      if (result != null && result.files.isNotEmpty) {
        // 폴더의 모든 이미지 선택 처리
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${result.files.length}개 파일이 선택되었습니다')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('폴더 선택 중 오류가 발생했습니다')),
      );
    }
  }

  void _smartCompress(BuildContext context) {
    // 스마트 압축 (AI 기반 자동 설정)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('스마트 압축 기능은 곧 추가될 예정입니다')),
    );
  }

  void _batchProcess(BuildContext context) {
    // 배치 처리 모드
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('배치 처리 기능은 곧 추가될 예정입니다')),
    );
  }
}