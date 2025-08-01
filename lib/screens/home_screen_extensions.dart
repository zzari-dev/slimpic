import 'package:flutter/material.dart';
import '../models/compression_presets.dart';
import '../providers/app_provider.dart';

extension HomeScreenExtensions on State {
  Widget buildPresetSelector(AppProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '압축 프리셋',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: CompressionPreset.values.where((p) => p != CompressionPreset.custom).map((preset) {
            final isSelected = _getSelectedPreset(provider) == preset;
            return GestureDetector(
              onTap: () => _applyPreset(provider, preset),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Theme.of(context).colorScheme.primary : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      CompressionPresets.getPresetName(preset),
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey.shade800,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CompressionPresets.getPresetDescription(preset),
                      style: TextStyle(
                        color: isSelected ? Colors.white70 : Colors.grey.shade600,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget buildResolutionSettings(AppProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '해상도 설정',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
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
                        Text('너비', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        const SizedBox(height: 4),
                        TextFormField(
                          initialValue: provider.state.settings.targetWidth?.toString() ?? '',
                          decoration: const InputDecoration(
                            hintText: '자동',
                            suffixText: 'px',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final width = int.tryParse(value);
                            provider.updateSettings(
                              provider.state.settings.copyWith(targetWidth: width),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('높이', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                        const SizedBox(height: 4),
                        TextFormField(
                          initialValue: provider.state.settings.targetHeight?.toString() ?? '',
                          decoration: const InputDecoration(
                            hintText: '자동',
                            suffixText: 'px',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            final height = int.tryParse(value);
                            provider.updateSettings(
                              provider.state.settings.copyWith(targetHeight: height),
                            );
                          },
                        ),
                      ],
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
                  const SizedBox(width: 8),
                  Text(
                    '비율 유지',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  CompressionPreset? _getSelectedPreset(AppProvider provider) {
    final settings = provider.state.settings;
    for (final preset in CompressionPreset.values) {
      if (preset == CompressionPreset.custom) continue;
      final presetSettings = CompressionPresets.presets[preset]!;
      if (presetSettings.quality == settings.quality &&
          presetSettings.outputFormat == settings.outputFormat &&
          presetSettings.targetWidth == settings.targetWidth) {
        return preset;
      }
    }
    return null;
  }

  void _applyPreset(AppProvider provider, CompressionPreset preset) {
    final presetSettings = CompressionPresets.presets[preset]!;
    provider.updateSettings(presetSettings);
  }
}