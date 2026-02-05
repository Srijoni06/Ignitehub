import 'package:flutter/material.dart';

class AICaregiverAvatar extends StatefulWidget {
  const AICaregiverAvatar({super.key});

  @override
  State<AICaregiverAvatar> createState() => _AICaregiverAvatarState();
}

class _AICaregiverAvatarState extends State<AICaregiverAvatar>
    with TickerProviderStateMixin {
  late AnimationController _breathController;
  late AnimationController _blinkController;

  late Animation<double> _breathAnimation;
  late Animation<double> _blinkAnimation;

  @override
  void initState() {
    super.initState();

    // Breathing animation (slow & calming)
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _breathAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _breathController,
        curve: Curves.easeInOut,
      ),
    );

    // Eye blinking animation
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _blinkAnimation = Tween<double>(begin: 1.0, end: 0.1).animate(
      CurvedAnimation(
        parent: _blinkController,
        curve: Curves.easeInOut,
      ),
    );

    _startBlinking();
  }

  void _startBlinking() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 4));
      await _blinkController.forward();
      await _blinkController.reverse();
    }
  }

  @override
  void dispose() {
    _breathController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _breathAnimation,
      child: Container(
        height: 240,
        width: 240,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [
              Color(0xFF6C63FF),
              Color(0xFF9D9AFF),
              Color(0xFFC7C5FF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Eyes
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _eye(),
                  const SizedBox(width: 16),
                  _eye(),
                ],
              ),
              const SizedBox(height: 16),

              // Mouth (neutral & friendly)
              Container(
                width: 40,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eye() {
    return AnimatedBuilder(
      animation: _blinkAnimation,
      builder: (_, __) {
        return Container(
          width: 16,
          height: 16 * _blinkAnimation.value,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        );
      },
    );
  }
}
