import 'package:flutter/material.dart';

import '../../core/i18n/app_text.dart';
import '../../core/theme/app_palette.dart';
import '../../core/widgets/note_decorations.dart';
import '../../data/models/note_decoration.dart';

/// 打开贴纸与印章选择器。
///
/// 返回新的装饰列表；用户取消时返回 null。
Future<List<NoteDecoration>?> showDecorationPicker(
  BuildContext context,
  List<NoteDecoration> current,
) {
  return showModalBottomSheet<List<NoteDecoration>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (ctx) => _DecorationSheet(initial: current),
  );
}

class _DecorationSheet extends StatefulWidget {
  const _DecorationSheet({required this.initial});

  final List<NoteDecoration> initial;

  @override
  State<_DecorationSheet> createState() => _DecorationSheetState();
}

class _DecorationSheetState extends State<_DecorationSheet> {
  static int get _maxDecorations => DecorationSlot.values.length;

  late final List<NoteDecoration> _items;

  @override
  void initState() {
    super.initState();
    _items = List<NoteDecoration>.of(widget.initial);
  }

  DecorationSlot _freeSlot() {
    final used = _items.map((e) => e.slot).toSet();
    for (final slot in DecorationSlot.values) {
      if (!used.contains(slot)) return slot;
    }
    return DecorationSlot.topRight;
  }

  void _toggle(DecorationKind kind) {
    final index = _items.indexWhere((e) => e.kind == kind);
    setState(() {
      if (index >= 0) {
        _items.removeAt(index);
      } else if (_items.length < _maxDecorations) {
        _items.add(NoteDecoration(kind: kind, slot: _freeSlot()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height * 0.72),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Row(
                children: <Widget>[
                  Text(
                    context.t(AppText.decorationsTitle),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.t(
                      AppText.decorationCounter,
                      args: <String, String>{
                        'n': '${_items.length}',
                        'max': '$_maxDecorations',
                      },
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  if (_items.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(_items.clear),
                      child: Text(context.t(AppText.clear)),
                    ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const _SectionLabel(AppText.stickersSection),
                    _OptionGrid(
                      kinds: DecorationKind.values
                          .where((k) => !k.isStamp)
                          .toList(growable: false),
                      selected: _items.map((e) => e.kind).toSet(),
                      full: _items.length >= _maxDecorations,
                      onTap: _toggle,
                    ),
                    const SizedBox(height: 18),
                    const _SectionLabel(AppText.stampsSection),
                    _OptionGrid(
                      kinds: DecorationKind.values
                          .where((k) => k.isStamp)
                          .toList(growable: false),
                      selected: _items.map((e) => e.kind).toSet(),
                      full: _items.length >= _maxDecorations,
                      onTap: _toggle,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(_items),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: Text(context.t(AppText.done)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final AppText text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        context.t(text),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _OptionGrid extends StatelessWidget {
  const _OptionGrid({
    required this.kinds,
    required this.selected,
    required this.full,
    required this.onTap,
  });

  final List<DecorationKind> kinds;
  final Set<DecorationKind> selected;
  final bool full;
  final ValueChanged<DecorationKind> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        for (final kind in kinds)
          _OptionTile(
            kind: kind,
            selected: selected.contains(kind),
            enabled: selected.contains(kind) || !full,
            onTap: () => onTap(kind),
          ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.kind,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final DecorationKind kind;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = PaperPalette.tag(kind.index);
    return Opacity(
      opacity: enabled ? 1 : 0.35,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 78,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.18)
                : PaperPalette.paper(0).withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? accent : AppColors.divider,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                height: 28,
                child: Center(
                  child: NoteDecorationView(
                    decoration: NoteDecoration(
                      kind: kind,
                      slot: DecorationSlot.topRight,
                    ),
                    scale: 0.9,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.t(decorationLabelFor(kind.id)),
                style: TextStyle(
                  fontSize: 10.5,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
