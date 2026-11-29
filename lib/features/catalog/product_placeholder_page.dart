import 'package:flutter/material.dart';

import 'product.dart';

enum ProductPlaceholderKind { findMySize, tryInAr }

class ProductPlaceholderPage extends StatelessWidget {
  const ProductPlaceholderPage({
    super.key,
    required this.product,
    required this.selectedSize,
    required this.kind,
    this.onViewSizeChart,
  });

  final Product product;
  final String? selectedSize;
  final ProductPlaceholderKind kind;
  final VoidCallback? onViewSizeChart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSize = kind == ProductPlaceholderKind.findMySize;
    final icon = isSize
        ? Icons.straighten_rounded
        : Icons.photo_camera_outlined;

    return Scaffold(
      appBar: AppBar(title: Text(isSize ? 'Find my size' : 'Try in AR')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(icon, size: 44, color: colors.primary),
                  const SizedBox(height: 20),
                  Text(
                    product.name,
                    style: theme.textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  if (selectedSize case final size?) ...[
                    const SizedBox(height: 6),
                    Text('Selected size: $size', textAlign: TextAlign.center),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    isSize
                        ? 'Size recommendations are coming later. For now, use the size chart to choose your size.'
                        : 'Virtual try-on is coming later. You can explore this shirt using its product images.',
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  if (onViewSizeChart case final showChart?) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: showChart,
                      icon: const Icon(Icons.straighten_rounded),
                      label: const Text('View size chart'),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back to product'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
