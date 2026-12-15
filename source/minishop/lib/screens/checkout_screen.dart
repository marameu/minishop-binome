import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/shop_scope.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    return PopScope(
      canPop: !shop.submitting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Votre commande')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Dernière étape',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Commande de démonstration : aucun paiement et aucune livraison réelle.',
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _name,
                      enabled: !shop.submitting,
                      decoration: const InputDecoration(
                        labelText: 'Nom complet',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) => (value ?? '').trim().length < 3
                          ? 'Saisissez votre nom complet (3 caractères minimum).'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phone,
                      enabled: !shop.submitting,
                      decoration: const InputDecoration(
                        labelText: 'Téléphone',
                        hintText: 'Ex. 20 123 456 ou +216 20 123 456',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9+\s()-]'),
                        ),
                      ],
                      validator: (value) {
                        final digits = (value ?? '').replaceAll(
                          RegExp(r'\D'),
                          '',
                        );
                        return digits.length < 8 || digits.length > 15
                            ? 'Saisissez un numéro valide (8 à 15 chiffres).'
                            : null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _address,
                      enabled: !shop.submitting,
                      decoration: const InputDecoration(
                        labelText: 'Adresse et ville',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      minLines: 2,
                      maxLines: 4,
                      validator: (value) => (value ?? '').trim().length < 10
                          ? 'Précisez votre adresse et votre ville (10 caractères minimum).'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Récapitulatif',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 12),
                            for (final entry in shop.cart.entries)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${entry.value} × ${shop.productById(entry.key).title}',
                                      ),
                                    ),
                                    Text(
                                      '${(shop.productById(entry.key).price * entry.value).toStringAsFixed(2)} DT',
                                    ),
                                  ],
                                ),
                              ),
                            const Divider(),
                            Text(
                              'Total : ${shop.cartTotal.toStringAsFixed(2)} DT',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: shop.submitting || shop.cart.isEmpty
                          ? null
                          : () async {
                              if (!_formKey.currentState!.validate()) return;
                              FocusScope.of(context).unfocus();
                              try {
                                await shop.placeOrder(
                                  customer: _name.text,
                                  phone: _phone.text,
                                  address: _address.text,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Commande de démonstration enregistrée !',
                                    ),
                                  ),
                                );
                                Navigator.pop(context, true);
                              } catch (_) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Enregistrement impossible. Votre panier est conservé : réessayez.',
                                    ),
                                  ),
                                );
                              }
                            },
                      icon: shop.submitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(
                        shop.submitting
                            ? 'Enregistrement…'
                            : 'Confirmer la commande simulée',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
