import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';

/// 所有可翻译的 UI 文案。新增文案时同时补齐中英文两张表；
/// `test/i18n_test.dart` 会检查是否有遗漏。
enum AppText {
  appTitle,
  appSlogan,
  untitledNote,

  // 通用动作
  cancel,
  delete,
  save,
  done,
  clear,
  undo,

  // 首页
  homeSearchHint,
  categories,
  recentNotes,
  viewAll,
  emptyNotesTitle,
  emptyNotesSubtitle,
  loadFailed,
  tryAgain,
  greetingMorning,
  greetingNoon,
  greetingAfternoon,
  greetingEvening,
  greetingNight,
  helloUser,
  friendName,

  // 笔记列表
  notesTitle,
  notesSearchHint,
  favoritesOnly,
  allCategories,
  deleteNoteTitle,
  deleteNoteBody,
  emptyListTitle,
  emptyListSubtitle,
  noResultsTitle,
  noResultsSubtitle,

  // 编辑器
  noteTitleHint,
  noteBodyHint,
  saved,
  discardTitle,
  discardBody,
  keepEditing,
  discard,
  noteMissing,
  paperPickerTitle,
  fromGallery,
  takePhoto,
  pin,
  favorite,
  toolImage,
  toolDraw,
  toolSticker,
  toolPaper,
  toolSave,
  doodleHint,
  doodleTitle,
  clearCanvas,

  // 贴纸与印章
  decorationsTitle,
  stickersSection,
  stampsSection,
  decorationCounter,
  decoStar,
  decoFlower,
  decoHeart,
  decoClover,
  decoSparkle,
  decoMoon,
  decoCloud,
  stampDone,
  stampImportant,
  stampIdea,
  stampTodo,
  stampRead,
  stampPin,

  // 个人中心
  myTags,
  noTagsHint,
  trash,
  settings,
  helpFeedback,
  editNickname,
  editSignature,
  nicknameHint,
  signatureHint,
  statNotes,
  statTags,
  statFavorites,
  defaultNickname,
  defaultSignature,

  // 设置
  settingsTitle,
  themeStyle,
  defaultPaperColor,
  languageSection,
  languageZh,
  languageEn,
  sceneSunny,
  sceneFresh,
  sceneYouth,
  sceneWarm,

  // 回收站
  emptyTrashTitle,
  emptyTrashBody,
  trashTitle,
  trashEmptyTitle,
  trashEmptySubtitle,
  deletedAt,
  restore,
  deleteForever,

  // 底部导航
  tabHome,
  tabCategories,
  tabProfile,
  newNote,

  // 分类
  categoryStudy,
  categoryLife,
  categoryTravel,
  categoryIdea,

  // 花园
  gardenTitle,
  gardenSubtitle,
  tagGardenTitle,
  tagGardenEmpty,
  moodCalendarTitle,
  moodTodayPrompt,
  moodPickerTitle,
  moodHappy,
  moodCalm,
  moodEnergetic,
  moodTired,
  moodSad,
  moodClear,
  monthlyRecapTitle,
  recapNotes,
  recapMoodDays,
  recapTopCategory,
  recapDominantMood,
  recapEmpty,
  recapQuote,
  weekdayMon,
  weekdayTue,
  weekdayWed,
  weekdayThu,
  weekdayFri,
  weekdaySat,
  weekdaySun,
  todayLabel,
}

