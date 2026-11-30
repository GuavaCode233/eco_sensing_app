import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/shop_item.dart';
import '../../../../providers/shop_provider.dart';

/// 頭像外圈：有裝備頭像框時以漸層圓環包住 [child]，否則原樣顯示
class FramedAvatar extends ConsumerWidget {
  const FramedAvatar({super.key, required this.child, this.ringWidth = 3});

  final Widget child;
  final double ringWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frame = ref.watch(equippedAvatarFrameProvider);
    return AvatarFrameRing(frame: frame, ringWidth: ringWidth, child: child);
  }
}

/// 依指定頭像框畫出漸層圓環；[frame] 為 null 時不畫（商店預覽也用這個）
class AvatarFrameRing extends StatelessWidget {
  const AvatarFrameRing({
    super.key,
    required this.frame,
    required this.child,
    this.ringWidth = 3,
  });

  final ShopItem? frame;
  final Widget child;
  final double ringWidth;

  @override
  Widget build(BuildContext context) {
    final frame = this.frame;
    if (frame == null || frame.colors.isEmpty) return child;
    final colors = [for (final c in frame.colors) Color(c)];

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: EdgeInsets.all(ringWidth),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(colors: [...colors, colors.first]),
          ),
          child: child,
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Text(frame.emoji, style: const TextStyle(fontSize: 14)),
        ),
      ],
    );
  }
}
