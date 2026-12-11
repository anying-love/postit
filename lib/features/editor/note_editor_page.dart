import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_utils.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/note_decorations.dart';
import '../../core/widgets/paper_widgets.dart';
import '../../data/models/note_decoration.dart';
import '../../data/models/note_image.dart';
import '../../data/models/stroke.dart';
import '../../providers/app_providers.dart';
import '../../providers/note_providers.dart';
import '../../providers/settings_providers.dart';
import 'decoration_picker.dart';
import 'doodle_canvas.dart';
import 'editor_widgets.dart';

/// 无边框输入框样式：用于便签纸上的标题与正文。
InputDecoration _plainInput(String hint) => InputDecoration(
  hintText: hint,
  filled: false,
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  contentPadding: EdgeInsets.zero,
  isDense: true,
);

/// 笔记编辑页。
///
/// 顶部：返回 / 置顶 / 收藏 / 删除
/// 中部：便签纸（标题 + 正文 + 图片 + 标签 + 贴纸）+ 涂鸦画板
/// 底部：字体 / 图片 / 手写 / 贴纸 / 纸色 / 保存
class NoteEditorPage extends ConsumerStatefulWidget {
  const NoteEditorPage({super.key, required this.noteId});

  final String noteId;

  @override
  ConsumerState<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends ConsumerState<NoteEditorPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  bool _initialized = false;

  /// 有未保存的修改时，返回要先确认。
  bool _dirty = false;

  bool _drawing = false;
  List<StrokeView> _strokes = <StrokeView>[];
  List<NoteDecoration> _decorations = <NoteDecoration>[];

