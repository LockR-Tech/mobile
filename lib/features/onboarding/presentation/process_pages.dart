import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

import '../domain/process_models.dart';
import 'tour_anchor.dart';

/// Việc người xem làm được từ một bước của sơ đồ (F3-G24).
class ProcessActions {
  const ProcessActions({
    required this.openScreen,
    required this.canRunTour,
    required this.runTour,
    required this.openManual,
  });

  /// Đóng trang quy trình rồi mở route của app.
  final void Function(String route) openScreen;

  /// Nhóm hướng dẫn chạy được trên app ⇒ "Xem hướng dẫn từng bước"; không ⇒ "Xem HDSD" (ảnh + chữ).
  final bool Function(String group) canRunTour;
  final void Function(String group) runTour;
  final void Function(String group) openManual;
}

const _navy = Color(0xFF0A2342);
const _navy2 = Color(0xFF12355B);
const _surface = Color(0xFFF6F8FB);
const _line = Color(0xFFCBD5E1);
const _text = Color(0xFF0F172A);
const _body = Color(0xFF334155);
const _muted = Color(0xFF64748B);
const _dec = Color(0xFFB45309);
const _decBg = Color(0xFFFFF7E6);
const _decLine = Color(0xFFF2C46D);
const _ok = Color(0xFF15803D);
const _okBg = Color(0xFFECF8F0);
const _okLine = Color(0xFF9ED3B0);
const _select = Color(0xFF3B82F6);

/// Màu thẻ người làm: `you` = bước của chính người xem.
const _actorColors = <String, (Color, Color)>{
  'you': (Color(0xFFE8F1F9), Color(0xFF1E5A8A)),
  'SYSTEM': (Color(0xFFEEF2F6), Color(0xFF475569)),
  'CUSTOMER': (Color(0xFFFDF1E4), Color(0xFF8A4B0F)),
  'ADMIN': (Color(0xFFEDE9FE), Color(0xFF5B21B6)),
  'LOCKER_TECHNICIAN': (Color(0xFFCCFBF1), Color(0xFF115E59)),
  'DRONE_TECHNICIAN': (Color(0xFFE0E7FF), Color(0xFF3730A3)),
};

String processActorLabel(BuildContext context, String actor) {
  final l10n = context.l10n;
  return switch (actor) {
    'you' => l10n.processActorYou,
    'SYSTEM' => l10n.processActorSystem,
    'CUSTOMER' => l10n.processActorCustomer,
    'ADMIN' => l10n.processActorAdmin,
    'LOCKER_TECHNICIAN' => l10n.processActorLockerTech,
    'DRONE_TECHNICIAN' => l10n.processActorDroneTech,
    _ => actor,
  };
}

/// Danh sách "Quy trình xử lý" (F3-G24): chỉ quy trình của vai trò đang dùng; admin xem mọi vai trò (chọn bằng chip).
class ProcessListPage extends StatefulWidget {
  const ProcessListPage({
    super.key,
    required this.processes,
    required this.viewerRoles,
    required this.actions,
    this.focus,
  });

  final List<HandlingProcess> processes;

  /// Vai trò của người xem (đã chuẩn hoá) — bước của vai trò đó ghi "Bạn".
  final List<String> viewerRoles;
  final ProcessActions actions;

  /// Mở thẳng sơ đồ này (nút "Xem quy trình xử lý" ở màn hình có tình huống).
  final String? focus;

  @override
  State<ProcessListPage> createState() => _ProcessListPageState();
}

class _ProcessListPageState extends State<ProcessListPage> {
  late final List<String> _roles = [
    for (final r in processRoles)
      if (widget.processes.any((p) => p.role == r)) r,
  ];
  late String? _role = _initialRole();
  String _query = '';

  String? _initialRole() {
    final focus = widget.processes.where((p) => p.id == widget.focus).firstOrNull;
    if (focus != null) return focus.role;
    for (final r in widget.viewerRoles) {
      if (_roles.contains(r)) return r;
    }
    return _roles.firstOrNull;
  }

  @override
  void initState() {
    super.initState();
    final focus = widget.processes.where((p) => p.id == widget.focus).firstOrNull;
    if (focus != null) WidgetsBinding.instance.addPostFrameCallback((_) => _open(focus));
  }

