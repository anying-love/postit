import 'package:flutter/material.dart';

import '../../data/models/note_decoration.dart';
import '../i18n/app_text.dart';
import '../theme/app_palette.dart';

/// 把 [DecorationSlot] 映射到屏幕位置与一点随手贴的旋转角。
extension DecorationSlotLayout on DecorationSlot {
  Alignment get alignment => switch (this) {
    DecorationSlot.topLeft => Alignment.topLeft,
    DecorationSlot.topRight => Alignment.topRight,
    DecorationSlot.bottomLeft => Alignment.bottomLeft,
    DecorationSlot.bottomRight => Alignment.bottomRight,
    DecorationSlot.topCenter => Alignment.topCenter,
    DecorationSlot.bottomCenter => Alignment.bottomCenter,
  };

  double get rotation => switch (this) {
    DecorationSlot.topLeft => -0.16,
    DecorationSlot.topRight => 0.14,
    DecorationSlot.bottomLeft => 0.12,
    DecorationSlot.bottomRight => -0.13,
    DecorationSlot.topCenter => -0.05,
    DecorationSlot.bottomCenter => 0.05,
  };
}

/// 单枚装饰。贴纸是 emoji，印章是带边框的半透明文字戳。
class NoteDecorationView extends StatelessWidget {
  const NoteDecorationView({
    super.key,
    required this.decoration,
    this.scale = 1,
  });

  final NoteDecoration decoration;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final kind = decoration.kind;
    final content = kind.isStamp
        ? _Stamp(kind: kind, scale: scale)
        : _Sticker(kind: kind, scale: scale);
    return Transform.rotate(angle: decoration.slot.rotation, child: content);
  }
}

class _Sticker extends StatelessWidget {
  const _Sticker({required this.kind, required this.scale});

  final DecorationKind kind;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Text(
      kind.emoji ?? '⭐',
      style: TextStyle(
        fontSize: 26 * scale,
        height: 1,
        shadows: <Shadow>[
          Shadow(
            color: AppColors.shadow,
            blurRadius: 3 * scale,
            offset: Offset(0, 1.5 * scale),
          ),
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.kind, required this.scale});

  final DecorationKind kind;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final color = PaperPalette.tag(kind.index);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5 * scale, vertical: 2 * scale),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        border: Border.all(color: color.withValues(alpha: 0.75), width: 1.4),
        borderRadius: BorderRadius.circular(3 * scale),
      ),
      child: Text(
        context.t(decorationLabelFor(kind.id)),
        style: TextStyle(
          fontSize: 9.5 * scale,
          height: 1.2,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
          color: color.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

/// 铺在便签纸上的一层装饰。
///
/// 放在 `Positioned.fill` 里使用；自身不拦截手势，输入框仍然可点。
class NoteDecorationLayer extends StatelessWidget {
  const NoteDecorationLayer({
    super.key,
    required this.decorations,
    this.scale = 1,
  });

  final List<NoteDecoration> decorations;
  final double scale;

  @override
  Widget build(BuildContext context) {
    if (decorations.isEmpty) return const SizedBox.shrink();
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          for (final decoration in decorations)
            Align(
              alignment: decoration.slot.alignment,
              child: Padding(
                padding: EdgeInsets.all(7 * scale),
                child: NoteDecorationView(decoration: decoration, scale: scale),
              ),
            ),
        ],
      ),
    );
  }
}
