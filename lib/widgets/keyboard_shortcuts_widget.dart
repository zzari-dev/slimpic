import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class KeyboardShortcutsWidget extends StatefulWidget {
  final VoidCallback onSingleSelect;
  // final VoidCallback onMultipleSelect; // 다중 선택 기능 비활성화
  final VoidCallback onCompress;
  final Widget child;

  const KeyboardShortcutsWidget({
    super.key,
    required this.onSingleSelect,
    // required this.onMultipleSelect, // 다중 선택 기능 비활성화
    required this.onCompress,
    required this.child,
  });

  @override
  State<KeyboardShortcutsWidget> createState() => _KeyboardShortcutsWidgetState();
}

class _KeyboardShortcutsWidgetState extends State<KeyboardShortcutsWidget> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: widget.child,
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      // Ctrl+O: 단일 선택
      if (event.logicalKey == LogicalKeyboardKey.keyO && 
          HardwareKeyboard.instance.isControlPressed) {
        widget.onSingleSelect();
        return KeyEventResult.handled;
      }
      
      // Ctrl+Shift+O: 다중 선택 (비활성화)
      // if (event.logicalKey == LogicalKeyboardKey.keyO && 
      //     HardwareKeyboard.instance.isControlPressed &&
      //     HardwareKeyboard.instance.isShiftPressed) {
      //   widget.onMultipleSelect();
      //   return KeyEventResult.handled;
      // }
      
      // Ctrl+Enter: 압축 시작
      if (event.logicalKey == LogicalKeyboardKey.enter && 
          HardwareKeyboard.instance.isControlPressed) {
        widget.onCompress();
        return KeyEventResult.handled;
      }
      
      // F1: 도움말
      if (event.logicalKey == LogicalKeyboardKey.f1) {
        _showShortcutsHelp();
        return KeyEventResult.handled;
      }
    }
    
    return KeyEventResult.ignored;
  }

  void _showShortcutsHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('키보드 단축키'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _ShortcutItem(shortcut: 'Ctrl + O', description: '이미지 선택'),
            // _ShortcutItem(shortcut: 'Ctrl + Shift + O', description: '다중 이미지 선택'), // 다중 선택 비활성화
            _ShortcutItem(shortcut: 'Ctrl + Enter', description: '압축 시작'),
            _ShortcutItem(shortcut: 'F1', description: '도움말 보기'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}

class _ShortcutItem extends StatelessWidget {
  final String shortcut;
  final String description;

  const _ShortcutItem({
    required this.shortcut,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              shortcut,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              description,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}