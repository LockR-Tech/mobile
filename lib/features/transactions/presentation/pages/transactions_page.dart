import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry_locker/core/network/api_client.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/core/theme/shadcn_theme.dart';
import 'package:smart_laundry_locker/features/transactions/domain/entities/transaction.dart';
import 'package:smart_laundry_locker/features/transactions/domain/entities/transaction_extensions.dart';
import 'package:smart_laundry_locker/features/transactions/domain/entities/spending_stats.dart';
import 'package:smart_laundry_locker/features/transactions/presentation/providers/transaction_injection.dart';
import 'package:smart_laundry_locker/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:smart_laundry_locker/shared/widgets/user_ui_kit.dart';
import 'package:smart_laundry_locker/shared/shared.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key, this.provider});

  @visibleForTesting
  final TransactionProvider? provider;

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late final TransactionProvider _provider;
  late final bool _ownsProvider;
  StreamSubscription<AppEvent>? _eventSub;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.provider == null;
    _provider =
        widget.provider ??
        TransactionInjection.provideTransactionProvider(ApiClient());
    // Vừa thanh toán xong một đơn, admin duyệt / từ chối hoàn tiền, hoặc socket
    // nối lại / app mở lại từ nền ⇒ tải lại lịch sử ngay.
    _eventSub = AppEventBus.instance.events.listen((event) {
      if (!mounted) return;
      if (event is PaymentCompletedEvent ||
          event is RefundUpdatedEvent ||
          event is RealtimeResyncEvent) {
        _provider.fetchTransactions(refresh: true, silent: true);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.fetchTransactions(refresh: true);
    });
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    if (_ownsProvider) {
      _provider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Consumer<TransactionProvider>(
          builder: (context, provider, child) {
            return Column(
              children: [
                BrandHeroHeader(
                  art: HeroArt.order,
                  title: context.l10n.txHistory,
                  subtitle: context.l10n.txSubtitle,
                  trailing: TourAnchor('my-tx-refresh', child: BrandCircleIconButton(
                    icon: Icons.refresh,
                    onTap: () => provider.fetchTransactions(refresh: true),
                  )),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => provider.fetchTransactions(refresh: true),
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 12),
                              // Thống kê chi tiêu & phân bổ dịch vụ theo kỳ (Ngày, Tháng, Năm, Tất cả)
                              _SpendingStatsCard(provider: provider),

                              const SizedBox(height: 16),

                              // Bộ lọc hình thức thanh toán (Cổng SePay QR)
                              TourAnchor('my-tx-filter', child: _PaymentMethodFilterBar(provider: provider)),

                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                        const _TransactionsSliverList(),
                        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SpendingStatsCard extends StatefulWidget {
  final TransactionProvider provider;

  const _SpendingStatsCard({required this.provider});

  @override
  State<_SpendingStatsCard> createState() => _SpendingStatsCardState();
}

class _SpendingStatsCardState extends State<_SpendingStatsCard> {
  bool _showMethodBreakdown = false;

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final stats = provider.spendingStats ?? SpendingStats.empty(provider.selectedPeriod);
    final period = provider.selectedPeriod;

    final expenseFmt = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    ).format(stats.totalExpense);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Period Selector Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.insights_rounded,
                    size: 18,
                    color: AISLShadcnTheme.navyPrimary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    context.l10n.txStats,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              if (provider.isLoadingStats)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Period Segment Tabs
          TourAnchor('my-tx-period', child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildPeriodTab(context.l10n.commonToday, 'DAY', period),
                _buildPeriodTab(context.l10n.txThisMonth, 'MONTH', period),
                _buildPeriodTab(context.l10n.txThisYear, 'YEAR', period),
                _buildPeriodTab(context.l10n.commonAll, 'ALL', period),
              ],
            ),
          )),
          const SizedBox(height: 16),

          // Summary Metrics Grid (Tổng chi tiêu & Số giao dịch)
          TourAnchor('my-tx-metrics', child: Row(
            children: [
              Expanded(
                child: _MetricItem(
                  label: context.l10n.txTotalSpent,
                  value: '-$expenseFmt',
                  valueColor: const Color(0xFFDC2626),
                  icon: Icons.arrow_outward_rounded,
                  iconBg: const Color(0xFFFEE2E2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricItem(
                  label: context.l10n.commonTransactions,
                  value: context.l10n.txCount(stats.transactionCount),
                  valueColor: AISLShadcnTheme.navyPrimary,
                  icon: Icons.receipt_long_rounded,
                  iconBg: const Color(0xFFE0F2FE),
                ),
              ),
            ],
          )),

          const SizedBox(height: 18),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 14),

          // Breakdown header with toggle tabs: [Theo dịch vụ] [Theo hình thức]
          TourAnchor('my-tx-breakdown', child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      _showMethodBreakdown ? Icons.qr_code_2_rounded : Icons.pie_chart_rounded,
                      size: 16,
                      color: const Color(0xFF475569),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _showMethodBreakdown ? context.l10n.txByMethod : context.l10n.txByService,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    _buildSubTab(
                      title: context.l10n.commonService,
                      isSelected: !_showMethodBreakdown,
                      onTap: () => setState(() => _showMethodBreakdown = false),
                    ),
                    _buildSubTab(
                      title: context.l10n.txMethod,
                      isSelected: _showMethodBreakdown,
                      onTap: () => setState(() => _showMethodBreakdown = true),
                    ),
                  ],
                ),
              ),
            ],
          )),
          const SizedBox(height: 12),

          // Services or Methods Breakdown List
          if (!_showMethodBreakdown)
            _ServiceBreakdownList(
              stats: stats,
              periodTransactions: provider.periodTransactions,
            )
          else
            _MethodBreakdownList(
              provider: provider,
              periodTransactions: provider.periodTransactions,
            ),
        ],
      ),
    );
  }

  Widget _buildSubTab({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AISLShadcnTheme.navyPrimary : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodTab(String title, String value, String current) {
    final isSelected = current == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => widget.provider.setPeriod(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? AISLShadcnTheme.navyPrimary
                  : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final IconData icon;
  final Color iconBg;

  const _MetricItem({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
    required this.iconBg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 15,
                  color: valueColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: valueColor,
              letterSpacing: -0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Danh sách tiến độ và chi tiêu cho từng dịch vụ
class _ServiceBreakdownList extends StatelessWidget {
  final SpendingStats stats;
  final List<Transaction> periodTransactions;

  const _ServiceBreakdownList({
    required this.stats,
    required this.periodTransactions,
  });

  @override
  Widget build(BuildContext context) {
    // Tính cả số tiền và số lượt từ cùng danh sách periodTransactions để luôn khớp nhau.
    double rentalAmt = 0;
    double sendAmt = 0;
    double laundryAmt = 0;
    double orderAmt = 0;
    double otherAmt = 0;

    int rentalCount = 0;
    int sendCount = 0;
    int laundryCount = 0;
    int orderCount = 0;
    int otherCount = 0;

    for (final tx in periodTransactions) {
      switch (tx.detectedService) {
        case 'RENTAL':
          rentalCount++;
          rentalAmt += tx.amount;
          break;
        case 'SEND':
          sendCount++;
          sendAmt += tx.amount;
          break;
        case 'LAUNDRY':
          laundryCount++;
          laundryAmt += tx.amount;
          break;
        case 'ORDER':
          orderCount++;
          orderAmt += tx.amount;
          break;
        default:
          otherCount++;
          otherAmt += tx.amount;
          break;
      }
    }

    final totalVolume = rentalAmt + sendAmt + laundryAmt + orderAmt + otherAmt;

    final services = <Map<String, dynamic>>[
      {
        'key': 'RENTAL',
        'title': context.l10n.txSvcSmartRental,
        'amount': rentalAmt,
        'count': rentalCount,
        'color': const Color(0xFF2563EB),
        'icon': Icons.inventory_2_rounded,
      },
      {
        'key': 'SEND',
        'title': context.l10n.txSvcSend,
        'amount': sendAmt,
        'count': sendCount,
        'color': const Color(0xFF7C3AED),
        'icon': Icons.local_shipping_rounded,
      },
      if (laundryAmt > 0 || laundryCount > 0)
        {
          'key': 'LAUNDRY',
          'title': context.l10n.txSvcLaundryLocker,
          'amount': laundryAmt,
          'count': laundryCount,
          'color': const Color(0xFF0D9488),
          'icon': Icons.local_laundry_service_rounded,
        },
      if (orderAmt > 0 || orderCount > 0)
        {
          'key': 'ORDER',
          'title': context.l10n.txSvcOtherOrder,
          'amount': orderAmt,
          'count': orderCount,
          'color': const Color(0xFF0369A1),
          'icon': Icons.shopping_bag_outlined,
        },
      if (otherAmt > 0 || otherCount > 0)
        {
          'key': 'OTHER',
          'title': context.l10n.enumOther,
          'amount': otherAmt,
          'count': otherCount,
          'color': const Color(0xFF64748B),
          'icon': Icons.receipt_long_rounded,
        },
    ];

    return Column(
      children: services.map((s) {
        final double amt = (s['amount'] as num).toDouble();
        final int cnt = s['count'] as int;
        final double ratio = totalVolume > 0 ? (amt / totalVolume).clamp(0.0, 1.0) : 0.0;
        final Color color = s['color'] as Color;
        final IconData icon = s['icon'] as IconData;
        final String title = s['title'] as String;

        final amtStr = NumberFormat.currency(
          locale: 'vi_VN',
          symbol: 'đ',
          decimalDigits: 0,
        ).format(amt);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 16, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          context.l10n.txCount(cnt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    amtStr,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 5,
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Danh sách tổng tiền và giao dịch cho từng hình thức thanh toán (SePay QR)
class _MethodBreakdownList extends StatelessWidget {
  final TransactionProvider provider;
  final List<Transaction> periodTransactions;

  const _MethodBreakdownList({
    required this.provider,
    required this.periodTransactions,
  });

  @override
  Widget build(BuildContext context) {
    final sepayAmt = provider.getMethodAmount('SEPAY');
    final vnpayAmt = provider.getMethodAmount('VNPAY');
    final cashAmt = provider.getMethodAmount('CASH');

    final sepayCnt = provider.getMethodCount('SEPAY');
    final vnpayCnt = provider.getMethodCount('VNPAY');
    final cashCnt = provider.getMethodCount('CASH');

    final totalVolume = sepayAmt + vnpayAmt + cashAmt;

    final methods = <Map<String, dynamic>>[
      {
        'key': 'SEPAY',
        'title': context.l10n.txSepay,
        'amount': sepayAmt,
        'count': sepayCnt,
        'color': const Color(0xFF0284C7),
        'icon': Icons.qr_code_2_rounded,
      },
      if (vnpayAmt > 0 || vnpayCnt > 0)
        {
          'key': 'VNPAY',
          'title': context.l10n.txVnpay,
          'amount': vnpayAmt,
          'count': vnpayCnt,
          'color': const Color(0xFFE11D48),
          'icon': Icons.credit_card_rounded,
        },
      if (cashAmt > 0 || cashCnt > 0)
        {
          'key': 'CASH',
          'title': context.l10n.payMethodCash,
          'amount': cashAmt,
          'count': cashCnt,
          'color': const Color(0xFF15803D),
          'icon': Icons.payments_outlined,
        },
    ];

    return Column(
      children: methods.map((m) {
        final double amt = (m['amount'] as num).toDouble();
        final int cnt = m['count'] as int;
        final double ratio = totalVolume > 0 ? (amt / totalVolume).clamp(0.0, 1.0) : 0.0;
        final Color color = m['color'] as Color;
        final IconData icon = m['icon'] as IconData;
        final String title = m['title'] as String;

        final amtStr = NumberFormat.currency(
          locale: 'vi_VN',
          symbol: 'đ',
          decimalDigits: 0,
        ).format(amt);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 16, color: color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          context.l10n.txCount(cnt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    amtStr,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 5,
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Thanh bộ lọc hình thức giao dịch (SePay QR)
class _PaymentMethodFilterBar extends StatelessWidget {
  final TransactionProvider provider;

  const _PaymentMethodFilterBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    bool hasHistory(String key) =>
        provider.selectedMethod == key || provider.getMethodCount(key) > 0;
    final filters = [
      {'key': 'ALL', 'label': context.l10n.txAllMethods, 'icon': Icons.tune_rounded},
      {'key': 'SEPAY', 'label': context.l10n.txSepayShort, 'icon': Icons.qr_code_2_rounded},
      if (hasHistory('VNPAY'))
        {'key': 'VNPAY', 'label': context.l10n.txVnpay, 'icon': Icons.credit_card_rounded},
      if (hasHistory('CASH'))
        {'key': 'CASH', 'label': context.l10n.payMethodCash, 'icon': Icons.payments_outlined},
    ];

    final currentFilter = filters.firstWhere(
      (f) => f['key'] == provider.selectedMethod,
      orElse: () => filters.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(
                Icons.filter_list_rounded,
                size: 16,
                color: Color(0xFF475569),
              ),
              SizedBox(width: 6),
              Text(
                context.l10n.txFilterByMethod,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF334155),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final f = filters[index];
              final key = f['key'] as String;
              final label = f['label'] as String;
              final icon = f['icon'] as IconData;
              final isSelected = provider.selectedMethod == key;
              final count = provider.getMethodCount(key);

              return InkWell(
                onTap: () => provider.setMethodFilter(key),
                borderRadius: BorderRadius.circular(10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AISLShadcnTheme.navyPrimary
                        : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AISLShadcnTheme.navyPrimary
                          : const Color(0xFFE2E8F0),
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AISLShadcnTheme.navyPrimary.withValues(alpha: 0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 14,
                        color: isSelected ? Colors.white : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.2)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Thẻ hiển thị tổng tiền cho hình thức giao dịch đang chọn
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AISLShadcnTheme.navySurface,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          currentFilter['icon'] as IconData,
                          size: 14,
                          color: AISLShadcnTheme.navyPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          provider.selectedMethod == 'ALL'
                              ? context.l10n.txAllCount(provider.getMethodCount('ALL'))
                              : context.l10n.txFilterCount(
                                  '${currentFilter['label']}',
                                  provider.getMethodCount(provider.selectedMethod),
                                ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Builder(
                  builder: (_) {
                    final totals = sumIncomeExpense(provider.filteredTransactions);
                    final fmt = NumberFormat.currency(
                      locale: 'vi_VN',
                      symbol: 'đ',
                      decimalDigits: 0,
                    );
                    return Text(
                      '-${fmt.format(totals.expense)}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFDC2626),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TransactionsSliverList extends StatelessWidget {
  const _TransactionsSliverList();

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final transactions = provider.filteredTransactions;

        if (provider.isLoading && provider.transactions.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: AppLoadingIndicator(
              fullScreen: true,
              message: context.l10n.txLoading,
            ),
          );
        }

        if (provider.error != null && provider.transactions.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      provider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    TextButton(
                      onPressed: () => provider.fetchTransactions(refresh: true),
                      child: Text(context.l10n.commonRetry),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (transactions.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      size: 28,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.txNone,
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.txNoMatch,
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Group by date
        final grouped = <String, List<Transaction>>{};
        for (final tx in transactions) {
          final key = DateFormat('dd/MM/yyyy').format(tx.createdAt.toLocal());
          (grouped[key] ??= []).add(tx);
        }

        // Flatten: [dateString, Transaction, Transaction, dateString, ...]
        final items = <dynamic>[];
        for (final entry in grouped.entries) {
          items.add(entry.key);
          items.addAll(entry.value);
        }

        final firstTx = items.indexWhere((e) => e is! String);
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = items[index];
              if (item is String) return _DateHeader(date: item);
              final tile = _MBStyleTransactionItem(transaction: item as Transaction);
              return index == firstTx ? TourAnchor('my-tx-first', child: tile) : tile;
            },
            childCount: items.length,
          ),
        );
      },
    );
  }
}

class _DateHeader extends StatelessWidget {
  final String date;
  const _DateHeader({required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Text(
        date,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: Color(0xFF475569),
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _MBStyleTransactionItem extends StatelessWidget {
  final Transaction transaction;
  const _MBStyleTransactionItem({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isCredit;
    final dotColor =
        isIncome ? const Color(0xFF16A34A) : const Color(0xFFEA580C);
    final amountSign = isIncome ? '+' : '-';
    final time =
        DateFormat('HH:mm').format(transaction.createdAt.toLocal());

    final amountFmt = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: 'đ',
      decimalDigits: 0,
    ).format(transaction.amount);

    // Method and service info
    final methodLabel = transaction.detectedMethodLabel;
    final methodIcon = transaction.detectedMethodIcon;
    final methodColor = transaction.detectedMethodColor;

    final serviceLabel = transaction.detectedServiceLabel;
    final serviceColor = transaction.detectedServiceColor;

    final statusText = context.l10n.commonSuccess;
    const statusColor = Color(0xFF16A34A);

    final title = transaction.displayTitle;
    final description = transaction.displayDescription;
    final content = [
      'GD: $amountSign$amountFmt | PT: $methodLabel',
      if (description.isNotEmpty) 'ND: $description',
    ].join('\n');

    return InkWell(
      onTap: () {
        showModalBottomSheet<void>(
          context: context,
          useRootNavigator: true,
          backgroundColor: Colors.white,
          showDragHandle: true,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          builder: (ctx) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$amountSign$amountFmt',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: dotColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF475569),
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        _dialogRow(context.l10n.txMethodLabel, methodLabel),
                        const SizedBox(height: 6),
                        _dialogRow(context.l10n.txType, serviceLabel),
                        const SizedBox(height: 6),
                        _dialogRow(
                          context.l10n.txDirection,
                          context.l10n.txDirect,
                        ),
                        const SizedBox(height: 6),
                        _dialogRow(
                          context.l10n.commonTime,
                          DateFormat('HH:mm:ss dd/MM/yyyy')
                              .format(transaction.createdAt.toLocal()),
                        ),
                        if (transaction.referenceId != null &&
                            transaction.referenceId!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          _dialogRow(context.l10n.txId, transaction.referenceId!),
                        ],
                        if (transaction.orderCode != null &&
                            transaction.orderCode!.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          _dialogRow(context.l10n.ddOrderCode, transaction.orderCode!),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: FilledButton.styleFrom(
                      backgroundColor: AISLShadcnTheme.navyPrimary,
                      minimumSize: const Size.fromHeight(46),
                    ),
                    child: Text(context.l10n.commonClose),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row with title & badges
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Badges row: Method badge + Service badge
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                // Method Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: methodColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: methodColor.withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(methodIcon, size: 12, color: methodColor),
                      const SizedBox(width: 4),
                      Text(
                        methodLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: methodColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Service Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: serviceColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    serviceLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: serviceColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Description / SMS text
            Text(
              content,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF64748B),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 6),

            // Time & Amount highlight
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: dotColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$amountSign$amountFmt',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: dotColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }
}
