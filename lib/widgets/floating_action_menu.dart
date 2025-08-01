import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';

class FloatingActionMenu extends StatefulWidget {
  final VoidCallback onSingleSelect;
  final VoidCallback onMultiSelect;
  final VoidCallback onCamera;
  final VoidCallback onFolder;

  const FloatingActionMenu({
    super.key,
    required this.onSingleSelect,
    required this.onMultiSelect,
    required this.onCamera,
    required this.onFolder,
  });

  @override
  State<FloatingActionMenu> createState() => _FloatingActionMenuState();
}

class _FloatingActionMenuState extends State<FloatingActionMenu>
    with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 0.75).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggle() async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: 50);
    }
    
    setState(() => _isOpen = !_isOpen);
    if (_isOpen) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        // 배경 오버레이
        if (_isOpen)
          Positioned.fill(
            child: GestureDetector(
              onTap: _toggle,
              child: Container(
                color: Colors.black26,
              ),
            ),
          ),
        
        // 메뉴 아이템들
        ..._buildMenuItems(),
        
        // 메인 FAB
        FloatingActionButton(
          onPressed: _toggle,
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: AnimatedBuilder(
            animation: _rotationAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationAnimation.value * 2 * 3.14159,
                child: Icon(_isOpen ? Icons.close : Icons.add),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildMenuItems() {
    final items = [
      _FloatingMenuItem(
        icon: Icons.photo,
        label: '단일 선택',
        onTap: () {
          _toggle();
          widget.onSingleSelect();
        },
        color: Colors.blue,
        offset: const Offset(0, -70),
      ),
      _FloatingMenuItem(
        icon: Icons.photo_library,
        label: '다중 선택',
        onTap: () {
          _toggle();
          widget.onMultiSelect();
        },
        color: Colors.green,
        offset: const Offset(0, -140),
      ),
      _FloatingMenuItem(
        icon: Icons.camera_alt,
        label: '카메라',
        onTap: () {
          _toggle();
          widget.onCamera();
        },
        color: Colors.orange,
        offset: const Offset(-70, -70),
      ),
      _FloatingMenuItem(
        icon: Icons.folder,
        label: '폴더',
        onTap: () {
          _toggle();
          widget.onFolder();
        },
        color: Colors.purple,
        offset: const Offset(-70, -140),
      ),
    ];

    return items.map((item) {
      return AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: item.offset * _scaleAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: item,
            ),
          );
        },
      );
    }).toList();
  }
}

class _FloatingMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Offset offset;

  const _FloatingMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    required this.offset,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        FloatingActionButton.small(
          onPressed: onTap,
          backgroundColor: color,
          heroTag: label,
          child: Icon(icon, color: Colors.white),
        ),
      ],
    );
  }
}