import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/cart.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('All items will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (confirmed == true) {
      context.read<Cart>().clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
        actions: [
          IconButton(
            onPressed: () => _confirmClear(context),
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear cart',
          ),
        ],
      ),
      body: Consumer<Cart>(
        builder: (context, cart, _) {
          if (cart.items.isEmpty) {
            return const Center(child: Text('Cart is empty'));
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final b = cart.items[index];
                    final qty = cart.qtyOf(b);
                    return ListTile(
                      title: Text(b.title),
                      subtitle: Text('${b.price} ₸  ×$qty'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => cart.decrement(b),
                            icon: const Icon(Icons.remove),
                            tooltip: 'Decrease',
                          ),
                          IconButton(
                            onPressed: () => cart.increment(b),
                            icon: const Icon(Icons.add),
                            tooltip: 'Increase',
                          ),
                          IconButton(
                            onPressed: () => cart.remove(b),
                            icon: const Icon(Icons.close),
                            tooltip: 'Remove',
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Consumer<Cart>(
                  builder: (context, c, child) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      child!,
                      Text(
                        'Total: ${c.total} ₸',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long),
                      SizedBox(width: 8),
                      Text('Total', style: TextStyle(fontSize: 18)),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}