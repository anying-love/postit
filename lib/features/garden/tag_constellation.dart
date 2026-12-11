import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/tag.dart';
import '../../data/models/tag_link.dart';
import 'garden_widgets.dart';

/// 星图里一个标签气泡的最终布局。
class TagBubble {
  const TagBubble({
    required this.tagId,
    required this.label,
    required this.center,
    required this.radius,
    required this.colorIndex,
  });

  final String tagId;
  final String label;
  final Offset center;
  final double radius;
  final int colorIndex;

  TagBubble move(Offset delta) => TagBubble(
    tagId: tagId,
    label: label,
    center: center + delta,
    radius: radius,
    colorIndex: colorIndex,
  );

  /// 保证气泡完整落在画布内。
  TagBubble clampTo(Size size) {
    double clampAxis(double value, double extent) {
      final min = radius;
      final max = extent - radius;
      if (max < min) return extent / 2;
      return value.clamp(min, max).toDouble();
    }

    return TagBubble(
      tagId: tagId,
      label: label,
      center: Offset(
        clampAxis(center.dx, size.width),
        clampAxis(center.dy, size.height),
      ),
      radius: radius,
      colorIndex: colorIndex,
    );
  }
}

/// 纯函数：按使用次数决定气泡大小，用黄金角螺旋铺开，再做碰撞松弛。
///
/// 拆出来是为了能在测试里验证"不重叠、不出界、确定性"。
List<TagBubble> layoutTagBubbles({
  required List<Tag> tags,
  required Map<String, int> usage,
  required Size size,
  required int Function(String tagId) colorIndexOf,
}) {
  if (tags.isEmpty || size.width <= 0 || size.height <= 0) {
    return const <TagBubble>[];
  }

  final sorted = List<Tag>.of(tags)
    ..sort((a, b) {
      final byCount = (usage[b.id] ?? 0).compareTo(usage[a.id] ?? 0);
      return byCount != 0 ? byCount : a.name.compareTo(b.name);
    });

  final maxCount = sorted.fold<int>(
    0,
    (max, tag) => math.max(max, usage[tag.id] ?? 0),
  );
  final center = Offset(size.width / 2, size.height / 2);
  final maxOrbit = math.max(0.0, math.min(size.width, size.height) / 2 - 32);

  var bubbles = <TagBubble>[
    for (var i = 0; i < sorted.length; i++)
      () {
        final tag = sorted[i];
        final count = usage[tag.id] ?? 0;
        final ratio = maxCount == 0 ? 0.0 : count / maxCount;
        final angle = i * 2.399963229728653; // 黄金角
        final orbit = sorted.length == 1
            ? 0.0
            : math.sqrt((i + 0.5) / sorted.length) * maxOrbit;
        return TagBubble(
          tagId: tag.id,
          label: tag.name,
          center:
              center + Offset(math.cos(angle) * orbit, math.sin(angle) * orbit),
          radius: 17 + ratio * 19,
          colorIndex: colorIndexOf(tag.id),
        );
      }(),
  ];

  // 简单的两两排斥，让气泡不叠在一起。
  for (var iteration = 0; iteration < 30; iteration++) {
    for (var i = 0; i < bubbles.length; i++) {
      for (var j = i + 1; j < bubbles.length; j++) {
        final a = bubbles[i];
        final b = bubbles[j];
        final delta = b.center - a.center;
        final distance = delta.distance;
        final minDistance = a.radius + b.radius + 4;
        if (distance < 0.001) {
          bubbles[j] = b.move(const Offset(1, 0));
          continue;
        }
        if (distance < minDistance) {
          final push = (minDistance - distance) / 2;
          final direction = delta / distance;
          bubbles[i] = a.move(-direction * push);
          bubbles[j] = b.move(direction * push);
        }
      }
    }
  }

  return <TagBubble>[for (final bubble in bubbles) bubble.clampTo(size)];
}

