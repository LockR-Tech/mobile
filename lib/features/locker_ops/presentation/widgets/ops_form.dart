import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/core/theme/shadcn_theme.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/ops_widgets.dart';
import 'package:smart_laundry_locker/shared/widgets/optional_text.dart';

/// Thành phần dựng form đặt dịch vụ (Thuê tủ, Gửi hàng bằng drone): cùng thẻ trắng bo 16, viền
/// xanh khi đang chọn / đang nhập, thanh giá ở đáy — để các trang đặt trông như nhau.

const _tapDuration = Duration(milliseconds: 160);

/// Thanh cố định ở đáy form: thẻ "Tạm tính" và nút đặt.
class OpsBottomBar extends StatelessWidget {
  const OpsBottomBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      16,
      16,
      16,
      MediaQuery.paddingOf(context).bottom + 16,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, -4),
        ),
      ],
    ),
    child: child,
  );
}

/// Một dòng giảm trừ trong [OpsPriceCard] (mã giảm giá, điểm thưởng).
typedef OpsPriceLine = ({String text, Color color});

/// Thẻ "Tạm tính" nền navy: dịch vụ + các khoản giảm bên trái, số tiền bên phải.
class OpsPriceCard extends StatelessWidget {
  const OpsPriceCard({
    required this.caption,
    required this.total,
    required this.original,
    this.lines = const [],
    this.icon = LucideIcons.wallet,
    this.totalKey,
    super.key,
  });

  /// `Thuê tủ · 4 giờ`, `Giao bằng drone · 1 kg`.
  final String caption;

  /// Số tiền sau giảm trừ.
  final int total;

  /// Giá gốc — gạch ngang khi khác [total].
  final int original;
  final List<OpsPriceLine> lines;
  final IconData icon;
  final Key? totalKey;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [opsDark, AISLShadcnTheme.navySecondary],
      ),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(icon, color: Colors.white70, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.commonSubtotal,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  caption,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                for (final line in lines)
                  Text(
                    line.text,
                    style: TextStyle(
                      color: line.color,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (total != original)
              Text(
                fmtPrice(original),
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 13,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            Text(
              fmtPrice(total),
              key: totalKey,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

/// Chip chọn một trong nhiều: trắng viền nhạt, chọn thì nền xanh chữ trắng.
class OpsChoiceChip extends StatelessWidget {
  const OpsChoiceChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    avatar: icon == null
        ? null
        : Icon(icon, size: 16, color: selected ? Colors.white : opsPrimary),
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    backgroundColor: Colors.white,
    selectedColor: opsPrimary,
    side: BorderSide(color: selected ? opsPrimary : opsBorder),
    labelStyle: TextStyle(
      color: selected ? Colors.white : opsDark,
      fontWeight: FontWeight.w700,
    ),
    onSelected: (_) => onSelected(),
  );
}

/// Ô icon bo góc ở đầu thẻ chọn (tủ, điểm lấy hàng…).
class OpsIconTile extends StatelessWidget {
  const OpsIconTile(this.icon, {this.color = opsPrimary, super.key});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: _tapDuration,
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: color, size: 20),
  );
}

/// Thẻ trắng bo 16 chạm được: ô icon + tiêu đề + dòng phụ + icon cuối.
class OpsPickTile extends StatelessWidget {
  const OpsPickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing = LucideIcons.chevronRight,
    this.accent = opsPrimary,
    this.borderColor = opsBorder,
    this.titleLines = 1,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final IconData trailing;
  final Color accent;
  final Color borderColor;
  final int titleLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return AnimatedContainer(
      duration: _tapDuration,
      decoration: BoxDecoration(color: Colors.white, borderRadius: radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: borderColor),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                OpsIconTile(icon, color: accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: titleLines,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: opsDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          color: opsMutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(trailing, color: opsMutedText, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Gom các [OpsField] vào một thẻ trắng, ngăn bằng vạch mảnh; viền xanh khi đang nhập.
class OpsFieldGroup extends StatefulWidget {
  const OpsFieldGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  State<OpsFieldGroup> createState() => _OpsFieldGroupState();
}

class _OpsFieldGroupState extends State<OpsFieldGroup> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: AnimatedContainer(
        duration: _tapDuration,
        decoration: BoxDecoration(color: Colors.white, borderRadius: radius),
        // Vẽ viền ở lớp trên để viền dày lên không đẩy nội dung.
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: _focused ? opsPrimary : opsBorder,
            width: _focused ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            for (final (index, child) in widget.children.indexed) ...[
              if (index > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 46,
                  color: opsBorder,
                ),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// Ô nhập không viền nằm trong [OpsFieldGroup]: nhãn nổi lên trên khi có chữ.
class OpsField extends StatelessWidget {
  const OpsField({
    required this.controller,
    required this.label,
    this.fieldKey,
    this.icon,
    this.hint,
    this.suffix,
    this.keyboard,
    this.maxLines = 1,
    this.textInputAction,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final Key? fieldKey;
  final IconData? icon;
  final String? hint;
  final String? suffix;
  final TextInputType? keyboard;
  final int maxLines;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) => TextField(
    key: fieldKey,
    controller: controller,
    keyboardType: keyboard,
    textInputAction: textInputAction,
    minLines: 1,
    maxLines: maxLines,
    scrollPadding: const EdgeInsets.all(80),
    style: const TextStyle(
      fontSize: 14.5,
      fontWeight: FontWeight.w600,
      color: opsDark,
    ),
    decoration: InputDecoration(
      label: OptionalText(label),
      hint: hint == null
          ? null
          : OptionalText(
              hint!,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w400,
                color: opsMutedText,
              ),
            ),
      suffixText: suffix,
      isDense: true,
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: EdgeInsets.fromLTRB(icon == null ? 14 : 0, 10, 14, 10),
      labelStyle: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: opsMutedText,
      ),
      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
        (states) => TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: states.contains(WidgetState.focused)
              ? opsPrimary
              : opsMutedText,
        ),
      ),
      hintStyle: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: Color(0xFF94A3B8),
      ),
      suffixStyle: const TextStyle(fontSize: 13, color: opsMutedText),
      prefixIcon: icon == null ? null : Icon(icon, size: 18),
      prefixIconConstraints: const BoxConstraints(minWidth: 46, minHeight: 52),
      prefixIconColor: WidgetStateColor.resolveWith(
        (states) =>
            states.contains(WidgetState.focused) ? opsPrimary : opsMutedText,
      ),
    ),
  );
}

/// Dòng chú thích nhỏ dưới một nhóm ô.
class OpsHint extends StatelessWidget {
  const OpsHint(
    this.text, {
    this.color = opsMutedText,
    this.textKey,
    super.key,
  });

  final String text;
  final Color color;
  final Key? textKey;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: OptionalText(
      text,
      key: textKey,
      style: TextStyle(fontSize: 12, color: color, height: 1.4),
    ),
  );
}

/// Phần chỉ có lúc này lúc khác: mở ra / thu lại êm thay vì giật.
class OpsReveal extends StatelessWidget {
  const OpsReveal({required this.child, super.key});

  /// null ⇒ ẩn.
  final Widget? child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOutCubic,
    alignment: Alignment.topCenter,
    child: child ?? const SizedBox(width: double.infinity),
  );
}
