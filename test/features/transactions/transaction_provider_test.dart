import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/transactions/application/use_cases/get_spending_stats_use_case.dart';
import 'package:smart_laundry_locker/features/transactions/application/use_cases/get_total_by_method_use_case.dart';
import 'package:smart_laundry_locker/features/transactions/application/use_cases/get_transactions_use_case.dart';
import 'package:smart_laundry_locker/features/transactions/infrastructure/data_sources/transaction_remote_data_source_impl.dart';
import 'package:smart_laundry_locker/features/transactions/infrastructure/repositories/transaction_repository_impl.dart';
import 'package:smart_laundry_locker/features/transactions/presentation/pages/transactions_page.dart';
import 'package:smart_laundry_locker/features/transactions/presentation/providers/transaction_provider.dart';

import '../../helpers/test_helpers.dart';

void main() {
  test('TransactionProvider loại bỏ giao dịch ví và giữ giao dịch SePay QR', () async {
    final mock = createMockApiClient();
    mock.adapter.onGet(
      '/api/wallet/transactions',
      (server) => server.reply(200, {
        'data': [
          {
            'id': 1,
            'type': 'CREDIT',
            'source': 'TOPUP',
            'amount': 50000,
            'balanceAfter': 50000,
            'description': 'Nạp tiền vào ví',
            'createdAt': '2026-12-05T08:00:00',
          },
          {
            'id': 2,
            'type': 'DEBIT',
            'source': 'ORDER_PAYMENT',
            'amount': 12000,
            'balanceAfter': 38000,
            'orderCode': 'ORD-STG-1',
            'description': 'Thanh toán đơn bằng ví',
            'createdAt': '2026-12-05T08:30:00',
          },
          {
            'id': -252,
            'type': 'DEBIT',
            'source': 'SEPAY',
            'amount': 4000,
            'balanceAfter': 0,
            'relatedOrderId': 252,
            'orderCode': 'ORD-20261205-S1F4DG',
            'description': '[Giả lập] Thanh toán đơn #252',
            'createdAt': '2026-12-05T08:59:00',
          },
          {
            'id': -253,
            'type': 'DEBIT',
            'source': 'SEPAY',
            'amount': 6000,
            'balanceAfter': 0,
            'relatedOrderId': 252,
            'orderCode': 'ORD-20261205-S1F4DG',
            'description': '[Giả lập] Thanh toán gia hạn thời gian đơn #252',
            'createdAt': '2026-12-05T09:02:00',
          },
        ],
      }),
    );

    final repo = TransactionRepositoryImpl(
      TransactionRemoteDataSourceImpl(mock.apiClient),
    );
    final provider = TransactionProvider(
      getTransactionsUseCase: GetTransactionsUseCase(repo),
      getSpendingStatsUseCase: GetSpendingStatsUseCase(repo),
      getTotalByMethodUseCase: GetTotalByMethodUseCase(repo),
    );

    await provider.fetchTransactions(refresh: true);

    expect(provider.transactions.map((t) => t.id), ['-253', '-252']);
    expect(provider.spendingStats?.totalExpense, 10000);
    expect(provider.spendingStats?.transactionCount, 2);
    expect(provider.getMethodCount('SEPAY'), 2);
    expect(provider.getMethodAmount('SEPAY'), 10000);
    expect(provider.getMethodCount('WALLET'), 0);
    provider.dispose();
  });

  testWidgets('TransactionsPage không hiện icon/chỉ số ví, vẫn hiện giao dịch SePay', (tester) async {
    final mock = createMockApiClient();
    mock.adapter.onGet(
      '/api/wallet/transactions',
      (server) => server.reply(200, {
        'data': [
          {
            'id': 1,
            'type': 'CREDIT',
            'source': 'TOPUP',
            'amount': 50000,
            'balanceAfter': 50000,
            'description': 'Nạp tiền vào ví',
            'createdAt': '2026-12-05T08:00:00',
          },
          {
            'id': -252,
            'type': 'DEBIT',
            'source': 'SEPAY',
            'amount': 4000,
            'balanceAfter': 0,
            'relatedOrderId': 252,
            'orderCode': 'ORD-20261205-S1F4DG',
            'description': '[Giả lập] Thanh toán đơn #252',
            'createdAt': '2026-12-05T08:59:00',
          },
          {
            'id': -253,
            'type': 'DEBIT',
            'source': 'SEPAY',
            'amount': 6000,
            'balanceAfter': 0,
            'relatedOrderId': 252,
            'orderCode': 'ORD-20261205-S1F4DG',
            'description': '[Giả lập] Thanh toán gia hạn thời gian đơn #252',
            'createdAt': '2026-12-05T09:02:00',
          },
        ],
      }),
    );

    final repo = TransactionRepositoryImpl(
      TransactionRemoteDataSourceImpl(mock.apiClient),
    );
    final provider = TransactionProvider(
      getTransactionsUseCase: GetTransactionsUseCase(repo),
      getSpendingStatsUseCase: GetSpendingStatsUseCase(repo),
      getTotalByMethodUseCase: GetTotalByMethodUseCase(repo),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TransactionsPage(provider: provider),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lịch sử giao dịch'), findsOneWidget);
    expect(find.byIcon(LucideIcons.wallet), findsNothing);
    expect(find.byIcon(Icons.account_balance_wallet_rounded), findsNothing);
    expect(find.byIcon(Icons.account_balance_wallet_outlined), findsNothing);
    expect(find.text('Tổng tiền vào'), findsNothing);
    expect(find.text('Biến động ròng:'), findsNothing);
    expect(find.text('Ví Lock.R'), findsNothing);
    expect(find.text('Nạp tiền ví'), findsNothing);
    expect(find.text('Rút tiền về STK'), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
    await tester.pumpAndSettle();

    expect(find.text('Thanh toán đơn qua Cổng SePay QR'), findsNWidgets(2));
    expect(find.textContaining('SD:'), findsNothing);

    provider.dispose();
  });
}
