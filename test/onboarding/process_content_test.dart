// Kiểm sơ đồ quy trình xử lý (F3-G24) kèm theo app — đỏ là sơ đồ lệch app thật:
// mọi route app một bước trỏ tới còn trong AppRouter, mọi nhóm hướng dẫn còn trong tours.json, đủ chữ vi/en,
// mỗi vai trò có quy trình, và bản kèm app khớp nguồn ở repo frontend (khi repo đó nằm cạnh).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry_locker/features/onboarding/domain/process_models.dart';

Map<String, dynamic> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final raw = _read('assets/onboarding/processes.json');
  final content = ProcessContent.fromJson(raw);
  final tours = {for (final g in (_read('assets/onboarding/tours.json')['groups'] as List)) (g as Map)['id'] as String};
  final routes = RegExp(
    r"static const String \w+ = '([^']+)'",
  ).allMatches(File('lib/core/routing/app_router.dart').readAsStringSync()).map((m) => m.group(1)!).toSet();

  Iterable<(String, List<ProcessScreen>, String?)> links(HandlingProcess p) sync* {
    for (final n in p.nodes) {
      yield ('${p.id}.${n.id}', n.screens, n.tour);
      for (final b in n.branches) {
        for (final o in b.options) {
          yield ('${p.id}.${n.id}.option', o.screens, o.tour);
        }
      }
    }
  }

  test('processes.json đúng cấu trúc và đủ chữ vi/en', () {
    final errors = <String>[];
    if (content.schemaVersion != 1) errors.add('schemaVersion phải là 1');
    final ids = <String>{};
    void text(LText? t, String where) {
      if (t == null || t.vi.trim().isEmpty || t.en.trim().isEmpty) errors.add('$where: thiếu chữ vi/en');
    }

    for (final p in content.processes) {
      if (!processIdPattern.hasMatch(p.id) || !ids.add(p.id)) errors.add('${p.id}: mã sai / trùng');
      if (!processRoles.contains(p.role)) errors.add('${p.id}: vai trò sai');
      if (!p.id.startsWith(processIdPrefix[p.role] ?? '?')) errors.add('${p.id}: tiền tố mã');
      if (p.sources.isEmpty) errors.add('${p.id}: thiếu nguồn');
      text(p.title, '${p.id}.title');
      text(p.summary, '${p.id}.summary');
      text(p.startTitle, '${p.id}.start');
      if (p.nodes.length < 3 || p.nodes.length > 12) errors.add('${p.id}: số nút');
      if (p.nodes.isEmpty || p.nodes.last.kind != 'end') errors.add('${p.id}: nút cuối phải là end');
      for (final n in p.nodes) {
        text(n.title, '${p.id}.${n.id}');
        if (!['step', 'decision', 'end'].contains(n.kind)) errors.add('${p.id}.${n.id}: kind');
        if (n.kind == 'step' && !processActors.contains(n.actor)) errors.add('${p.id}.${n.id}: actor');
        if (n.kind == 'decision' && n.branches.isEmpty) errors.add('${p.id}.${n.id}: thiếu nhánh');
        for (final b in n.branches) {
          text(b.label, '${p.id}.${n.id}.branch');
          for (final o in b.options) {
            text(o.title, '${p.id}.${n.id}.option');
          }
        }
      }
    }
    for (final r in processRoles) {
      if (!content.processes.any((p) => p.role == r)) errors.add('vai trò $r chưa có quy trình');
    }
    expect(errors, isEmpty);
  });

  test('mọi route app và nhóm hướng dẫn mà sơ đồ trỏ tới còn tồn tại', () {
    final missing = <String>[];
    for (final p in content.processes) {
      for (final (where, screens, tour) in links(p)) {
        for (final s in screens) {
          if (s.mobile != null && !routes.contains(s.mobile)) missing.add('$where → route ${s.mobile}');
        }
        if (tour != null && !tours.contains(tour)) missing.add('$where → nhóm $tour');
      }
    }
    expect(missing, isEmpty);
  });

  test('mọi nút "Xem quy trình xử lý" (ProcessLinkButton) trỏ tới quy trình có thật', () {
    final ids = content.processes.map((p) => p.id).toSet();
    final dart = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    final used = RegExp(r"ProcessLinkButton\(\s*process:\s*'([^']+)'").allMatches(dart).map((m) => m.group(1)!).toList();
    expect(used, isNotEmpty);
    expect(used.where((id) => !ids.contains(id)), isEmpty);
  });

  test('bản kèm app khớp nguồn ở repo frontend (chạy tool/sync_onboarding.sh nếu đỏ)', () {
    final fe = File('../frontend/fe/public/onboarding/processes.json');
    if (!fe.existsSync()) {
      markTestSkipped('không có repo frontend cạnh repo mobile');
      return;
    }
    expect(jsonDecode(fe.readAsStringSync()), raw);
  });

  test('đánh số, đếm bước, tìm không dấu, vai trò được xem', () {
    final p = HandlingProcess.fromJson({
      'id': 'ltech-x',
      'role': 'LOCKER_TECHNICIAN',
      'title': {'vi': 'Xử lý phiếu sự cố', 'en': 'Handle an incident'},
      'summary': {'vi': 'Tóm tắt', 'en': 'Summary'},
      'start': {
        'title': {'vi': 'Bắt đầu', 'en': 'Start'},
      },
      'nodes': [
        {
          'id': 'a',
          'kind': 'step',
          'title': {'vi': 'Nhận việc', 'en': 'Accept'},
        },
        {
          'id': 'b',
          'kind': 'decision',
          'title': {'vi': 'Điều chuyển?', 'en': 'Move?'},
        },
        {
          'id': 'c',
          'kind': 'end',
          'outcome': 'done',
          'title': {'vi': 'Xong', 'en': 'Done'},
        },
      ],
    });
    expect(p.marks, {'a': '1', 'b': 'A', 'c': '2'});
    expect((p.stepCount, p.decisionCount), (2, 1));
    expect(p.matches('su co'), isTrue);
    expect(p.matches('DIEU CHUYEN'), isTrue);
    expect(p.matches('incident'), isTrue);
    expect(p.matches('drone'), isFalse);
    expect(visibleProcessRoles(['ROLE_ADMIN']), processRoles);
    expect(visibleProcessRoles(['TECHNICIAN']), ['LOCKER_TECHNICIAN']);
    expect(visibleProcessRoles(['MAINTENANCE']), ['DRONE_TECHNICIAN']);
    expect(visibleProcessRoles(['CUSTOMER']), ['CUSTOMER']);
  });
}
