import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/data_repository.dart';
import '../../domain/models/game_command.dart';
import '../../domain/models/property_holding.dart';
import '../../domain/models/year_month.dart';
import '../../domain/pricing.dart';
import '../../state/derived_providers.dart';
import '../../state/game_notifier.dart';
import '../format.dart';

class AssetsTab extends ConsumerStatefulWidget {
  const AssetsTab({super.key});

  @override
  ConsumerState<AssetsTab> createState() => _AssetsTabState();
}

class _AssetsTabState extends ConsumerState<AssetsTab> {
  bool _financeCar = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameNotifierProvider);
    final carValue = ref.watch(carValueProvider);
    final propertyValue = ref.watch(propertyValueProvider);
    final disabled = state.gameOver != null;
    final now = YearMonth(year: state.currentYear, month: state.currentMonth);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cars · ${money(carValue)}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (state.cars.isEmpty)
                  const Text("You don't own a car yet.")
                else
                  for (final car in state.cars)
                    Builder(
                      builder: (context) {
                        // Computed live from current state every build --
                        // never captured once and reused, which is the bug
                        // the TS port's list-rendering had.
                        final months = monthsBetween(car.purchasedAt, now);
                        final value = carCurrentValue(car.purchasePrice, months);
                        final data = DataRepository.cars[car.catalogId];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(data?.name ?? car.catalogId),
                          subtitle: Text('owned ${months}mo · current value ${money(value)}'),
                          trailing: OutlinedButton(
                            onPressed: disabled
                                ? null
                                : () =>
                                    ref.read(gameNotifierProvider.notifier).dispatch(SellCar(carId: car.id)),
                            child: const Text('Sell'),
                          ),
                        );
                      },
                    ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _financeCar,
                  onChanged: (v) => setState(() => _financeCar = v ?? false),
                  title: const Text('Finance (20% down, 6% / 60 months)'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in DataRepository.cars.entries)
                      _CatalogTile(
                        title: entry.value.name,
                        subtitle: '${money(entry.value.price)} · maint ${money(entry.value.maintenance)}/mo',
                        enabled: !disabled && (entry.value.startYear ?? 0) <= state.currentYear,
                        disabledHint:
                            (entry.value.startYear ?? 0) > state.currentYear ? 'Available from ${entry.value.startYear}' : null,
                        onTap: () => ref
                            .read(gameNotifierProvider.notifier)
                            .dispatch(BuyCar(catalogId: entry.key, financed: _financeCar)),
                      ),
                  ],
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
                Text('Real estate · ${money(propertyValue)}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                for (final property in state.properties)
                  Builder(
                    builder: (context) {
                      final months = monthsBetween(property.purchasedAt, now);
                      final data = DataRepository.properties[property.type]!;
                      final value = propertyCurrentValue(property.purchasePrice, months, data.appreciationMultiplier);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(data.name),
                        subtitle: Text('owned ${months}mo · current value ${money(value)} · rent ${money(data.monthlyRent)}/mo'),
                        trailing: OutlinedButton(
                          onPressed: disabled
                              ? null
                              : () => ref
                                  .read(gameNotifierProvider.notifier)
                                  .dispatch(SellProperty(propertyId: property.id)),
                          child: const Text('Sell'),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in PropertyType.values)
                      Builder(builder: (context) {
                        final data = DataRepository.properties[type]!;
                        return _CatalogTile(
                          title: data.name,
                          subtitle: '${money(data.basePrice)} · rent ${money(data.monthlyRent)}/mo '
                              '· maint ${money(data.monthlyMaintenance)}/mo',
                          enabled: !disabled,
                          disabledHint: '20% down + 30-year mortgage @ 6%',
                          onTap: () => ref
                              .read(gameNotifierProvider.notifier)
                              .dispatch(BuyProperty(propertyType: type, financed: true)),
                        );
                      }),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CatalogTile extends StatelessWidget {
  const _CatalogTile({
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
    this.disabledHint,
  });

  final String title;
  final String subtitle;
  final bool enabled;
  final String? disabledHint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tile = SizedBox(
      width: 180,
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
    if (!enabled && disabledHint != null) {
      return Tooltip(message: disabledHint!, child: Opacity(opacity: 0.5, child: tile));
    }
    return tile;
  }
}
