/// 书籍分组模型（对标 legado-Harmony BookGroups.ets）
class BookGroup {
  const BookGroup({
    this.groupId,
    required this.groupName,
    this.coverOnly = false,
    this.coverType = 0,
    this.coverUrl = '',
    this.groupDescribe = '',
    this.sort = 1,
    this.enableRefresh = true,
    this.show = true,
    this.groupType = 0,
    this.createTime = 0,
    this.updateTime = 0,
    this.bookSort = -1,
    this.canUpdate = false,
    this.canDelete = true,
    this.isTop = false,
    this.isSystem = false,
  });

  final int? groupId;
  final String groupName;
  final bool coverOnly;
  final int coverType;
  final String coverUrl;
  final String groupDescribe;
  final int sort;
  final bool enableRefresh;
  final bool show;
  final int groupType;
  final int createTime;
  final int updateTime;
  final int bookSort;
  final bool canUpdate;
  final bool canDelete;
  final bool isTop;
  final bool isSystem;

  BookGroup copyWith({
    int? groupId,
    String? groupName,
    bool? coverOnly,
    int? coverType,
    String? coverUrl,
    String? groupDescribe,
    int? sort,
    bool? enableRefresh,
    bool? show,
    int? groupType,
    int? createTime,
    int? updateTime,
    int? bookSort,
    bool? canUpdate,
    bool? canDelete,
    bool? isTop,
    bool? isSystem,
  }) {
    return BookGroup(
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      coverOnly: coverOnly ?? this.coverOnly,
      coverType: coverType ?? this.coverType,
      coverUrl: coverUrl ?? this.coverUrl,
      groupDescribe: groupDescribe ?? this.groupDescribe,
      sort: sort ?? this.sort,
      enableRefresh: enableRefresh ?? this.enableRefresh,
      show: show ?? this.show,
      groupType: groupType ?? this.groupType,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
      bookSort: bookSort ?? this.bookSort,
      canUpdate: canUpdate ?? this.canUpdate,
      canDelete: canDelete ?? this.canDelete,
      isTop: isTop ?? this.isTop,
      isSystem: isSystem ?? this.isSystem,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      if (groupId != null) 'groupId': groupId,
      'groupName': groupName,
      'coverOnly': coverOnly ? 1 : 0,
      'coverType': coverType,
      'coverUrl': coverUrl,
      'groupDescribe': groupDescribe,
      'sort': sort,
      'enableRefresh': enableRefresh ? 1 : 0,
      'show': show ? 1 : 0,
      'groupType': groupType,
      'createTime': createTime,
      'updateTime': updateTime,
      'bookSort': bookSort,
      'canUpdate': canUpdate ? 1 : 0,
      'canDelete': canDelete ? 1 : 0,
      'isTop': isTop ? 1 : 0,
      'isSystem': isSystem ? 1 : 0,
    };
  }

  factory BookGroup.fromDbMap(Map<String, dynamic> map) {
    return BookGroup(
      groupId: map['groupId'] as int?,
      groupName: (map['groupName'] ?? '') as String,
      coverOnly: (map['coverOnly'] ?? 0) == 1,
      coverType: (map['coverType'] ?? 0) as int,
      coverUrl: (map['coverUrl'] ?? '') as String,
      groupDescribe: (map['groupDescribe'] ?? '') as String,
      sort: (map['sort'] ?? 1) as int,
      enableRefresh: (map['enableRefresh'] ?? 1) == 1,
      show: (map['show'] ?? 1) == 1,
      groupType: (map['groupType'] ?? 0) as int,
      createTime: (map['createTime'] ?? 0) as int,
      updateTime: (map['updateTime'] ?? 0) as int,
      bookSort: (map['bookSort'] ?? -1) as int,
      canUpdate: (map['canUpdate'] ?? 0) == 1,
      canDelete: (map['canDelete'] ?? 1) == 1,
      isTop: (map['isTop'] ?? 0) == 1,
      isSystem: (map['isSystem'] ?? 0) == 1,
    );
  }
}
