import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/dao/book_dao.dart';
import '../../../core/database/dao/book_group_dao.dart';
import '../../../core/database/database_providers.dart';
import '../../../data/models/book.dart';
import '../../../data/models/book_group.dart';
import '../../../data/services/local_book_parser.dart';

class BookshelfState {
  const BookshelfState({
    this.books = const [],
    this.groups = const [],
    this.selectedGroupId = 1,
    this.selectedBookType = 0, // 0: 小说, 2: 漫画, 1: 有声
    this.isGridMode = false,
    this.sortMode = 0,
    this.filterKeyword = '',
    this.isLoading = true,
    this.initialized = false,
  });

  final List<Book> books;
  final List<BookGroup> groups;
  final int selectedGroupId;
  final int selectedBookType;
  final bool isGridMode;
  final int sortMode;
  final String filterKeyword;
  final bool isLoading;
  final bool initialized;

  BookshelfState copyWith({
    List<Book>? books,
    List<BookGroup>? groups,
    int? selectedGroupId,
    int? selectedBookType,
    bool? isGridMode,
    int? sortMode,
    String? filterKeyword,
    bool? isLoading,
    bool? initialized,
  }) {
    return BookshelfState(
      books: books ?? this.books,
      groups: groups ?? this.groups,
      selectedGroupId: selectedGroupId ?? this.selectedGroupId,
      selectedBookType: selectedBookType ?? this.selectedBookType,
      isGridMode: isGridMode ?? this.isGridMode,
      sortMode: sortMode ?? this.sortMode,
      filterKeyword: filterKeyword ?? this.filterKeyword,
      isLoading: isLoading ?? this.isLoading,
      initialized: initialized ?? this.initialized,
    );
  }
}

class BookshelfNotifier extends StateNotifier<BookshelfState> {
  BookshelfNotifier({
    required this.bookDao,
    required this.groupDao,
    SharedPreferences? initialPrefs,
  }) : super(
          BookshelfState(
            isGridMode:
                initialPrefs?.getBool(AppConstants.prefBookshelfGrid) ?? false,
            sortMode: initialPrefs?.getInt(AppConstants.prefBookshelfSort) ?? 0,
          ),
        ) {
    _init(hasInitialPrefs: initialPrefs != null);
  }

  final BookDao bookDao;
  final BookGroupDao groupDao;

  Future<void> _init({required bool hasInitialPrefs}) async {
    if (!hasInitialPrefs) {
      final prefs = await SharedPreferences.getInstance();
      final isGrid = prefs.getBool(AppConstants.prefBookshelfGrid) ?? false;
      final sort = prefs.getInt(AppConstants.prefBookshelfSort) ?? 0;
      state = state.copyWith(isGridMode: isGrid, sortMode: sort);
    }
    await refresh();
  }

  Future<void> refresh() async {
    // 仅在首次冷启动时显示全屏加载圈，后续切换分组或从阅读页返回时平滑就地刷新避免闪屏
    if (!state.initialized) {
      state = state.copyWith(isLoading: true);
    }
    final groups = await groupDao.getAllGroups();
    final books = await bookDao.getBookshelfBooks(
      bookType: state.selectedBookType,
      groupId: state.selectedGroupId,
      sortMode: state.sortMode,
      keyword: state.filterKeyword,
    );
    state = state.copyWith(
      groups: groups,
      books: books,
      isLoading: false,
      initialized: true,
    );
  }

  Future<void> selectGroup(int groupId) async {
    state = state.copyWith(selectedGroupId: groupId);
    await refresh();
  }

  Future<void> selectBookType(int type) async {
    state = state.copyWith(selectedBookType: type);
    await refresh();
  }

  Future<void> setFilterKeyword(String keyword) async {
    state = state.copyWith(filterKeyword: keyword);
    await refresh();
  }

  Future<void> toggleViewMode() async {
    final next = !state.isGridMode;
    state = state.copyWith(isGridMode: next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefBookshelfGrid, next);
  }

  Future<void> setSortMode(int mode) async {
    state = state.copyWith(sortMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefBookshelfSort, mode);
    await refresh();
  }

  Future<void> togglePin(Book book) async {
    await bookDao.togglePin(book.bookUrl, !book.isTop);
    await refresh();
  }

  Future<void> moveBookToGroup(String bookUrl, int groupId) async {
    await bookDao.updateBookGroup(bookUrl, groupId);
    await refresh();
  }

  Future<void> deleteBook(String bookUrl) async {
    await bookDao.deleteBook(bookUrl);
    await refresh();
  }

  Future<void> createGroup(String name) async {
    if (name.trim().isEmpty) return;
    await groupDao.insertGroup(BookGroup(groupName: name.trim()));
    await refresh();
  }

  /// 批量导入本地 TXT / EPUB 电子书（对齐 legado-Harmony 一次性导入多本书籍 PR #342）
  Future<({int imported, List<String> errors})> importLocalBooks() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt', 'epub'],
    );
    if (files.isEmpty) {
      return (imported: 0, errors: <String>[]);
    }

    int imported = 0;
    final errors = <String>[];
    for (final file in files) {
      try {
        final path = file.path;
        final ParsedLocalBook parsed;
        if (path != null) {
          parsed = await LocalBookParser.parseFile(path);
        } else {
          final bytes = await file.readAsBytes();
          final lower = file.name.toLowerCase();
          final baseName = file.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
          parsed = lower.endsWith('.epub')
              ? LocalBookParser.parseEpubBytes(
                  bytes: bytes,
                  bookUrl: file.uri.toString(),
                  fallbackTitle: baseName,
                )
              : LocalBookParser.parseTxtBytes(
                  bytes: bytes,
                  bookUrl: file.uri.toString(),
                  bookName: baseName,
                );
        }
        await bookDao.upsertBook(parsed.book);
        await bookDao.saveChapters(parsed.book.bookUrl, parsed.chapters);
        imported++;
      } catch (e) {
        errors.add('${file.name}: $e');
      }
    }
    if (imported > 0) {
      await refresh();
    }
    return (imported: imported, errors: errors);
  }
}

final bookshelfProvider =
    StateNotifierProvider<BookshelfNotifier, BookshelfState>((ref) {
  return BookshelfNotifier(
    bookDao: ref.watch(bookDaoProvider),
    groupDao: ref.watch(bookGroupDaoProvider),
    initialPrefs: ref.watch(sharedPreferencesProvider),
  );
});
