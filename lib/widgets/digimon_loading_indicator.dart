import 'package:flutter/material.dart';

class DigimonLoadingIndicator extends StatefulWidget {
  const DigimonLoadingIndicator({
    super.key,
    this.message,
  });

  final String? message;

  @override
  State<DigimonLoadingIndicator> createState() =>
      _DigimonLoadingIndicatorState();
}

class _DigimonLoadingIndicatorState extends State<DigimonLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 9000),
    )..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.08).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 144,
          height: 144,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const CircularProgressIndicator(
                strokeWidth: 4,
                backgroundColor: Color(0x33FFA726),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color(0xFFFF6B00),
                ),
              ),
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFA726),
                        Color(0xFFFF6B00),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF6B00).withValues(alpha: 0.45),
                        blurRadius: 24,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.bolt,
                    color: Colors.white,
                    size: 44,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (message != null && message.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}