/// 当前语言下的文案查询。
class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  String get languageCode => locale.languageCode == 'en' ? 'en' : 'zh';

  static AppStrings of(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings)!;

  /// 取一条文案；`{name}` 形式的占位符由 [args] 替换。
  String call(AppText key, {Map<String, String>? args}) {
    final table = languageCode == 'en' ? _en : _zh;
    var text = table[key] ?? _zh[key] ?? key.name;
    if (args != null) {
      for (final entry in args.entries) {
        text = text.replaceAll('{${entry.key}}', entry.value);
      }
    }
    return text;
  }

  /// 任一张表缺失的 key；测试用它保证翻译完整。
  static List<AppText> get missingTranslations => <AppText>[
    for (final key in AppText.values)
      if (!_zh.containsKey(key) || !_en.containsKey(key)) key,
  ];

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  static const Map<AppText, String> _zh = <AppText, String>{
    AppText.appTitle: 'Post-it 便利贴',
    AppText.appSlogan: '把生活和想法，贴在最重要的地方',
    AppText.untitledNote: '无标题笔记',
    AppText.cancel: '取消',
    AppText.delete: '删除',
    AppText.save: '保存',
    AppText.done: '完成',
    AppText.clear: '清空',
    AppText.undo: '撤销',
    AppText.homeSearchHint: '搜索笔记、标签、内容...',
    AppText.categories: '分类',
    AppText.recentNotes: '最近笔记',
    AppText.viewAll: '查看全部',
    AppText.emptyNotesTitle: '还没有笔记',
    AppText.emptyNotesSubtitle: '点击下方中间的 ➕\n写下第一个想法吧',
    AppText.loadFailed: '加载失败',
    AppText.tryAgain: '请稍后重试',
    AppText.greetingMorning: '早安呀，今天也要元气满满！',
    AppText.greetingNoon: '中午好呀，今天也要元气满满！',
    AppText.greetingAfternoon: '下午好呀，今天也要元气满满！',
    AppText.greetingEvening: '晚上好呀，今天也要元气满满！',
    AppText.greetingNight: '夜深了，注意休息。',
    AppText.helloUser: 'Hi, {name}!',
    AppText.friendName: '朋友',
    AppText.notesTitle: '笔记',
    AppText.notesSearchHint: '搜索笔记...',
    AppText.favoritesOnly: '只看收藏',
    AppText.allCategories: '全部',
    AppText.deleteNoteTitle: '删除这条笔记？',
    AppText.deleteNoteBody: '删除后会放进回收站，随时可以还原。',
    AppText.emptyListTitle: '这里还没有笔记',
    AppText.emptyListSubtitle: '换个分类看看，或点击 ➕ 新建一条',
    AppText.noResultsTitle: '没有找到相关笔记',
    AppText.noResultsSubtitle: '试试其它关键词',
    AppText.noteTitleHint: '标题...',
    AppText.noteBodyHint: '写点什么吧...',
    AppText.saved: '已保存',
    AppText.discardTitle: '放弃未保存的修改？',
    AppText.discardBody: '返回后，这次的文字、贴纸和笔迹修改都会丢失。',
    AppText.keepEditing: '继续编辑',
    AppText.discard: '放弃',
    AppText.noteMissing: '笔记不存在',
    AppText.paperPickerTitle: '选择便签纸色',
    AppText.fromGallery: '从相册选择',
    AppText.takePhoto: '拍照',
    AppText.pin: '置顶',
    AppText.favorite: '收藏',
    AppText.toolImage: '图片',
    AppText.toolDraw: '手写',
    AppText.toolSticker: '贴纸',
    AppText.toolPaper: '纸色',
    AppText.toolSave: '保存',
    AppText.doodleHint: '点击进入手写涂鸦',
    AppText.doodleTitle: '手写涂鸦',
    AppText.clearCanvas: '清空',
    AppText.decorationsTitle: '贴纸与印章',
    AppText.stickersSection: '贴纸',
    AppText.stampsSection: '印章',
    AppText.decorationCounter: '{n}/{max}',
    AppText.decoStar: '星星',
    AppText.decoFlower: '小花',
    AppText.decoHeart: '爱心',
    AppText.decoClover: '幸运草',
    AppText.decoSparkle: '闪光',
    AppText.decoMoon: '月亮',
    AppText.decoCloud: '云朵',
    AppText.stampDone: '已完成',
    AppText.stampImportant: '重要',
    AppText.stampIdea: '灵感',
    AppText.stampTodo: '待办',
    AppText.stampRead: '已读',
    AppText.stampPin: '置顶',
    AppText.myTags: '我的标签',
    AppText.noTagsHint: '还没有标签',
    AppText.trash: '回收站',
    AppText.settings: '设置',
    AppText.helpFeedback: '帮助与反馈',
    AppText.editNickname: '修改昵称',
    AppText.editSignature: '修改签名',
    AppText.nicknameHint: '昵称',
    AppText.signatureHint: '一句话签名',
    AppText.statNotes: '笔记',
    AppText.statTags: '标签',
    AppText.statFavorites: '收藏',
    AppText.defaultNickname: '小橘同学',
    AppText.defaultSignature: '生活很甜，慢慢靠近',
    AppText.settingsTitle: '设置',
    AppText.themeStyle: '主题风格',
    AppText.defaultPaperColor: '新建笔记的默认纸色',
    AppText.languageSection: '语言 / Language',
    AppText.languageZh: '简体中文',
    AppText.languageEn: 'English',
    AppText.sceneSunny: '阳光校园',
    AppText.sceneFresh: '清新治愈',
    AppText.sceneYouth: '青春活力',
    AppText.sceneWarm: '温暖陪伴',
    AppText.emptyTrashTitle: '清空回收站？',
    AppText.emptyTrashBody: '清空后无法恢复，请谨慎操作。',
    AppText.trashTitle: '回收站',
    AppText.trashEmptyTitle: '回收站是空的',
    AppText.trashEmptySubtitle: '删除的笔记会先放到这里',
    AppText.deletedAt: '删除于 {date}',
    AppText.restore: '还原',
    AppText.deleteForever: '彻底删除',
    AppText.tabHome: '首页',
    AppText.tabCategories: '分类',
    AppText.tabProfile: '我的',
    AppText.newNote: '新建笔记',
    AppText.categoryStudy: '学习',
    AppText.categoryLife: '生活记录',
    AppText.categoryTravel: '旅行计划',
    AppText.categoryIdea: '我的想法',
    AppText.gardenTitle: '花园',
    AppText.gardenSubtitle: '你的想法正在慢慢长大',
    AppText.tagGardenTitle: '标签星图',
    AppText.tagGardenEmpty: '给笔记加上标签，这里就会长出一片星图',
    AppText.moodCalendarTitle: '心情日历',
    AppText.moodTodayPrompt: '今天心情如何？',
    AppText.moodPickerTitle: '记录心情',
    AppText.moodHappy: '开心',
    AppText.moodCalm: '平静',
    AppText.moodEnergetic: '元气',
    AppText.moodTired: '疲惫',
    AppText.moodSad: '难过',
    AppText.moodClear: '清除这天的记录',
    AppText.monthlyRecapTitle: '每月回顾',
    AppText.recapNotes: '便签',
    AppText.recapMoodDays: '心情天',
    AppText.recapTopCategory: '最常写',
    AppText.recapDominantMood: '主色调',
    AppText.recapEmpty: '这个月还没有留下痕迹',
    AppText.recapQuote: '本月一句',
    AppText.weekdayMon: '一',
    AppText.weekdayTue: '二',
    AppText.weekdayWed: '三',
    AppText.weekdayThu: '四',
    AppText.weekdayFri: '五',
    AppText.weekdaySat: '六',
    AppText.weekdaySun: '日',
    AppText.todayLabel: '今天',
  };

  static const Map<AppText, String> _en = <AppText, String>{
    AppText.appTitle: 'Post-it Notes',
    AppText.appSlogan: 'Pin life and ideas where they matter most',
    AppText.untitledNote: 'Untitled note',
    AppText.cancel: 'Cancel',
    AppText.delete: 'Delete',
    AppText.save: 'Save',
    AppText.done: 'Done',
    AppText.clear: 'Clear',
    AppText.undo: 'Undo',
    AppText.homeSearchHint: 'Search notes, tags, content...',
    AppText.categories: 'Categories',
    AppText.recentNotes: 'Recent notes',
    AppText.viewAll: 'View all',
    AppText.emptyNotesTitle: 'No notes yet',
    AppText.emptyNotesSubtitle: 'Tap + below to write\nyour first idea',
    AppText.loadFailed: 'Failed to load',
    AppText.tryAgain: 'Please try again later',
    AppText.greetingMorning: 'Good morning! Have a lovely day.',
    AppText.greetingNoon: 'Good afternoon! Take a little break.',
    AppText.greetingAfternoon: 'Good afternoon! Keep going.',
    AppText.greetingEvening: 'Good evening! Nice to see you.',
    AppText.greetingNight: 'It is late. Get some rest.',
    AppText.helloUser: 'Hi, {name}!',
    AppText.friendName: 'friend',
    AppText.notesTitle: 'Notes',
    AppText.notesSearchHint: 'Search notes...',
    AppText.favoritesOnly: 'Favorites only',
    AppText.allCategories: 'All',
    AppText.deleteNoteTitle: 'Delete this note?',
    AppText.deleteNoteBody:
        'It moves to the trash and can be restored anytime.',
    AppText.emptyListTitle: 'No notes here',
    AppText.emptyListSubtitle: 'Try another category, or tap + to create one',
    AppText.noResultsTitle: 'No matching notes',
    AppText.noResultsSubtitle: 'Try a different keyword',
    AppText.noteTitleHint: 'Title...',
    AppText.noteBodyHint: 'Write something...',
    AppText.saved: 'Saved',
    AppText.discardTitle: 'Discard unsaved changes?',
    AppText.discardBody: 'Your text, stickers and strokes will be lost.',
    AppText.keepEditing: 'Keep editing',
    AppText.discard: 'Discard',
    AppText.noteMissing: 'Note not found',
    AppText.paperPickerTitle: 'Choose paper color',
    AppText.fromGallery: 'Choose from gallery',
    AppText.takePhoto: 'Take a photo',
    AppText.pin: 'Pin',
    AppText.favorite: 'Favorite',
    AppText.toolImage: 'Image',
    AppText.toolDraw: 'Draw',
    AppText.toolSticker: 'Sticker',
    AppText.toolPaper: 'Paper',
    AppText.toolSave: 'Save',
    AppText.doodleHint: 'Tap to start doodling',
    AppText.doodleTitle: 'Doodle',
    AppText.clearCanvas: 'Clear',
    AppText.decorationsTitle: 'Stickers & stamps',
    AppText.stickersSection: 'Stickers',
    AppText.stampsSection: 'Stamps',
    AppText.decorationCounter: '{n}/{max}',
    AppText.decoStar: 'Star',
    AppText.decoFlower: 'Flower',
    AppText.decoHeart: 'Heart',
    AppText.decoClover: 'Clover',
    AppText.decoSparkle: 'Sparkle',
    AppText.decoMoon: 'Moon',
    AppText.decoCloud: 'Cloud',
    AppText.stampDone: 'Done',
    AppText.stampImportant: 'Important',
    AppText.stampIdea: 'Idea',
    AppText.stampTodo: 'Todo',
    AppText.stampRead: 'Read',
    AppText.stampPin: 'Pinned',
    AppText.myTags: 'My tags',
    AppText.noTagsHint: 'No tags yet',
    AppText.trash: 'Trash',
    AppText.settings: 'Settings',
    AppText.helpFeedback: 'Help & feedback',
    AppText.editNickname: 'Edit nickname',
    AppText.editSignature: 'Edit signature',
    AppText.nicknameHint: 'Nickname',
    AppText.signatureHint: 'Short bio',
    AppText.statNotes: 'Notes',
    AppText.statTags: 'Tags',
    AppText.statFavorites: 'Favorites',
    AppText.defaultNickname: 'Orange',
    AppText.defaultSignature: 'Life is sweet. Take it slow.',
    AppText.settingsTitle: 'Settings',
    AppText.themeStyle: 'Theme',
    AppText.defaultPaperColor: 'Default paper color for new notes',
    AppText.languageSection: 'Language / 语言',
    AppText.languageZh: '简体中文',
    AppText.languageEn: 'English',
    AppText.sceneSunny: 'Sunny campus',
    AppText.sceneFresh: 'Fresh & calming',
    AppText.sceneYouth: 'Youthful',
    AppText.sceneWarm: 'Warm company',
    AppText.emptyTrashTitle: 'Empty trash?',
    AppText.emptyTrashBody: 'This cannot be undone.',
    AppText.trashTitle: 'Trash',
    AppText.trashEmptyTitle: 'Trash is empty',
    AppText.trashEmptySubtitle: 'Deleted notes land here first',
    AppText.deletedAt: 'Deleted {date}',
    AppText.restore: 'Restore',
    AppText.deleteForever: 'Delete forever',
    AppText.tabHome: 'Home',
    AppText.tabCategories: 'Categories',
    AppText.tabProfile: 'Me',
    AppText.newNote: 'New note',
    AppText.categoryStudy: 'Study',
    AppText.categoryLife: 'Life',
    AppText.categoryTravel: 'Travel',
    AppText.categoryIdea: 'Ideas',
    AppText.gardenTitle: 'Garden',
    AppText.gardenSubtitle: 'Your ideas are growing',
    AppText.tagGardenTitle: 'Tag constellation',
    AppText.tagGardenEmpty: 'Tag your notes and a constellation will grow here',
    AppText.moodCalendarTitle: 'Mood calendar',
    AppText.moodTodayPrompt: 'How do you feel today?',
    AppText.moodPickerTitle: 'Log your mood',
    AppText.moodHappy: 'Happy',
    AppText.moodCalm: 'Calm',
    AppText.moodEnergetic: 'Energetic',
    AppText.moodTired: 'Tired',
    AppText.moodSad: 'Sad',
    AppText.moodClear: 'Clear this day',
    AppText.monthlyRecapTitle: 'Monthly recap',
    AppText.recapNotes: 'Notes',
    AppText.recapMoodDays: 'Mood days',
    AppText.recapTopCategory: 'Top category',
    AppText.recapDominantMood: 'Dominant mood',
    AppText.recapEmpty: 'Nothing recorded this month yet',
    AppText.recapQuote: 'Line of the month',
    AppText.weekdayMon: 'Mon',
    AppText.weekdayTue: 'Tue',
    AppText.weekdayWed: 'Wed',
    AppText.weekdayThu: 'Thu',
    AppText.weekdayFri: 'Fri',
    AppText.weekdaySat: 'Sat',
    AppText.weekdaySun: 'Sun',
    AppText.todayLabel: 'Today',
  };
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'zh' || locale.languageCode == 'en';

  @override
  Future<AppStrings> load(Locale locale) =>
      SynchronousFuture<AppStrings>(AppStrings(locale));

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}

