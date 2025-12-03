// lib/screens/checkout_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

enum PaymentMethod { cash, card, transfer }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _address;
  late String _phone;
  PaymentMethod _method = PaymentMethod.cash;

  void _confirmPurchase() {
    final form = _formKey.currentState;
    if (form == null) return;
    if (!form.validate()) return;
    form.save();

    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    // Mostrar resumen y pedir confirmación final
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar compra'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nombre: $_name'),
            Text('Dirección: $_address'),
            Text('Teléfono: $_phone'),
            const SizedBox(height: 8),
            Text('Método de pago: ${_methodLabel(_method)}'),
            const SizedBox(height: 8),
            Text('Total: \$${cartProvider.total.toStringAsFixed(2)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              // Simula pago -> limpia carrito, cierra dialogs y vuelve al home
              cartProvider.clear();
              Navigator.of(ctx).pop(); // cierra el dialog
              Navigator.of(context).pop(); // cierra checkout
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Compra simulada exitosa')),
              );
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  String _methodLabel(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.cash:
        return 'Efectivo';
      case PaymentMethod.card:
        return 'Tarjeta';
      case PaymentMethod.transfer:
        return 'Transferencia';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Nombre'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Requerido';
                        return null;
                      },
                      onSaved: (v) => _name = v!.trim(),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Dirección'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Requerido';
                        return null;
                      },
                      onSaved: (v) => _address = v!.trim(),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Teléfono'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Requerido';
                        if (v.trim().length < 7) return 'Número inválido';
                        return null;
                      },
                      onSaved: (v) => _phone = v!.trim(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Método de pago',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    RadioListTile<PaymentMethod>(
                      title: const Text('Efectivo'),
                      value: PaymentMethod.cash,
                      groupValue: _method,
                      onChanged: (v) => setState(() => _method = v!),
                    ),
                    RadioListTile<PaymentMethod>(
                      title: const Text('Tarjeta'),
                      value: PaymentMethod.card,
                      groupValue: _method,
                      onChanged: (v) => setState(() => _method = v!),
                    ),
                    RadioListTile<PaymentMethod>(
                      title: const Text('Transferencia'),
                      value: PaymentMethod.transfer,
                      groupValue: _method,
                      onChanged: (v) => setState(() => _method = v!),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Total: \$${cart.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Botón confirmar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirmPurchase,
                child: const Text('Confirmar compra'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