/// 标签星图：气泡大小 = 使用次数，连线 = 同时出现。
class TagConstellation extends StatefulWidget {
  const TagConstellation({
    super.key,
    required this.tags,
    required this.usage,
    required this.links,
  });

  final List<Tag> tags;
  final Map<String, int> usage;
  final List<TagLink> links;

  @override
  State<TagConstellation> createState() => _TagConstellationState();
}

class _TagConstellationState extends State<TagConstellation> {
  static const double _height = 240;

  String? _selected;

  /// 用名称的稳定散列分配颜色，同一标签永远是同一色。
  static int _colorIndexOf(String name) {
    var hash = 0;
    for (final unit in name.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return hash % PaperPalette.tagColors.length;
  }

  @override
  Widget build(BuildContext context) {
    return GardenSection(
      title: context.t(AppText.tagGardenTitle),
      child: widget.tags.isEmpty
          ? SizedBox(
              height: 120,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.spa_outlined,
                      size: 30,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.t(AppText.tagGardenEmpty),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SizedBox(
              height: _height,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bubbles = layoutTagBubbles(
                    tags: widget.tags,
                    usage: widget.usage,
                    size: Size(constraints.maxWidth, _height),
                    colorIndexOf: _colorIndexOf,
                  );
                  final byId = <String, TagBubble>{
                    for (final bubble in bubbles) bubble.tagId: bubble,
                  };
                  final connected = <String>{
                    if (_selected != null)
                      for (final link in widget.links)
                        if (link.a == _selected)
                          link.b
                        else if (link.b == _selected)
                          link.a,
                  };

                  return GestureDetector(
                    onTap: () => setState(() => _selected = null),
                    child: Stack(
                      children: <Widget>[
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _LinkPainter(
                              links: widget.links,
                              bubbles: byId,
                              selected: _selected,
                            ),
                          ),
                        ),
                        for (final bubble in bubbles)
                          Positioned(
                            left: bubble.center.dx - bubble.radius,
                            top: bubble.center.dy - bubble.radius,
                            child: _Bubble(
                              bubble: bubble,
                              selected: _selected == bubble.tagId,
                              dimmed:
                                  _selected != null &&
                                  _selected != bubble.tagId &&
                                  !connected.contains(bubble.tagId),
                              onTap: () => setState(
                                () => _selected = _selected == bubble.tagId
                                    ? null
                                    : bubble.tagId,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.bubble,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  final TagBubble bubble;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = PaperPalette.tag(bubble.colorIndex);
    final size = bubble.radius * 2;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: dimmed ? 0.32 : 1,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: selected ? 0.55 : 0.28),
            border: Border.all(
              color: color.withValues(alpha: selected ? 0.95 : 0.55),
              width: selected ? 1.8 : 1,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: color.withValues(alpha: selected ? 0.35 : 0.12),
                blurRadius: selected ? 10 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: bubble.radius * 0.3),
            child: Text(
              bubble.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: (bubble.radius * 0.42).clamp(9, 12),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinkPainter extends CustomPainter {
  _LinkPainter({
    required this.links,
    required this.bubbles,
    required this.selected,
  });

  final List<TagLink> links;
  final Map<String, TagBubble> bubbles;
  final String? selected;

  @override
  void paint(Canvas canvas, Size size) {
    for (final link in links) {
      final a = bubbles[link.a];
      final b = bubbles[link.b];
      if (a == null || b == null) continue;
      final highlighted =
          selected != null && (link.a == selected || link.b == selected);
      final paint = Paint()
        ..color = AppColors.textSecondary.withValues(
          alpha: selected == null ? 0.12 : (highlighted ? 0.32 : 0.05),
        )
        ..strokeWidth = 0.8 + math.min(link.weight, 4) * 0.35
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(a.center, b.center, paint);
    }
  }

  @override
  bool shouldRepaint(_LinkPainter old) =>
      old.selected != selected || old.links != links;
}
