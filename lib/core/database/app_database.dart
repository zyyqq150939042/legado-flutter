import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';

/// SQLite 数据库核心类（对齐 legado-Harmony AppDatabase）
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, AppConstants.databaseName);

    return openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    // 1. 书籍表
    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bookUrl TEXT NOT NULL UNIQUE,
        tocUrl TEXT DEFAULT '',
        origin TEXT DEFAULT 'local',
        originName TEXT DEFAULT '本地书籍',
        bookName TEXT NOT NULL,
        author TEXT DEFAULT '未知作者',
        kind TEXT DEFAULT '',
        customTag TEXT DEFAULT '',
        coverUrl TEXT DEFAULT '',
        customCoverUrl TEXT DEFAULT '',
        intro TEXT DEFAULT '',
        customIntro TEXT DEFAULT '',
        charset TEXT DEFAULT 'utf-8',
        bookGroup INTEGER DEFAULT 3,
        latestChapterTitle TEXT DEFAULT '',
        latestChapterTime INTEGER DEFAULT 0,
        lastCheckTime INTEGER DEFAULT 0,
        lastCheckCount INTEGER DEFAULT 0,
        totalChapterNum INTEGER DEFAULT 0,
        durChapterTitle TEXT DEFAULT '',
        durChapterIndex INTEGER DEFAULT 0,
        durChapterPos INTEGER DEFAULT 0,
        durChapterTime INTEGER DEFAULT 0,
        wordCount TEXT DEFAULT '',
        canUpdate INTEGER DEFAULT 1,
        sort INTEGER DEFAULT 0,
        originOrder INTEGER DEFAULT 0,
        syncTime INTEGER DEFAULT 0,
        bookType INTEGER DEFAULT 0,
        isTop INTEGER DEFAULT 0,
        isJoin INTEGER DEFAULT 1,
        isLocalBook INTEGER DEFAULT 0,
        createTime INTEGER DEFAULT 0,
        updateTime INTEGER DEFAULT 0
      )
    ''');

    // 2. 书籍分组表
    await db.execute('''
      CREATE TABLE book_groups (
        groupId INTEGER PRIMARY KEY AUTOINCREMENT,
        groupName TEXT NOT NULL,
        coverOnly INTEGER DEFAULT 0,
        coverType INTEGER DEFAULT 0,
        coverUrl TEXT DEFAULT '',
        groupDescribe TEXT DEFAULT '',
        sort INTEGER DEFAULT 1,
        enableRefresh INTEGER DEFAULT 1,
        show INTEGER DEFAULT 1,
        groupType INTEGER DEFAULT 0,
        createTime INTEGER DEFAULT 0,
        updateTime INTEGER DEFAULT 0,
        bookSort INTEGER DEFAULT -1,
        canUpdate INTEGER DEFAULT 0,
        canDelete INTEGER DEFAULT 1,
        isTop INTEGER DEFAULT 0,
        isSystem INTEGER DEFAULT 0
      )
    ''');

    // 3. 书籍章节与正文缓存表
    await db.execute('''
      CREATE TABLE book_chapters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bookUrl TEXT NOT NULL,
        chapterIndex INTEGER NOT NULL,
        title TEXT NOT NULL,
        url TEXT NOT NULL,
        content TEXT,
        isVolume INTEGER DEFAULT 0,
        isVip INTEGER DEFAULT 0,
        updateTime TEXT DEFAULT '',
        UNIQUE(bookUrl, chapterIndex)
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_chapters_book ON book_chapters(bookUrl, chapterIndex)',
    );

    // 4. 书源表
    await db.execute('''
      CREATE TABLE book_sources (
        bookSourceUrl TEXT PRIMARY KEY,
        bookSourceName TEXT NOT NULL,
        bookSourceGroup TEXT DEFAULT '综合',
        bookSourceType INTEGER DEFAULT 0,
        bookSourceGrade INTEGER DEFAULT 2,
        bookSourceScore TEXT DEFAULT '',
        bookUrlPattern TEXT DEFAULT '',
        customOrder INTEGER DEFAULT 0,
        enabled INTEGER DEFAULT 1,
        enabledExplore INTEGER DEFAULT 1,
        enabledCookieJar INTEGER DEFAULT 1,
        header TEXT DEFAULT '',
        bookSourceComment TEXT DEFAULT '',
        lastUpdateTime INTEGER DEFAULT 0,
        respondTime INTEGER DEFAULT 180000,
        weight INTEGER DEFAULT 0,
        exploreUrl TEXT DEFAULT '',
        searchUrl TEXT DEFAULT '',
        ruleExplore TEXT DEFAULT '',
        ruleSearch TEXT DEFAULT '',
        ruleBookInfo TEXT DEFAULT '',
        ruleToc TEXT DEFAULT '',
        ruleContent TEXT DEFAULT '',
        isTop INTEGER DEFAULT 0
      )
    ''');

    // 5. 订阅源表
    await db.execute('''
      CREATE TABLE rss_sources (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sourceType INTEGER DEFAULT 1,
        sourceName TEXT NOT NULL,
        sourceUrl TEXT NOT NULL UNIQUE,
        sourceIcon TEXT DEFAULT '',
        sourceGroup TEXT DEFAULT '资讯',
        sourceComment TEXT DEFAULT '',
        enabled INTEGER DEFAULT 1,
        header TEXT DEFAULT '',
        sortUrl TEXT DEFAULT '',
        singleUrl INTEGER DEFAULT 1,
        lastUpdateTime INTEGER DEFAULT 0,
        customOrder INTEGER DEFAULT 0,
        ruleArticles TEXT DEFAULT '',
        ruleTitle TEXT DEFAULT '',
        ruleLink TEXT DEFAULT '',
        rulePubDate TEXT DEFAULT '',
        ruleDescription TEXT DEFAULT '',
        ruleImage TEXT DEFAULT '',
        ruleContent TEXT DEFAULT ''
      )
    ''');

    // 6. 替换净化规则表
    await db.execute('''
      CREATE TABLE replace_rules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        groupName TEXT DEFAULT '默认',
        pattern TEXT NOT NULL,
        replacement TEXT DEFAULT '',
        isRegex INTEGER DEFAULT 1,
        scope TEXT DEFAULT '',
        scopeTitle INTEGER DEFAULT 0,
        scopeContent INTEGER DEFAULT 1,
        isEnabled INTEGER DEFAULT 1,
        sortOrder INTEGER DEFAULT 0
      )
    ''');

    // 7. 阅读历史表
    await db.execute('''
      CREATE TABLE book_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bookName TEXT NOT NULL,
        author TEXT DEFAULT '',
        bookUrl TEXT NOT NULL UNIQUE,
        coverUrl TEXT DEFAULT '',
        durChapterTime INTEGER DEFAULT 0,
        durChapterIndex INTEGER DEFAULT 0,
        durChapterTitle TEXT DEFAULT '',
        bookType INTEGER DEFAULT 0,
        originBookId INTEGER
      )
    ''');

    // 初始化默认分组（对齐 legado-Harmony BookGroupsData）
    await db.insert('book_groups', {
      'groupId': 1,
      'groupName': '全部',
      'sort': 0,
      'canDelete': 0,
      'isSystem': 1,
      'createTime': now,
      'updateTime': now,
    });
    await db.insert('book_groups', {
      'groupId': 2,
      'groupName': '本地',
      'sort': 1,
      'canDelete': 0,
      'isSystem': 1,
      'createTime': now,
      'updateTime': now,
    });
    await db.insert('book_groups', {
      'groupId': 3,
      'groupName': '未分组',
      'sort': 2,
      'canDelete': 0,
      'isSystem': 1,
      'createTime': now,
      'updateTime': now,
    });

    // 初始化默认替换净化规则
    await db.insert('replace_rules', {
      'name': '去除多余空行',
      'groupName': '排版优化',
      'pattern': r'\n{3,}',
      'replacement': '\n\n',
      'isRegex': 1,
      'scope': '',
      'scopeTitle': 0,
      'scopeContent': 1,
      'isEnabled': 1,
      'sortOrder': 1,
    });
    await db.insert('replace_rules', {
      'name': '去除常见网站广告提示',
      'groupName': '广告过滤',
      'pattern': r'(请记住本书首发域名.*|手机版阅读网址.*|一秒记住.*)',
      'replacement': '',
      'isRegex': 1,
      'scope': '',
      'scopeTitle': 0,
      'scopeContent': 1,
      'isEnabled': 1,
      'sortOrder': 2,
    });

    // 初始化默认内置阅读指南样例书籍（便于首次打开直接体验4种翻页引擎）
    const demoBookUrl = 'local://welcome_guide';
    await db.insert('books', {
      'bookUrl': demoBookUrl,
      'origin': 'local',
      'originName': '内置示例',
      'bookName': '开源阅读 Flutter 使用指南',
      'author': 'Legado Flutter',
      'kind': '指南,示例',
      'intro': '欢迎使用基于 legado-Harmony 重构的 Flutter 跨平台开源阅读器！本书用于快速体验覆盖、仿真、滑动、上下滚动 4 种翻页效果、目录跳转、排版调节与替换净化功能。',
      'bookGroup': 2,
      'latestChapterTitle': '第3章 书源规则与替换净化',
      'totalChapterNum': 3,
      'durChapterTitle': '第1章 欢迎使用开源阅读 Flutter',
      'durChapterIndex': 0,
      'durChapterPos': 0,
      'durChapterTime': now,
      'wordCount': '约1.2千字',
      'isLocalBook': 1,
      'isJoin': 1,
      'createTime': now,
      'updateTime': now,
    });

    await db.insert('book_chapters', {
      'bookUrl': demoBookUrl,
      'chapterIndex': 0,
      'title': '第1章 欢迎使用开源阅读 Flutter',
      'url': 'local://welcome_guide/0',
      'content': '''欢迎来到开源阅读 Flutter 重构版！

本项目以 legado-Harmony（开源阅读鸿蒙版）为架构蓝本，采用 Flutter + Riverpod + Sqflite + GoRouter + Dio 重新构建，面向 Android 与 iOS 提供原生级流畅的阅读体验。

你可以点击屏幕中央呼出阅读菜单，点击左侧三分之一区域翻到上一页，点击右侧三分之一区域翻到下一页，也可以直接左右滑动手势进行翻页。

在底部菜单的“设置”面板中，你可以随时切换以下 4 种经典翻页引擎：
1. 覆盖翻页（Cover）：当前页平移滑出，露出下方下一页，还原真实层叠质感。
2. 仿真翻页（Simulate）：基于 Flutter CustomPainter 贝塞尔曲线模拟纸质书卷页与光影折叠。
3. 滑动翻页（Slide）：跟手平滑横向滚动切换，自然顺滑。
4. 上下滚动（Scroll）：瀑布流连续滚动，适合单手长时间浏览。

除此之外，你还可以自由调节字号、行距、段距、边距、粗体、首行缩进、夜间模式与多种护眼纸张背景色。''',
    });

    await db.insert('book_chapters', {
      'bookUrl': demoBookUrl,
      'chapterIndex': 1,
      'title': '第2章 本地 TXT 与 EPUB 导入',
      'url': 'local://welcome_guide/1',
      'content': '''在书架页面右上角点击“+”按钮，即可选择手机中的本地 TXT 或 EPUB 电子书文件导入书架。

对于 TXT 文件，内置的智能分章解析器会自动识别 UTF-8、GBK/GB18030、UTF-16 等常见编码，无需担心中文乱码问题，并通过多套正则规则自动提取“第X章 / 第X节 / Chapter X”等章节目录。如果文档未包含明显章节标题，系统会自动按字数进行智能切分，确保大文件也能秒开流畅阅读。

对于 EPUB 文件，解析器会读取容器信息（container.xml）、OPF 书目元数据、NCX/NAV 目录以及各 XHTML 章节正文，自动提取书名、作者与完整章节结构并持久化缓存到本地 SQLite 数据库中。

你还可以长按书架上的书籍进行置顶、分组管理、查看详情或移出书架，并在列表视图与网格视图间自由切换。''',
    });

    await db.insert('book_chapters', {
      'bookUrl': demoBookUrl,
      'chapterIndex': 2,
      'title': '第3章 书源规则与替换净化',
      'url': 'local://welcome_guide/2',
      'content': r'''开源阅读最核心的能力在于高度可定制的书源生态与替换净化系统。

在“发现”或“我的 -> 书源管理”中，你可以导入兼容 Legado 3.0 / legado-Harmony 标准的 JSON 格式书源（支持本地 JSON 文件导入、粘贴 JSON 文本导入或网络 URL 一键导入）。

内置的规则解析引擎支持：
- CSS 选择器语法（如 .book-list li@text、a@href、img@src、class.name.0@text）
- JSON 路径提取（@json:$.data.list 等）
- 正则替换与过滤（##正则##替换内容）
- 相对链接自动补全为绝对 URL
- 书源调试器：实时运行“搜索 -> 详情 -> 目录 -> 正文”全链路并输出每一步解析日志。

在阅读器内点击“净化”按钮或在“我的 -> 替换净化”中，你可以维护全局或针对特定书籍/书源的正则替换规则，轻松去除网页残留广告与冗余空行。

祝你阅读愉快！''',
    });

    // 初始化示例 RSS 订阅源
    await db.insert('rss_sources', {
      'sourceType': 1,
      'sourceName': '少数派',
      'sourceUrl': 'https://sspai.com/feed',
      'sourceGroup': '资讯',
      'sourceComment': '高效工作，品质生活（标准 RSS 订阅源）',
      'enabled': 1,
      'lastUpdateTime': now,
      'customOrder': 1,
    });
    await db.insert('rss_sources', {
      'sourceType': 1,
      'sourceName': '阮一峰的网络日志',
      'sourceUrl': 'https://www.ruanyifeng.com/blog/atom.xml',
      'sourceGroup': '资讯',
      'sourceComment': '科技爱好者周刊与技术随笔（标准 Atom 订阅源）',
      'enabled': 1,
      'lastUpdateTime': now,
      'customOrder': 2,
    });
  }
}
