/// 替换净化规则（对标 legado-Harmony purificationView / ReplaceRule）
class ReplaceRule {
  const ReplaceRule({
    this.id,
    required this.name,
    this.groupName = '默认',
    required this.pattern,
    this.replacement = '',
    this.isRegex = true,
    this.scope = '',
    this.scopeTitle = false,
    this.scopeContent = true,
    this.isEnabled = true,
    this.order = 0,
  });

  final int? id;
  final String name;
  final String groupName;
  final String pattern;
  final String replacement;
  final bool isRegex;

  /// 作用范围（书名或书源URL，逗号分隔；为空代表全局生效）
  final String scope;
  final bool scopeTitle;
  final bool scopeContent;
  final bool isEnabled;
  final int order;

  bool matchesScope({required String bookName, required String origin}) {
    if (scope.trim().isEmpty) return true;
    final scopes = scope.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    return scopes.any((s) => bookName.contains(s) || origin.contains(s));
  }

  String apply(String input) {
    if (!isEnabled || pattern.isEmpty) return input;
    if (!isRegex) {
      return input.replaceAll(pattern, replacement);
    }
    try {
      return input.replaceAll(RegExp(pattern, multiLine: true), replacement);
    } catch (_) {
      return input;
    }
  }

  ReplaceRule copyWith({
    int? id,
    String? name,
    String? groupName,
    String? pattern,
    String? replacement,
    bool? isRegex,
    String? scope,
    bool? scopeTitle,
    bool? scopeContent,
    bool? isEnabled,
    int? order,
  }) {
    return ReplaceRule(
      id: id ?? this.id,
      name: name ?? this.name,
      groupName: groupName ?? this.groupName,
      pattern: pattern ?? this.pattern,
      replacement: replacement ?? this.replacement,
      isRegex: isRegex ?? this.isRegex,
      scope: scope ?? this.scope,
      scopeTitle: scopeTitle ?? this.scopeTitle,
      scopeContent: scopeContent ?? this.scopeContent,
      isEnabled: isEnabled ?? this.isEnabled,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'groupName': groupName,
      'pattern': pattern,
      'replacement': replacement,
      'isRegex': isRegex ? 1 : 0,
      'scope': scope,
      'scopeTitle': scopeTitle ? 1 : 0,
      'scopeContent': scopeContent ? 1 : 0,
      'isEnabled': isEnabled ? 1 : 0,
      'sortOrder': order,
    };
  }

  factory ReplaceRule.fromDbMap(Map<String, dynamic> map) {
    return ReplaceRule(
      id: map['id'] as int?,
      name: (map['name'] ?? '').toString(),
      groupName: (map['groupName'] ?? '默认').toString(),
      pattern: (map['pattern'] ?? '').toString(),
      replacement: (map['replacement'] ?? '').toString(),
      isRegex: (map['isRegex'] ?? 1) == 1 || map['isRegex'] == true,
      scope: (map['scope'] ?? '').toString(),
      scopeTitle: (map['scopeTitle'] ?? 0) == 1 || map['scopeTitle'] == true,
      scopeContent:
          (map['scopeContent'] ?? 1) == 1 || map['scopeContent'] == true,
      isEnabled: (map['isEnabled'] ?? 1) == 1 || map['isEnabled'] == true,
      order: (map['sortOrder'] ?? 0) as int,
    );
  }
}
