import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/data_repository.dart';
import '../../domain/models/game_command.dart';
import '../../domain/pricing.dart';
import '../../state/derived_providers.dart';
import '../../state/game_notifier.dart';
import '../format.dart';
import '../modals/stock_browser_modal.dart';

class InvestTab extends ConsumerStatefulWidget {
  const InvestTab({super.key});

  @override
  ConsumerState<InvestTab> createState() => _InvestTabState();
}

class _InvestTabState extends ConsumerState<InvestTab> {
  String? _cryptoSymbol;
  double _cryptoUnits = 0.01;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameNotifierProvider);
    final stockValue = ref.watch(stockValueProvider);
    final cryptoValue = ref.watch(cryptoValueProvider);
    final disabled = state.gameOver != null;
    final cryptoItems = DataRepository.listCryptos(state.currentYear);

    // Bug fix: if the previously-selected symbol is no longer present in
    // the (year-filtered) item list, fall back to the first available one
    // instead of leaving the dropdown pointed at a value absent from its
    // own `items` -- computed per-build rather than mutated in place, so
    // the underlying selection only "sticks" once the user actually picks
    // something valid.
    final validSymbols = cryptoItems.map((c) => c.symbol).toSet();
    final effectiveSymbol = (_cryptoSymbol != null && validSymbols.contains(_cryptoSymbol))
        ? _cryptoSymbol
        : (cryptoItems.isNotEmpty ? cryptoItems.first.symbol : null);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Stocks · ${money(stockValue)}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: disabled ? null : () => showStockBrowserModal(context),
                  child: const Text('Browse 50 stocks'),
                ),
                const SizedBox(height: 8),
                if (state.portfolio.stocks.isEmpty)
                  const Text('No holdings yet.')
                else
                  for (final entry in state.portfolio.stocks.entries)
                    _HoldingRow(
                      symbol: entry.key,
                      quantity: entry.value,
                      price: stockPrice(entry.key, state.currentYear, state.currentMonth),
                      onSell: disabled
                          ? null
                          : () => ref
                              .read(gameNotifierProvider.notifier)
                              .dispatch(SellStock(symbol: entry.key, shares: entry.value)),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Crypto · ${money(cryptoValue)}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (cryptoItems.isEmpty)
                  const Text('Not yet available — BTC launches in 2009.')
                else ...[
                  Row(
                    children: [
                      DropdownButton<String>(
                        value: effectiveSymbol,
                        items: [
                          for (final c in cryptoItems)
                            DropdownMenuItem(
                              value: c.symbol,
                              child: Text(
                                '${c.symbol} · \$${cryptoPrice(c.symbol, state.currentYear, state.currentMonth).toStringAsFixed(2)}',
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => _cryptoSymbol = v),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 90,
                        child: TextFormField(
                          initialValue: _cryptoUnits.toString(),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(isDense: true),
                          onChanged: (v) => setState(() => _cryptoUnits = double.tryParse(v) ?? _cryptoUnits),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: disabled || effectiveSymbol == null
                            ? null
                            : () => ref
                                .read(gameNotifierProvider.notifier)
                                .dispatch(BuyCrypto(symbol: effectiveSymbol, units: _cryptoUnits)),
                        child: const Text('Buy'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: disabled || effectiveSymbol == null
                            ? null
                            : () => ref
                                .read(gameNotifierProvider.notifier)
                                .dispatch(SellCrypto(symbol: effectiveSymbol, units: _cryptoUnits)),
                        child: const Text('Sell'),
                      ),
                    ],
                  ),
                  Text('0.5% fee on buy/sell.', style: Theme.of(context).textTheme.bodySmall),
                ],
                if (state.portfolio.crypto.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final entry in state.portfolio.crypto.entries)
                    _HoldingRow(
                      symbol: entry.key,
                      quantity: entry.value,
                      price: cryptoPrice(entry.key, state.currentYear, state.currentMonth),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({required this.symbol, required this.quantity, required this.price, this.onSell});

  final String symbol;
  final double quantity;
  final double price;
  final VoidCallback? onSell;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(symbol, style: Theme.of(context).textTheme.titleSmall),
                Text(
                  '$quantity × \$${price.toStringAsFixed(2)} = ${money(quantity * price)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (onSell != null) OutlinedButton(onPressed: onSell, child: const Text('Sell all')),
        ],
      ),
    );
  }
}
