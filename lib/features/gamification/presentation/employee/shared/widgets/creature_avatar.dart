import 'package:flutter/material.dart';

/// 小生物 emoji 頭像：上下浮動的待機動畫，可疊加服裝 emoji
class CreatureAvatar extends StatefulWidget {
  const CreatureAvatar({
    super.key,
    required this.emoji,
    this.accessoryEmoji,
    this.size = 56,
    this.backgroundColor,
  });

  final String emoji;
  final String? accessoryEmoji;
  final double size;
  final Color? backgroundColor;

  @override
  State<CreatureAvatar> createState() => _CreatureAvatarState();
}

class _CreatureAvatarState extends State<CreatureAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  late final Animation<double> _bob = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.size * 1.5;

    return Container(
      width: box,
      height: box,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        shape: BoxShape.circle,
      ),
      child: AnimatedBuilder(
        animation: _bob,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, -widget.size * 0.08 * _bob.value),
          child: child,
        ),
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Text(widget.emoji, style: TextStyle(fontSize: widget.size)),
            if (widget.accessoryEmoji != null)
              Positioned(
                top: box * 0.02,
                child: Text(
                  widget.accessoryEmoji!,
                  style: TextStyle(fontSize: widget.size * 0.5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
