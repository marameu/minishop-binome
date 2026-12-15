import 'package:flutter/material.dart';

import '../state/shop_scope.dart';
import '../widgets/empty_state.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final orders = ShopScope.of(context).orders;
    return Scaffold(
      appBar: AppBar(title: const Text('Mes commandes')),
      body: orders.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Aucune commande pour le moment',
              message: 'Vos commandes de démonstration apparaîtront ici après validation.',
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final date = MaterialLocalizations.of(context)
                        .formatMediumDate(order.date);
                    return Card(
                      child: ExpansionTile(
                        key: PageStorageKey(order.id),
                        leading: const Icon(Icons.receipt_long),
                        title: Text(
                          '${order.total.toStringAsFixed(2)} DT',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '$date · ${order.itemCount} article(s)\nCommande simulée',
                        ),
                        childrenPadding: const EdgeInsets.all(16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                    Text(
                            order.id,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 12),
                          Text(order.customer),
                          Text(order.phone),
                          Text(order.address),
                          const Divider(),
                          for (final line in order.lines)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${line.quantity} × ${line.title}',
                                    ),
                                  ),
                                  Text('${line.total.toStringAsFixed(2)} DT'),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
