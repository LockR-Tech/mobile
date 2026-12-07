import 'package:flutter/material.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';

import 'onboarding_controller.dart';

/// Nút "Xem quy trình xử lý" đặt ngay tại màn hình có tình huống (F3-G24): mở thẳng sơ đồ [process].
/// [process] phải có trong `assets/onboarding/processes.json` (test/onboarding/process_content_test.dart kiểm).
class ProcessLinkButton extends StatelessWidget {
  const ProcessLinkButton({super.key, required this.process, this.dense = false, this.color});

  final String process;

  /// Bản nhỏ cho thanh đầu trang / thẻ chật.
  final bool dense;
  final Color? color;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        key: ValueKey('process-link-$process'),
        style: TextButton.styleFrom(
          foregroundColor: color,
          visualDensity: dense ? VisualDensity.compact : null,
          padding: dense ? const EdgeInsets.symmetric(horizontal: 6) : null,
          textStyle: TextStyle(fontSize: dense ? 12.5 : 13.5, fontWeight: FontWeight.w600),
        ),
        onPressed: () => OnboardingController.instance.openProcesses(focus: process),
        icon: Icon(Icons.account_tree_outlined, size: dense ? 16 : 18),
        label: Text(context.l10n.processView),
      );
}
