import 'package:flutter/material.dart';

import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../providers/note_providers.dart';

/// 手写涂鸦画板。
///
/// 设计要点：
/// 1. 笔迹以矢量点集保存，重开笔记仍可继续编辑（而不是烘焙成位图）；
/// 2. 书写时做抽稀，避免每移动一个像素就记一个点导致卡顿；
/// 3. 提供撤销与清空。
class DoodleCanvas extends StatefulWidget {
  const DoodleCanvas({
    super.key,
    required this.initialStrokes,
    required this.penColor,
    required this.penWidth,
    required this.onChanged,
  });

  final List<StrokeView> initialStrokes;
  final int penColor;
  final double penWidth;
  final ValueChanged<List<StrokeView>> onChanged;

  @override
  State<DoodleCanvas> createState() => _DoodleCanvasState();
}

class _DoodleCanvasState extends State<DoodleCanvas> {
  late List<StrokeView> _strokes;

  /// 当前正在画、尚未抬笔的这一笔。
  final List<Offset> _current = <Offset>[];

  @override
  void initState() {
    super.initState();
    _strokes = List<StrokeView>.of(widget.initialStrokes);
  }

  /// 距离上一个点太近就丢弃，避免笔迹点集过密。
  static const double _minPointDistance = 1.6;

  /// 每次笔迹变化自增。
  ///
  /// 之所以不靠"列表换了新对象"来触发重绘：`[..._current, point]` 会在
  /// 每次手指移动时复制整个点集（一笔越长越慢，O(n^2)）。改为原地追加，
  /// 列表是同一个引用，CustomPainter 的 shouldRepaint 就靠这个版本号判断。
  int _revision = 0;

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _current
        ..clear()
        ..add(details.localPosition);
      _revision++;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final point = details.localPosition;
    if (_current.isEmpty) {
      setState(() {
        _current.add(point);
        _revision++;
      });
      return;
    }
    // 抽稀：太近的点不记录，既省内存也让笔画更顺滑。
    if ((point - _current.last).distance < _minPointDistance) return;
    setState(() {
      _current.add(point);
      _revision++;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_current.length < 2) {
      // 单击不算一笔
      setState(() {
        _current.clear();
        _revision++;
      });
      return;
    }
    final stroke = StrokeView(
      color: widget.penColor,
      width: widget.penWidth,
      points: List<Offset>.of(_current),
    );
    final next = <StrokeView>[..._strokes, stroke];
    setState(() {
      _strokes = next;
      _current.clear();
      _revision++;
    });
    widget.onChanged(next);
  }

  void _undo() {
    if (_strokes.isEmpty) return;
    final next = _strokes.sublist(0, _strokes.length - 1);
    setState(() => _strokes = next);
    widget.onChanged(next);
  }

  void _clear() {
    setState(() {
      _strokes = <StrokeView>[];
      _current.clear();
      _revision++;
    });
    widget.onChanged(const <StrokeView>[]);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.brush_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  context.t(AppText.doodleTitle),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _strokes.isEmpty ? null : _undo,
                  child: Text(
                    context.t(AppText.undo),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: _strokes.isEmpty ? null : _clear,
                  child: Text(
                    context.t(AppText.clearCanvas),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.divider.withValues(alpha: 0.6)),
          SizedBox(
            height: 260,
            // 用 GestureDetector 而不是 Listener：写画板不需要滚动竞争，
            // 但仍要放在可滚动区域内。
            child: GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: CustomPaint(
                size: Size.infinite,
                painter: _StrokePainter(
                  strokes: _strokes,
                  current: _current,
                  color: widget.penColor,
                  width: widget.penWidth,
                  revision: _revision,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 笔迹绘制器。
class _StrokePainter extends CustomPainter {
  _StrokePainter({
    required this.strokes,
    required this.current,
    required this.color,
    required this.width,
    required this.revision,
  });

  final List<StrokeView> strokes;

  /// 正在绘制中的这一笔。因为是原地追加，引用始终相同，
  /// 所以重绘判断要靠 [revision]。
  final List<Offset> current;

  final int color;
  final double width;
  final int revision;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Color(color)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    for (final stroke in strokes) {
      _drawPath(canvas, paint, stroke.points);
    }
    if (current.length > 1) {
      _drawPath(canvas, paint, current);
    }
  }

  void _drawPath(Canvas canvas, Paint paint, List<Offset> points) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_StrokePainter old) =>
      old.strokes != strokes ||
      old.revision != revision ||
      old.color != color ||
      old.width != width;
}