  void _open(HandlingProcess p) {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: processRouteName),
        builder: (_) => ProcessFlowPage(process: p, self: widget.viewerRoles.contains(p.role), actions: widget.actions),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final english = L10n.isEnglish;
    final list = widget.processes.where((p) => p.role == _role && p.matches(_query)).toList();
    return Scaffold(
      key: const ValueKey('process-list'),
      backgroundColor: _surface,
      appBar: AppBar(title: Text(l10n.processTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(l10n.processSubtitle, style: const TextStyle(fontSize: 13, color: _muted, height: 1.4)),
          if (_roles.length > 1) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final r in _roles)
                  ChoiceChip(
                    key: ValueKey('process-role-$r'),
                    label: Text(
                      '${processActorLabel(context, r)} · ${widget.processes.where((p) => p.role == r).length}',
                    ),
                    selected: r == _role,
                    onSelected: (_) => setState(() => _role = r),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          TourAnchor(
            'processes-search',
            child: TextField(
              key: const ValueKey('process-search'),
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                hintText: l10n.processSearch,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(l10n.processEmpty, style: const TextStyle(color: _muted)),
            ),
          for (final (i, p) in list.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _itemAnchor(
                i == 0,
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    key: ValueKey('process-item-${p.id}'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _open(p),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFDCE3EB)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.title.of(english),
                                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: _text),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  p.summary.of(english),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12.5, color: _body, height: 1.35),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  l10n.processCounts(p.stepCount, p.decisionCount),
                                  style: const TextStyle(fontSize: 11.5, color: _muted),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: _muted),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Neo hướng dẫn chỉ trên phần tử đầu (mục đầu danh sách, bước đầu chạm được).
Widget _itemAnchor(bool on, Widget child) => on ? TourAnchor('processes-item', child: child) : child;
Widget _stepAnchor(bool on, Widget child) => on ? TourAnchor('processes-step', child: child) : child;

/// Tên route của các trang quy trình — để đóng hết trước khi mở màn hình / chạy hướng dẫn.
const processRouteName = 'lockr-process';

/// Sơ đồ dọc của một quy trình (F3-G24), cùng kiểu với web: thẻ bắt đầu → bước (số) / điểm rẽ nhánh (chữ, nhánh rẽ
/// sang phải) → kết quả. Chạm một bước có màn hình / hướng dẫn ⇒ hiện nút mở.
class ProcessFlowPage extends StatefulWidget {
  const ProcessFlowPage({super.key, required this.process, required this.self, required this.actions});

  final HandlingProcess process;

  /// Người xem đúng vai trò của quy trình: bước của vai trò đó ghi "Bạn".
  final bool self;
  final ProcessActions actions;

  @override
  State<ProcessFlowPage> createState() => _ProcessFlowPageState();
}

class _ProcessFlowPageState extends State<ProcessFlowPage> {
  String? _open;

  HandlingProcess get _p => widget.process;

  String? _actorKey(String? actor) => actor == null ? null : (actor == _p.role && widget.self ? 'you' : actor);

  String _date(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final english = L10n.isEnglish;
    final marks = _p.marks;
    final actors = <String>{};
    for (final n in _p.nodes) {
      final k = _actorKey(n.actor);
      if (k != null && n.kind != 'end') actors.add(k);
      for (final b in n.branches) {
        for (final o in b.options) {
          final ok = _actorKey(o.actor);
          if (ok != null) actors.add(ok);
        }
      }
    }
    final children = <Widget>[_StartCard(title: _p.startTitle.of(english), body: _p.startBody?.of(english))];
    final firstActionable = _p.nodes.where((n) => n.screens.isNotEmpty || n.tour != null).firstOrNull?.id;
    for (final (i, node) in _p.nodes.indexed) {
      final prev = i > 0 ? _p.nodes[i - 1] : null;
      children.add(_Arrow(label: prev?.kind == 'decision' ? prev?.next?.of(english) : null));
      children.add(
        _stepAnchor(
          node.id == firstActionable,
          _NodeCard(
            key: ValueKey('process-node-${node.id}'),
            node: node,
            mark: marks[node.id]!,
            actor: _actorKey(node.actor),
            open: _open == node.id,
            onToggle: () => setState(() => _open = _open == node.id ? null : node.id),
            actions: widget.actions,
          ),
        ),
      );
      for (final (bi, branch) in node.branches.indexed) {
        children.add(
          _Branch(
            label: branch.label.of(english),
            children: [
              for (final (oi, option) in branch.options.indexed)
                _OptionCard(
                  key: ValueKey('process-option-${node.id}-$bi-$oi'),
                  option: option,
                  actor: _actorKey(option.actor),
                  open: _open == '${node.id}/$bi/$oi',
                  onToggle: () => setState(() {
                    final key = '${node.id}/$bi/$oi';
                    _open = _open == key ? null : key;
                  }),
                  actions: widget.actions,
                ),
            ],
          ),
        );
      }
    }

    return Scaffold(
      key: ValueKey('process-flow-${_p.id}'),
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: Text(l10n.processRoleOf(processActorLabel(context, _p.role)), style: const TextStyle(fontSize: 15)),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: _navy,
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _p.title.of(english),
                  style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700, height: 1.3),
                ),
                const SizedBox(height: 4),
                Text(
                  _p.summary.of(english),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.82), fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MetaChip(l10n.processCounts(_p.stepCount, _p.decisionCount)),
                    _MetaChip(l10n.processVersion(_p.version, _date(_p.updated))),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
            child: TourAnchor(
              'processes-legend',
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final a in actors) _ActorChip(a),
                  _Chip(l10n.processDecision, bg: _decBg, fg: _dec, border: _decLine),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
            child: Text(l10n.processTapHint, style: const TextStyle(fontSize: 11.5, color: _muted)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(18, 0, 18, 28),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_p.note != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      _p.note!.of(english),
                      style: const TextStyle(fontSize: 11.5, color: _muted, height: 1.45),
                    ),
                  ),
                Text(
                  l10n.processSources(_p.sources.join(', ')),
                  style: const TextStyle(fontSize: 11.5, color: _muted, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11.5)),
  );
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {required this.bg, required this.fg, this.border, this.weight = FontWeight.w600});

  final String label;
  final Color bg;
  final Color fg;
  final Color? border;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(6),
      border: border != null ? Border.all(color: border!) : null,
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 11, color: fg, fontWeight: weight),
    ),
  );
}

