import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/etat_visuel.dart';
import '../../../../core/widgets/product_image.dart';
import '../../../../domain/entities/app_entities.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.currency,
    required this.onTap,
  });

  final ProductView product;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadii.md,
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              ProductImageWidget(imagePath: product.imagePath),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      product.categoryName ?? '-',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(AppFormatters.money(product.price, currency: currency)),
                  ],
                ),
              ),
              EtatChip.stock(bas: product.isLowStock, label: '${product.stockQty}'),
            ],
          ),
        ),
      ),
    );
  }
}
