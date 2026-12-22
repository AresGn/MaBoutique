import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/models/app_models.dart';
import '../../../../core/utils/formatters.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.currency,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
    required this.onPriceEdit,
  });

  final CartItem item;
  final String currency;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;
  final ValueChanged<int> onPriceEdit;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('cart_${item.productId}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: AppRadii.md,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(item.name, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  Text(
                    AppFormatters.money(item.price * item.qty, currency: currency),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _QtyButton(icon: Icons.remove, onTap: onDecrease),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        child: Text('${item.qty}', style: Theme.of(context).textTheme.titleMedium),
                      ),
                      _QtyButton(icon: Icons.add, onTap: onIncrease),
                    ],
                  ),
                  TextButton.icon(
                      onPressed: () => _showAmountDialog(
                        context,
                        title: context.l10n.tr('editItemPrice'),
                        initial: item.price,
                        onSubmit: onPriceEdit,
                      ),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(AppFormatters.money(item.price, currency: currency)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAmountDialog(
    BuildContext context, {
    required String title,
    required int initial,
    required ValueChanged<int> onSubmit,
  }) async {
    final controller = TextEditingController(text: '$initial');
    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.tr('cancel'))),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(int.tryParse(controller.text.trim()) ?? initial),
              child: Text(context.l10n.tr('save')),
            ),
          ],
        );
      },
    );
    if (result != null) {
      onSubmit(result);
    }
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadii.sm,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          borderRadius: AppRadii.sm,
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}
