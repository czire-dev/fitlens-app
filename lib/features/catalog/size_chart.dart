import 'package:flutter/material.dart';

const sevnSizeGuideTitle = 'SEVN Co. Oversized / Drop Shoulder Size Guide';

class SevnSizeGuideRow {
  const SevnSizeGuideRow({
    required this.size,
    required this.chestToFitInches,
    required this.chestToFitCentimeters,
    required this.flatWidthInches,
    required this.flatWidthCentimeters,
    required this.bodyLengthInches,
    required this.bodyLengthCentimeters,
    required this.sleeveInches,
    required this.sleeveCentimeters,
  });

  final String size;
  final String chestToFitInches;
  final String chestToFitCentimeters;
  final String flatWidthInches;
  final String flatWidthCentimeters;
  final String bodyLengthInches;
  final String bodyLengthCentimeters;
  final String sleeveInches;
  final String sleeveCentimeters;

  String formatPair(String inches, String centimeters) =>
      '$inches″ / $centimeters cm';
}

const sevnSizeGuideRows = [
  SevnSizeGuideRow(
    size: 'S',
    chestToFitInches: '34–36',
    chestToFitCentimeters: '86–91',
    flatWidthInches: '23',
    flatWidthCentimeters: '58',
    bodyLengthInches: '28',
    bodyLengthCentimeters: '71',
    sleeveInches: '10',
    sleeveCentimeters: '25',
  ),
  SevnSizeGuideRow(
    size: 'M',
    chestToFitInches: '38–40',
    chestToFitCentimeters: '97–102',
    flatWidthInches: '25',
    flatWidthCentimeters: '64',
    bodyLengthInches: '29',
    bodyLengthCentimeters: '74',
    sleeveInches: '10.5',
    sleeveCentimeters: '27',
  ),
  SevnSizeGuideRow(
    size: 'L',
    chestToFitInches: '42–44',
    chestToFitCentimeters: '107–112',
    flatWidthInches: '27',
    flatWidthCentimeters: '69',
    bodyLengthInches: '30',
    bodyLengthCentimeters: '76',
    sleeveInches: '11',
    sleeveCentimeters: '28',
  ),
  SevnSizeGuideRow(
    size: 'XL',
    chestToFitInches: '46–48',
    chestToFitCentimeters: '117–122',
    flatWidthInches: '29',
    flatWidthCentimeters: '74',
    bodyLengthInches: '31',
    bodyLengthCentimeters: '79',
    sleeveInches: '11.5',
    sleeveCentimeters: '29',
  ),
];

final sevnChartSizes = [for (final row in sevnSizeGuideRows) row.size];

Future<void> showSevnSizeChart(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text(sevnSizeGuideTitle),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'All measurements are shown in inches / centimeters.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        for (final row in sevnSizeGuideRows) ...[
          _SizeGuideCard(row: row),
          if (row != sevnSizeGuideRows.last) const SizedBox(height: 8),
        ],
        const SizedBox(height: 12),
        const Text(
          'Chest to fit is the measurement around your body. Shirt width is measured pit to pit with the shirt laid flat. For example, Medium is 25″ wide, or 50″ around the shirt.',
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  ),
);

class _SizeGuideCard extends StatelessWidget {
  const _SizeGuideCard({required this.row});

  final SevnSizeGuideRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Size ${row.size}', style: theme.textTheme.titleMedium),
            const Divider(height: 16),
            _Measurement(
              label: 'Chest to fit (in / cm)',
              value: row.formatPair(
                row.chestToFitInches,
                row.chestToFitCentimeters,
              ),
            ),
            _Measurement(
              label: 'Flat shirt width (in / cm)',
              value: row.formatPair(
                row.flatWidthInches,
                row.flatWidthCentimeters,
              ),
            ),
            _Measurement(
              label: 'Body length (in / cm)',
              value: row.formatPair(
                row.bodyLengthInches,
                row.bodyLengthCentimeters,
              ),
            ),
            _Measurement(
              label: 'Sleeve (in / cm)',
              value: row.formatPair(row.sleeveInches, row.sleeveCentimeters),
            ),
          ],
        ),
      ),
    );
  }
}

class _Measurement extends StatelessWidget {
  const _Measurement({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
