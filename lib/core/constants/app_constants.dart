/// 全局应用常量（对齐 legado-Harmony）
class AppConstants {
  AppConstants._();

  static const String appName = '开源阅读';
  static const String appSubtitle = 'Legado Flutter';
  static const String appVersion = '1.0.0';
  static const String databaseName = 'legado_flutter.db';
  static const int databaseVersion = 1;

  /// 书籍类型：0 小说 / 1 有声 / 2 漫画
  static const int bookTypeNovel = 0;
  static const int bookTypeAudio = 1;
  static const int bookTypeComic = 2;

  static const Map<int, String> bookTypeLabels = {
    bookTypeNovel: '小说',
    bookTypeComic: '漫画',
    bookTypeAudio: '有声',
  };

  /// 书架排序类型（对齐 BOOK_SEARCH_TYPE）
  static const List<String> bookshelfSortLabels = ['最近阅读', '更新排序', '手动排序'];

  /// 书源分级（对齐 GRADE_TYPE）
  static const Map<int, String> sourceGradeLabels = {
    0: '常规',
    1: '优质',
    2: '精品',
  };

  /// 订阅源分组默认类别（对齐 SUBSCRIPTION_GROUP_TYPE）
  static const List<String> rssGroupDefaults = [
    '全部',
    '小说',
    '漫画',
    '影视',
    '资讯',
    '收藏夹',
  ];

  /// SharedPreferences Keys
  static const String prefThemeIndex = 'app_theme_index';
  static const String prefCustomMainColor = 'app_custom_main_color';
  static const String prefCustomSecondColor = 'app_custom_second_color';
  static const String prefDarkMode = 'app_dark_mode'; // 0: system, 1: light, 2: dark
  static const String prefBookshelfGrid = 'bookshelf_is_grid';
  static const String prefBookshelfSort = 'bookshelf_sort_mode';
  static const String prefReaderConfig = 'reader_config_json';
  static const String prefSearchHistory = 'search_history_list';
  static const String prefWebDavConfig = 'webdav_config_json';
  static const String prefTotalReadSeconds = 'stats_total_read_seconds';
}
