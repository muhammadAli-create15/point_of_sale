import 'package:flutter/material.dart';

class PaymentMethodTile extends StatelessWidget {
  final String method;
  final bool selected;
  final VoidCallback onTap;

  const PaymentMethodTile({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected ? Colors.indigo.withOpacity(0.1) : Colors.white,
      elevation: selected ? 4 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(_getIcon(method), color: Colors.indigo),
        title: Text(method),
        trailing: selected
            ? const Icon(Icons.check_circle, color: Colors.indigo)
            : null,
        onTap: onTap,
      ),
    );
  }

  IconData _getIcon(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return Icons.money;
      case 'mobile money':
        return Icons.phone_android;
      case 'card':
        return Icons.credit_card;
      default:
        return Icons.payment;
    }
  }
}