  /// 系统相册 / 相机选择器。
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_onTextChanged);
    _bodyController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    // 填充初始内容时不算修改。
    if (!_initialized || _dirty) return;
    setState(() => _dirty = true);
  }

  /// 首次拿到数据时填充编辑器，避免后续重建覆盖用户输入。
  void _syncOnce(NoteDetail detail) {
    if (_initialized) return;
    _titleController.text = detail.note.title;
    _bodyController.text = detail.note.body;
    _strokes = detail.strokes;
    _decorations = detail.note.decorations;
    _initialized = true;
  }

  Future<void> _toggleFavorite() async {
    final detail = ref.read(noteDetailProvider(widget.noteId)).value;
    if (detail == null) return;
    await ref.read(notesProvider.notifier).toggleFavorite(detail.note);
    ref.invalidate(noteDetailProvider(widget.noteId));
  }

  Future<void> _togglePinned() async {
    final detail = ref.read(noteDetailProvider(widget.noteId)).value;
    if (detail == null) return;
    await ref.read(notesProvider.notifier).togglePinned(detail.note);
    ref.invalidate(noteDetailProvider(widget.noteId));
  }

  Future<void> _deleteNote() async {
    final detail = ref.read(noteDetailProvider(widget.noteId)).value;
    if (detail == null) return;
    await ref.read(notesProvider.notifier).softDelete(detail.note);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    final detail = ref.read(noteDetailProvider(widget.noteId)).value;
    if (detail == null) return;

    await ref
        .read(notesProvider.notifier)
        .save(
          detail.note.copyWith(
            title: _titleController.text,
            body: _bodyController.text,
            decorations: _decorations,
          ),
        );
    await _saveStrokes();
    ref.invalidate(noteDetailProvider(widget.noteId));

    if (!mounted) return;
    setState(() => _dirty = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已保存'), duration: Duration(seconds: 1)),
    );
  }

  /// 笔迹整体覆盖保存（笔迹少、且需要可再编辑，不做增量 diff）。
  Future<void> _saveStrokes() async {
    final repo = ref.read(noteRepositoryProvider);
    await repo.saveStrokes(widget.noteId, <Stroke>[
      for (var i = 0; i < _strokes.length; i++)
        Stroke(
          id: '${widget.noteId}_s$i',
          noteId: widget.noteId,
          colorValue: _strokes[i].color,
          width: _strokes[i].width,
          points: _strokes[i].points,
          createdAt: nowMs(),
        ),
    ]);
  }

  /// 顶部返回：有未保存内容时先确认。
  Future<void> _requestClose() async {
    if (!_dirty) {
      Navigator.of(context).pop();
      return;
    }
    await _confirmDiscardAndPop();
  }

  Future<void> _confirmDiscardAndPop() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('放弃未保存的修改？'),
        content: const Text('返回后，这次的文字、贴纸和笔迹修改都会丢失。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('继续编辑'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('放弃'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _decorate() async {
    final next = await showDecorationPicker(context, _decorations);
    if (next == null || !mounted) return;
    setState(() {
      _decorations = next;
      _dirty = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(noteDetailProvider(widget.noteId));
    final editorFont =
        ref.watch(settingsProvider).value?.editorFont ?? 'system';

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _confirmDiscardAndPop();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: detailAsync.when(
            data: (detail) {
              _syncOnce(detail);
              final note = detail.note;
              return Column(
                children: <Widget>[
                  EditorTopBar(
                    pinned: note.isPinned,
                    favorite: note.isFavorite,
                    onBack: _requestClose,
                    onPin: _togglePinned,
                    onFavorite: _toggleFavorite,
                    onDelete: _deleteNote,
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: <Widget>[
                        StickyPaper(
                          colorIndex: note.paperColor,
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                          overlay: NoteDecorationLayer(
                            decorations: _decorations,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              TextField(
                                controller: _titleController,
                                style: AppTheme.noteTextStyle(
                                  note.fontFamily,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: PaperPalette.inkOn,
                                ),
                                decoration: _plainInput('标题...'),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _bodyController,
                                maxLines: null,
                                minLines: 6,
                                style: AppTheme.noteTextStyle(
                                  note.fontFamily,
                                  fontSize: 15,
                                  color: PaperPalette.inkOn,
                                ),
                                decoration: _plainInput('写点什么吧...'),
                              ),
                              if (detail.images.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 16),
                                for (final path in detail.images)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: NoteImageTile(
                                      path: path,
                                      onRemove: () => _removeImage(path),
                                    ),
                                  ),
                              ],
                              if (detail.tags.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: detail.tags
                                      .map(
                                        (t) => TagChip(
                                          label: t.name,
                                          colorIndex: t.color,
                                          compact: true,
                                        ),
                                      )
                                      .toList(growable: false),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_drawing)
                          DoodleCanvas(
                            initialStrokes: _strokes,
                            penColor: 0xFF3D3226,
                            penWidth: 3,
                            onChanged: (s) => setState(() {
                              _strokes = s;
                              _dirty = true;
                            }),
                          )
                        else
                          DoodlePlaceholder(
                            onTap: () => setState(() => _drawing = true),
                          ),
                      ],
                    ),
                  ),
                  EditorToolBar(
                    drawing: _drawing,
                    onToggleDrawing: () => setState(() => _drawing = !_drawing),
                    onPickFont: () => _pickFont(context, editorFont),
                    onPickPaper: () => _pickPaper(context, note.paperColor),
                    onAddImage: () => _addImage(context),
                    onDecorate: _decorate,
                    onSave: _save,
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(child: Text('笔记不存在')),
          ),
        ),
      ),
    );
  }

  Future<void> _pickFont(BuildContext context, String current) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: <Widget>[
            for (final option in AppFontFamilies.options)
              ListTile(
                title: Text(
                  option.label,
                  style: AppTheme.noteTextStyle(option.family, fontSize: 16),
                ),
                subtitle: Text(option.hint),
                trailing: option.family == current
                    ? const Icon(Icons.check_rounded, size: 18)
                    : null,
                onTap: () => Navigator.of(ctx).pop(option.family),
              ),
          ],
        ),
      ),
    );
    if (chosen == null) return;
    final detail = ref.read(noteDetailProvider(widget.noteId)).value;
    if (detail == null) return;
    await ref.read(settingsProvider.notifier).setEditorFont(chosen);
    await ref
        .read(notesProvider.notifier)
        .save(detail.note.copyWith(fontFamily: chosen));
    ref.invalidate(noteDetailProvider(widget.noteId));
  }

  Future<void> _pickPaper(BuildContext context, int currentColor) async {
    final chosen = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                '选择便签纸色',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  for (var i = 0; i < PaperPalette.colors.length; i++)
                    GestureDetector(
                      onTap: () => Navigator.of(ctx).pop(i),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: PaperPalette.paper(i),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: currentColor == i
                                ? AppColors.textPrimary
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null) return;
    final detail = ref.read(noteDetailProvider(widget.noteId)).value;
    if (detail == null) return;
    await ref
        .read(notesProvider.notifier)
        .save(detail.note.copyWith(paperColor: chosen));
    ref.invalidate(noteDetailProvider(widget.noteId));
  }

  /// 插入图片：先选来源（相册 / 拍照），再把文件复制进应用沙盒并登记到数据库。
  Future<void> _addImage(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('从相册选择'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('拍照'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    final picked = await _picker.pickImage(
      source: source,
      // 限制最长边 1600，兼顾清晰度与体积。
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (picked == null) return;

    // 读取并复制进沙盒，避免原图被用户删除后笔记里出现坏图。
    final bytes = await picked.readAsBytes();
    final repo = ref.read(noteRepositoryProvider);
    final media = ref.read(mediaRepositoryProvider);
    final relPath = await media.save(
      bytes,
      widget.noteId,
      extension: _extOf(picked.path),
    );

    final existing = await repo.imagesOf(widget.noteId);
    await repo.addImage(
      NoteImage(
        id: 'img-${const Uuid().v4()}',
        noteId: widget.noteId,
        relPath: relPath,
        sortOrder: existing.length,
        createdAt: nowMs(),
      ),
    );

    ref.invalidate(noteDetailProvider(widget.noteId));
  }

  /// 从文件名推断扩展名，默认按 jpg 处理。
  String _extOf(String path) {
    final dot = path.lastIndexOf('.');
    if (dot < 0 || dot == path.length - 1) return 'jpg';
    return path.substring(dot + 1).toLowerCase();
  }

  /// 删除一张已插入的图片（同时删掉沙盒里的文件）。
  /// [absPath] 是详情页给出的绝对路径，这里反查对应的相对路径记录。
  Future<void> _removeImage(String absPath) async {
    final repo = ref.read(noteRepositoryProvider);
    final media = ref.read(mediaRepositoryProvider);
    final images = await repo.imagesOf(widget.noteId);
    for (final img in images) {
      if (await media.resolve(img.relPath) == absPath) {
        await repo.removeImage(img.id);
        await media.delete(img.relPath);
        break;
      }
    }
    ref.invalidate(noteDetailProvider(widget.noteId));
  }
}
