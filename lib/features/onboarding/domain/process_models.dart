/// Sơ đồ quy trình xử lý theo vai trò (F3-G24): mỗi tình huống một sơ đồ dọc — bước ai làm, ở màn hình nào, rẽ nhánh
/// khi nào. Nguồn: `frontend/fe/public/onboarding/processes.json` (bản kèm app: `assets/onboarding/processes.json`,
/// chép bằng `tool/sync_onboarding.sh`). Chữ song ngữ nằm ngay trong file. Bản TypeScript: `fe/src/onboarding/processes.ts`.
library;

const processRoles = ['ADMIN', 'LOCKER_TECHNICIAN', 'DRONE_TECHNICIAN', 'CUSTOMER'];
const processActors = [...processRoles, 'SYSTEM'];
const processIdPrefix = {
  'ADMIN': 'admin-',
  'LOCKER_TECHNICIAN': 'ltech-',
  'DRONE_TECHNICIAN': 'dtech-',
  'CUSTOMER': 'customer-',
};
final processIdPattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

/// Chữ song ngữ `{vi, en}`.
class LText {
  const LText(this.vi, this.en);

  final String vi;
  final String en;

  /// Chữ theo ngôn ngữ đang chọn; thiếu thì lấy tiếng Việt.
  String of(bool english) => english && en.isNotEmpty ? en : vi;

  static LText? parse(Object? j) {
    if (j is! Map) return null;
    return LText('${j['vi'] ?? ''}', '${j['en'] ?? ''}');
  }
}

/// Đường tới chỗ thao tác, kèm route để nút "Mở màn hình này" nhảy tới.
class ProcessScreen {
  const ProcessScreen({required this.label, this.web, this.mobile});

  final LText label;
  final String? web;
  final String? mobile;

  factory ProcessScreen.fromJson(Map<String, dynamic> j) => ProcessScreen(
    label: LText.parse(j['label']) ?? const LText('', ''),
    web: j['web'] as String?,
    mobile: j['mobile'] as String?,
  );
}

List<ProcessScreen> _screens(Object? j) => [
  for (final s in (j as List?) ?? const []) ProcessScreen.fromJson(Map<String, dynamic>.from(s as Map)),
];

class ProcessOption {
  const ProcessOption({
    required this.title,
    this.body,
    this.recommended = false,
    this.actor,
    this.screens = const [],
    this.tour,
    this.outcome,
  });

  final LText title;
  final LText? body;
  final bool recommended;
  final String? actor;
  final List<ProcessScreen> screens;
  final String? tour;

  /// `done` / `stopped`: lựa chọn này kết thúc quy trình.
  final String? outcome;

  factory ProcessOption.fromJson(Map<String, dynamic> j) => ProcessOption(
    title: LText.parse(j['title']) ?? const LText('', ''),
    body: LText.parse(j['body']),
    recommended: j['recommended'] == true,
    actor: j['actor'] as String?,
    screens: _screens(j['screens']),
    tour: j['tour'] as String?,
    outcome: j['outcome'] as String?,
  );
}

class ProcessBranch {
  const ProcessBranch({required this.label, required this.options});

  final LText label;
  final List<ProcessOption> options;

  factory ProcessBranch.fromJson(Map<String, dynamic> j) => ProcessBranch(
    label: LText.parse(j['label']) ?? const LText('', ''),
    options: [
      for (final o in (j['options'] as List?) ?? const []) ProcessOption.fromJson(Map<String, dynamic>.from(o as Map)),
    ],
  );
}

class ProcessNode {
  const ProcessNode({
    required this.id,
    required this.kind,
    required this.title,
    this.actor,
    this.body,
    this.screens = const [],
    this.tour,
    this.branches = const [],
    this.next,
    this.outcome,
  });

  final String id;

  /// `step` (đánh số) · `decision` (đánh chữ, có nhánh rẽ) · `end` (kết quả).
  final String kind;
  final String? actor;
  final LText title;
  final LText? body;
  final List<ProcessScreen> screens;
  final String? tour;
  final List<ProcessBranch> branches;

  /// Nhãn trên mũi tên đi tiếp sau điểm rẽ nhánh ("CÓ").
  final LText? next;
  final String? outcome;

  factory ProcessNode.fromJson(Map<String, dynamic> j) => ProcessNode(
    id: j['id'] as String,
    kind: j['kind'] as String,
    actor: j['actor'] as String?,
    title: LText.parse(j['title']) ?? const LText('', ''),
    body: LText.parse(j['body']),
    screens: _screens(j['screens']),
    tour: j['tour'] as String?,
    branches: [
      for (final b in (j['branches'] as List?) ?? const []) ProcessBranch.fromJson(Map<String, dynamic>.from(b as Map)),
    ],
    next: LText.parse(j['next']),
    outcome: j['outcome'] as String?,
  );
}

