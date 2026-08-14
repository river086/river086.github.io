import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/data_repository.dart';
import '../../domain/models/game_command.dart';
import '../../domain/pricing.dart';
import '../../state/game_notifier.dart';
import '../format.dart';

Future<void> showStockBrowserModal(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => const _StockBrowserDialog(),
  );
}

class _StockBrowserDialog extends ConsumerStatefulWidget {
  const _StockBrowserDialog();

  @override
  ConsumerState<_StockBrowserDialog> createState() => _StockBrowserDialogState();
}

class _StockBrowserDialogState extends ConsumerState<_StockBrowserDialog> {
  final Map<String, double> _shares = {};

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameNotifierProvider);
    final disabled = state.gameOver != null;

    final grouped = <String, List<({String symbol, dynamic data})>>{};
    for (final item in DataRepository.listStocks()) {
      grouped.putIfAbsent(item.data.sector, () => []).add(item);
    }

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 640),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Buy stocks', style: Theme.of(context).textTheme.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Prices for ${state.currentYear}-${state.currentMonth.toString().padLeft(2, '0')} '
                  '· Cash ${money(state.portfolio.cash)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final sector in grouped.keys) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                      child: Text(
                        sector.toUpperCase(),
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(color: Theme.of(context).colorScheme.primary),
                      ),
                    ),
                    for (final item in grouped[sector]!)
                      _StockRow(
                        symbol: item.symbol,
                        name: item.data.name,
                        price: stockPrice(item.symbol, state.currentYear, state.currentMonth),
                        owned: state.portfolio.stocks[item.symbol] ?? 0,
                        shares: _shares[item.symbol] ?? 1,
                        disabled: disabled,
                        onSharesChanged: (v) => setState(() => _shares[item.symbol] = v),
                        onBuy: () => ref
                            .read(gameNotifierProvider.notifier)
                            .dispatch(BuyStock(symbol: item.symbol, shares: _shares[item.symbol] ?? 1)),
                        onSell: () => ref.read(gameNotifierProvider.notifier).dispatch(
                              SellStock(
                                symbol: item.symbol,
                                shares: (_shares[item.symbol] ?? 1).clamp(0, state.portfolio.stocks[item.symbol] ?? 0),
                              ),
                            ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({
    required this.symbol,
    required this.name,
    required this.price,
    required this.owned,
    required this.shares,
    required this.disabled,
    required this.onSharesChanged,
    required this.onBuy,
    required this.onSell,
  });

  final String symbol;
  final String name;
  final double price;
  final double owned;
  final double shares;
  final bool disabled;
  final ValueChanged<double> onSharesChanged;
  final VoidCallback onBuy;
  final VoidCallback onSell;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        children: [
          SizedBox(width: 56, child: Text(symbol, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(name, overflow: TextOverflow.ellipsis)),
          SizedBox(width: 70, child: Text('\$${price.toStringAsFixed(2)}', textAlign: TextAlign.right)),
          const SizedBox(width: 8),
          SizedBox(
            width: 56,
            child: TextFormField(
              initialValue: shares.toStringAsFixed(0),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(isDense: true),
              onChanged: (v) => onSharesChanged(double.tryParse(v) ?? shares),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Buy',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: disabled ? null : onBuy,
          ),
          if (owned > 0)
            IconButton(
              tooltip: 'Sell',
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: disabled ? null : onSell,
            ),
        ],
      ),
    );
  }
}