class _ActorChip extends StatelessWidget {
  const _ActorChip(this.actor);

  final String actor;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _actorColors[actor] ?? _actorColors['SYSTEM']!;
    return _Chip(processActorLabel(context, actor), bg: bg, fg: fg);
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
    decoration: BoxDecoration(color: _navy2, borderRadius: BorderRadius.circular(14)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.play_arrow_rounded, size: 16, color: _navy),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.3),
              ),
            ),
          ],
        ),
        if (body != null) ...[
          const SizedBox(height: 5),
          Text(body!, style: const TextStyle(color: Color(0xFFDCE6F2), fontSize: 12.5, height: 1.45)),
        ],
      ],
    ),
  );
}

class _Arrow extends StatelessWidget {
  const _Arrow({this.label});

  final String? label;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 24,
    child: Stack(
      children: [
        Positioned(
          left: 23,
          top: 0,
          bottom: 0,
          child: CustomPaint(size: const Size(12, 24), painter: _ArrowPainter()),
        ),
        if (label != null && label!.isNotEmpty)
          Positioned(
            left: 38,
            top: 4,
            child: Text(
              label!,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: _dec),
            ),
          ),
      ],
    ),
  );
}

class _ArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _line
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(1, 0), Offset(1, size.height - 6), paint);
    final tri = Path()
      ..moveTo(-4, size.height - 7)
      ..lineTo(6, size.height - 7)
      ..lineTo(1, size.height)
      ..close();
    canvas.drawPath(tri, Paint()..color = _line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Nhánh rẽ: đường đứt nét màu vàng bên trái, nhãn nhánh, các lựa chọn.
class _Branch extends StatelessWidget {
  const _Branch({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 24),
    child: CustomPaint(
      painter: _DashedLeftPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 0, 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                label.toUpperCase(),
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: _dec, letterSpacing: 0.2),
              ),
            ),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class _DashedLeftPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _decLine
      ..strokeWidth = 2;
    for (double y = 0; y < size.height; y += 8) {
      canvas.drawLine(Offset(1, y), Offset(1, math.min(y + 4, size.height)), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Thẻ chạm được: viền xanh khi mở + nút "Mở màn hình này" / "Xem hướng dẫn từng bước" / "Xem HDSD".
class _Tappable extends StatelessWidget {
  const _Tappable({
    required this.screens,
    required this.tour,
    required this.open,
    required this.onToggle,
    required this.actions,
    required this.color,
    required this.border,
    required this.radius,
    required this.padding,
    required this.child,
  });

  final List<ProcessScreen> screens;
  final String? tour;
  final bool open;
  final VoidCallback onToggle;
  final ProcessActions actions;
  final Color color;
  final Color border;
  final double radius;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final route = screens.map((s) => s.mobile).whereType<String>().firstOrNull;
    final onWeb = route == null && screens.any((s) => s.web != null);
    final actionable = route != null || tour != null || onWeb;
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: open ? _select : border, width: open ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child,
          if (open)
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (route != null)
                    FilledButton.icon(
                      key: const ValueKey('process-open-screen'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _navy,
                        visualDensity: VisualDensity.compact,
                        textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      onPressed: () => actions.openScreen(route),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: Text(l10n.processOpenScreen),
                    ),
                  if (tour != null)
                    actions.canRunTour(tour!)
                        ? OutlinedButton.icon(
                            key: const ValueKey('process-run-tour'),
                            style: OutlinedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                            onPressed: () => actions.runTour(tour!),
                            icon: const Icon(Icons.play_circle_outline_rounded, size: 16),
                            label: Text(l10n.processRunGuide),
                          )
                        : OutlinedButton.icon(
                            key: const ValueKey('process-open-manual'),
                            style: OutlinedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                            onPressed: () => actions.openManual(tour!),
                            icon: const Icon(Icons.menu_book_rounded, size: 16),
                            label: Text(l10n.processOpenManual),
                          ),
                  if (onWeb) Text(l10n.processOnWeb, style: const TextStyle(fontSize: 12, color: _muted)),
                ],
              ),
            ),
        ],
      ),
    );
    if (!actionable) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(borderRadius: BorderRadius.circular(radius), onTap: onToggle, child: box),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.actor, required this.screens});

  final String? actor;
  final List<ProcessScreen> screens;

  @override
  Widget build(BuildContext context) {
    if (actor == null && screens.isEmpty) return const SizedBox.shrink();
    final english = L10n.isEnglish;
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Wrap(
        spacing: 5,
        runSpacing: 5,
        children: [
          if (actor != null) _ActorChip(actor!),
          for (final s in screens)
            _Chip(
              s.label.of(english),
              bg: Colors.white,
              fg: _navy2,
              border: const Color(0xFF9FB3C8),
              weight: FontWeight.w500,
            ),
        ],
      ),
    );
  }
}