class HandlingProcess {
  const HandlingProcess({
    required this.id,
    required this.role,
    required this.version,
    required this.order,
    required this.updated,
    required this.sources,
    required this.title,
    required this.summary,
    required this.startTitle,
    required this.nodes,
    this.startBody,
    this.note,
  });

  final String id;
  final String role;
  final int version;
  final int order;

  /// `YYYY-MM-DD`.
  final String updated;
  final List<String> sources;
  final LText title;
  final LText summary;
  final LText startTitle;
  final LText? startBody;
  final List<ProcessNode> nodes;
  final LText? note;

  factory HandlingProcess.fromJson(Map<String, dynamic> j) {
    final start = Map<String, dynamic>.from((j['start'] as Map?) ?? const {});
    return HandlingProcess(
      id: j['id'] as String,
      role: j['role'] as String,
      version: (j['version'] as num?)?.toInt() ?? 1,
      order: (j['order'] as num?)?.toInt() ?? 0,
      updated: '${j['updated'] ?? ''}',
      sources: [for (final s in (j['sources'] as List?) ?? const []) '$s'],
      title: LText.parse(j['title']) ?? const LText('', ''),
      summary: LText.parse(j['summary']) ?? const LText('', ''),
      startTitle: LText.parse(start['title']) ?? const LText('', ''),
      startBody: LText.parse(start['body']),
      nodes: [
        for (final n in (j['nodes'] as List?) ?? const []) ProcessNode.fromJson(Map<String, dynamic>.from(n as Map)),
      ],
      note: LText.parse(j['note']),
    );
  }

  /// Số thứ tự trên sơ đồ: bước + kết quả 1, 2, 3…; điểm rẽ nhánh A, B, C…
  Map<String, String> get marks {
    final out = <String, String>{};
    var n = 0;
    var d = 0;
    for (final node in nodes) {
      out[node.id] = node.kind == 'decision' ? String.fromCharCode(65 + d++) : '${++n}';
    }
    return out;
  }

  int get decisionCount => nodes.where((n) => n.kind == 'decision').length;
  int get stepCount => nodes.length - decisionCount;

  /// Tìm không phân biệt hoa thường, bỏ dấu tiếng Việt, theo cả tiếng Anh.
  bool matches(String query) {
    final q = foldVietnamese(query.trim());
    if (q.isEmpty) return true;
    final texts = <LText?>[title, summary, startTitle, startBody];
    for (final n in nodes) {
      texts
        ..add(n.title)
        ..add(n.body);
      for (final b in n.branches) {
        for (final o in b.options) {
          texts.add(o.title);
        }
      }
    }
    return texts.whereType<LText>().any((t) => foldVietnamese(t.vi).contains(q) || foldVietnamese(t.en).contains(q));
  }
}

class ProcessContent {
  const ProcessContent({required this.schemaVersion, required this.processes});

  final int schemaVersion;
  final List<HandlingProcess> processes;

  factory ProcessContent.fromJson(Map<String, dynamic> j) => ProcessContent(
    schemaVersion: (j['schemaVersion'] as num?)?.toInt() ?? 0,
    processes: [
      for (final p in (j['processes'] as List?) ?? const [])
        HandlingProcess.fromJson(Map<String, dynamic>.from(p as Map)),
    ],
  );

  /// Quy trình của các vai trò, theo thứ tự vai trò rồi `order`.
  List<HandlingProcess> forRoles(List<String> roles) {
    final list = processes.where((p) => roles.contains(p.role)).toList()
      ..sort((a, b) {
        final r = processRoles.indexOf(a.role).compareTo(processRoles.indexOf(b.role));
        return r != 0 ? r : a.order.compareTo(b.order);
      });
    return list;
  }
}

/// Vai trò được xem: admin xem mọi vai trò; người khác chỉ vai trò của mình (đã chuẩn hoá: bỏ `ROLE_`, tên cũ).
List<String> visibleProcessRoles(Iterable<String> viewer) {
  final set = {
    for (final raw in viewer)
      switch (raw.toUpperCase().replaceFirst(RegExp('^ROLE_'), '')) {
        'TECHNICIAN' => 'LOCKER_TECHNICIAN',
        'MAINTENANCE' => 'DRONE_TECHNICIAN',
        final r => r,
      },
  };
  if (set.contains('ADMIN')) return [...processRoles];
  return processRoles.where(set.contains).toList();
}

const _accents = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

/// Chữ thường, bỏ dấu tiếng Việt (để tìm "su co" ra "sự cố").
String foldVietnamese(String s) {
  final lower = s.toLowerCase();
  final buf = StringBuffer();
  for (final ch in lower.split('')) {
    var out = ch;
    for (final e in _accents.entries) {
      if (e.value.contains(ch)) {
        out = e.key;
        break;
      }
    }
    buf.write(out);
  }
  return buf.toString();
}
