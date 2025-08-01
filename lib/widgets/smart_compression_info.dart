import 'package:flutter/material.dart';

class SmartCompressionInfo extends StatelessWidget {
  const SmartCompressionInfo({super.key});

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
                Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '스마트 압축 기능',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoItem(
              Icons.smart_toy,
              '자동 최적화',
              '이미 최적화된 이미지는 원본 유지',
              Colors.blue,
            ),
            const SizedBox(height: 8),
            _buildInfoItem(
              Icons.photo_size_select_small,
              '작은 이미지 보호',
              '10KB 이하 또는 800x600 이하는 압축 생략',
              Colors.orange,
            ),
            const SizedBox(height: 8),
            _buildInfoItem(
              Icons.layers,
              '투명도 보존',
              'PNG 투명 배경이 많으면 원본 유지',
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String description, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}