/// `context.t(AppText.save)`。
extension AppTextContext on BuildContext {
  String t(AppText key, {Map<String, String>? args}) =>
      AppStrings.of(this)(key, args: args);

  /// 当前界面的语言代码，交给日期格式化等非 Widget 代码使用。
  String get languageCode => AppStrings.of(this).languageCode;
}

/// 分类的本地化名称。
AppText textForCategory(NoteCategory category) => switch (category) {
  NoteCategory.study => AppText.categoryStudy,
  NoteCategory.life => AppText.categoryLife,
  NoteCategory.travel => AppText.categoryTravel,
  NoteCategory.idea => AppText.categoryIdea,
};

/// 场景主题的本地化名称。
AppText textForScene(ThemeScene scene) => switch (scene) {
  ThemeScene.sunny => AppText.sceneSunny,
  ThemeScene.fresh => AppText.sceneFresh,
  ThemeScene.youth => AppText.sceneYouth,
  ThemeScene.warm => AppText.sceneWarm,
};

/// 按当前小时选择问候语。
AppText greetingForHour(int hour) {
  if (hour < 6) return AppText.greetingNight;
  if (hour < 11) return AppText.greetingMorning;
  if (hour < 14) return AppText.greetingNoon;
  if (hour < 18) return AppText.greetingAfternoon;
  if (hour < 23) return AppText.greetingEvening;
  return AppText.greetingNight;
}

/// 用稳定的装饰 id 取本地化名称；模型不依赖 UI 层，因此用字符串分发。
AppText decorationLabelFor(String kindId) => switch (kindId) {
  'star' => AppText.decoStar,
  'flower' => AppText.decoFlower,
  'heart' => AppText.decoHeart,
  'clover' => AppText.decoClover,
  'sparkle' => AppText.decoSparkle,
  'moon' => AppText.decoMoon,
  'cloud' => AppText.decoCloud,
  'done' => AppText.stampDone,
  'important' => AppText.stampImportant,
  'idea' => AppText.stampIdea,
  'todo' => AppText.stampTodo,
  'read' => AppText.stampRead,
  _ => AppText.stampPin,
};

/// 用稳定的心情 id 取本地化名称。
AppText moodLabelFor(String moodId) => switch (moodId) {
  'happy' => AppText.moodHappy,
  'calm' => AppText.moodCalm,
  'energetic' => AppText.moodEnergetic,
  'tired' => AppText.moodTired,
  _ => AppText.moodSad,
};