class _NodeCard extends StatelessWidget {
  const _NodeCard({
    super.key,
    required this.node,
    required this.mark,
    required this.actor,
    required this.open,
    required this.onToggle,
    required this.actions,
  });

  final ProcessNode node;
  final String mark;
  final String? actor;
  final bool open;
  final VoidCallback onToggle;
  final ProcessActions actions;

  @override
  Widget build(BuildContext context) {
    final english = L10n.isEnglish;
    final decision = node.kind == 'decision';
    final end = node.kind == 'end';
    final stopped = end && node.outcome == 'stopped';
    final (Color bg, Color border, Color badge) = decision
        ? (_decBg, _decLine, _dec)
        : end
        ? (stopped
              ? (const Color(0xFFF3F4F6), const Color(0xFFD1D5DB), const Color(0xFF6B7280))
              : (_okBg, _okLine, _ok))
        : (Colors.white, const Color(0xFFDCE3EB), _navy);
    return _Tappable(
      screens: node.screens,
      tour: node.tour,
      open: open,
      onToggle: onToggle,
      actions: actions,
      color: bg,
      border: border,
      radius: 14,
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (decision)
                Padding(
                  padding: const EdgeInsets.all(2),
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: Container(
                      width: 20,
                      height: 20,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: badge, borderRadius: BorderRadius.circular(5)),
                      child: Transform.rotate(
                        angle: -math.pi / 4,
                        child: Text(
                          mark,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
                  child: Text(
                    mark,
                    style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  node.title.of(english),
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: _text, height: 1.3),
                ),
              ),
            ],
          ),
          if (node.body != null)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(node.body!.of(english), style: const TextStyle(fontSize: 12.5, color: _body, height: 1.45)),
            ),
          _Chips(actor: end ? null : actor, screens: node.screens),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    super.key,
    required this.option,
    required this.actor,
    required this.open,
    required this.onToggle,
    required this.actions,
  });

  final ProcessOption option;
  final String? actor;
  final bool open;
  final VoidCallback onToggle;
  final ProcessActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final english = L10n.isEnglish;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: _Tappable(
        screens: option.screens,
        tour: option.tour,
        open: open,
        onToggle: onToggle,
        actions: actions,
        color: Colors.white,
        border: const Color(0xFFE6D8BC),
        radius: 11,
        padding: const EdgeInsets.fromLTRB(11, 8, 11, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  option.title.of(english),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _text),
                ),
                if (option.recommended) _Chip(l10n.processRecommended, bg: _okBg, fg: _ok),
                if (option.outcome != null)
                  _Chip(
                    option.outcome == 'done' ? l10n.processEndsDone : l10n.processEndsHere,
                    bg: const Color(0xFFF1F5F9),
                    fg: const Color(0xFF475569),
                  ),
              ],
            ),
            if (option.body != null)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  option.body!.of(english),
                  style: const TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
                ),
              ),
            _Chips(actor: actor, screens: option.screens),
          ],
        ),
      ),
    );
  }
}
