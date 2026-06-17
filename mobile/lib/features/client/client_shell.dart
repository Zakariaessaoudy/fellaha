import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/models/api_models.dart';
import '../../core/network/api_client.dart';
import '../../core/services/fellah_api.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_widgets.dart';

class ClientShell extends StatefulWidget {
  const ClientShell({super.key});

  @override
  State<ClientShell> createState() => _ClientShellState();
}

class _ClientShellState extends State<ClientShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ClientProductsPage(),
      const ClientCartPage(),
      const ClientOrdersPage(),
      const ProfilePage(title: 'Profil client'),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            label: 'Produits',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Panier',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Commandes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class ClientProductsPage extends StatefulWidget {
  const ClientProductsPage({super.key});

  @override
  State<ClientProductsPage> createState() => _ClientProductsPageState();
}

class _ClientProductsPageState extends State<ClientProductsPage> {
  final _search = TextEditingController();
  List<Category> _categories = [];
  List<Product> _products = [];
  int? _categoryId;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        FellahApi.instance.categories(),
        FellahApi.instance.products(
          query: _search.text,
          categoryId: _categoryId,
        ),
      ]);
      _categories = results[0] as List<Category>;
      _products = results[1] as List<Product>;
    } catch (e) {
      _error = ApiClient.instance.errorMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Marché',
      actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      child: _loading
          ? const LoadingView()
          : _error != null
          ? StateView(
              icon: Icons.wifi_off,
              title: 'Produits indisponibles',
              message: _error,
              actionLabel: 'Réessayer',
              onAction: _load,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _load(),
                    decoration: InputDecoration(
                      hintText: 'Rechercher un produit',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        onPressed: _load,
                        icon: const Icon(Icons.arrow_forward),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text('Tous'),
                            selected: _categoryId == null,
                            onSelected: (_) {
                              setState(() => _categoryId = null);
                              _load();
                            },
                          ),
                        ),
                        ..._categories.map(
                          (category) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(category.name),
                              selected: _categoryId == category.id,
                              onSelected: (_) {
                                setState(() => _categoryId = category.id);
                                _load();
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_products.isEmpty)
                    const SizedBox(
                      height: 360,
                      child: StateView(
                        icon: Icons.inventory_2_outlined,
                        title: 'Aucun produit réel',
                        message:
                            'Le backend ne retourne aucun produit pour ce filtre.',
                      ),
                    )
                  else
                    ..._products.map(
                      (product) => _ProductCard(product: product),
                    ),
                ],
              ),
            ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(product: product),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              NetworkImageBox(url: product.imageUrl, width: 92, height: 92),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.categoryName ?? product.fellahName ?? '',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${moneyFormat.format(product.price)} / ${product.unit}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Stock: ${product.quantity}'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _quantity = 1;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return AppScaffold(
      title: product.name,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          NetworkImageBox(url: product.imageUrl, height: 240, radius: 18),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              StatusChip(product.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            product.description.isEmpty
                ? 'Aucune description.'
                : product.description,
          ),
          const SizedBox(height: 16),
          _InfoRow(
            label: 'Prix',
            value: '${moneyFormat.format(product.price)} / ${product.unit}',
          ),
          _InfoRow(label: 'Stock', value: '${product.quantity}'),
          _InfoRow(
            label: 'Fellah',
            value: product.fellahName ?? 'Non renseigné',
          ),
          _InfoRow(
            label: 'Catégorie',
            value: product.categoryName ?? 'Non renseignée',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Text('$_quantity', style: const TextStyle(fontSize: 20)),
              ),
              IconButton.filledTonal(
                onPressed: _quantity < product.quantity
                    ? () => setState(() => _quantity++)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _busy || product.quantity <= 0 ? null : _add,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_shopping_cart),
            label: const Text('Ajouter au panier'),
          ),
        ],
      ),
    );
  }

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      await FellahApi.instance.addToCart(widget.product.id, _quantity);
      if (mounted) showSnack(context, 'Produit ajouté au panier');
    } catch (e) {
      if (mounted) {
        showSnack(context, ApiClient.instance.errorMessage(e), error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class ClientCartPage extends StatefulWidget {
  const ClientCartPage({super.key});

  @override
  State<ClientCartPage> createState() => _ClientCartPageState();
}

class _ClientCartPageState extends State<ClientCartPage> {
  Cart? _cart;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _cart = await FellahApi.instance.cart();
    } catch (e) {
      _error = ApiClient.instance.errorMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Panier',
      actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      child: _loading
          ? const LoadingView()
          : _error != null
          ? StateView(
              icon: Icons.shopping_cart_outlined,
              title: 'Panier indisponible',
              message: _error,
              actionLabel: 'Réessayer',
              onAction: _load,
            )
          : _cart == null || _cart!.lines.isEmpty
          ? const StateView(
              icon: Icons.shopping_cart_checkout,
              title: 'Panier vide',
              message: 'Ajoutez un produit réel depuis le marché.',
            )
          : Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        ..._cart!.lines.map(_cartLine),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Total',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                Text(
                                  moneyFormat.format(_cart!.total),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_cart!.total < 20)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Minimum commande backend: 20 DH. Ajoutez des produits ou augmentez la quantité.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.muted),
                          ),
                        ),
                      FilledButton.icon(
                        onPressed: _busy || _cart!.total < 20
                            ? null
                            : _checkout,
                        icon: const Icon(Icons.lock_outline),
                        label: const Text('Passer commande'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _cartLine(CartLine line) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            NetworkImageBox(url: line.photoUrl, width: 72, height: 72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.productName,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(moneyFormat.format(line.unitPrice)),
                  Text('Sous-total: ${moneyFormat.format(line.subtotal)}'),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  onPressed: _busy
                      ? null
                      : () => _changeQty(line, line.quantity + 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
                Text(
                  '${line.quantity}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                IconButton(
                  onPressed: _busy
                      ? null
                      : () => line.quantity <= 1
                            ? _remove(line)
                            : _changeQty(line, line.quantity - 1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeQty(CartLine line, int quantity) async {
    await _mutate(
      () => FellahApi.instance.updateCartQuantity(line.productId, quantity),
    );
  }

  Future<void> _remove(CartLine line) async {
    await _mutate(() => FellahApi.instance.removeFromCart(line.productId));
  }

  Future<void> _checkout() async {
    final result = await showDialog<({String address, String city})>(
      context: context,
      builder: (_) => const _CheckoutDialog(),
    );
    if (result == null) return;
    await _mutate(
      () => FellahApi.instance.createOrder(
        address: result.address,
        city: result.city,
      ),
    );
    if (mounted) showSnack(context, 'Commande créée avec succès');
  }

  Future<void> _mutate(Future<Object?> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      await _load();
    } catch (e) {
      if (mounted) {
        showSnack(context, ApiClient.instance.errorMessage(e), error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _CheckoutDialog extends StatefulWidget {
  const _CheckoutDialog();

  @override
  State<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<_CheckoutDialog> {
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _city = TextEditingController(text: 'Agadir');

  @override
  void dispose() {
    _address.dispose();
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Adresse de livraison'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _address,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Adresse requise'
                  : null,
              decoration: const InputDecoration(labelText: 'Adresse'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _city,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Ville requise'
                  : null,
              decoration: const InputDecoration(labelText: 'Ville'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.pop(context, (
              address: _address.text.trim(),
              city: _city.text.trim(),
            ));
          },
          child: const Text('Commander'),
        ),
      ],
    );
  }
}

class ClientOrdersPage extends StatefulWidget {
  const ClientOrdersPage({super.key});

  @override
  State<ClientOrdersPage> createState() => _ClientOrdersPageState();
}

class _ClientOrdersPageState extends State<ClientOrdersPage> {
  List<Order> _orders = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _orders = await FellahApi.instance.clientOrders();
    } catch (e) {
      _error = ApiClient.instance.errorMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Mes commandes',
      actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      child: _loading
          ? const LoadingView()
          : _error != null
          ? StateView(
              icon: Icons.receipt_long_outlined,
              title: 'Commandes indisponibles',
              message: _error,
              actionLabel: 'Réessayer',
              onAction: _load,
            )
          : _orders.isEmpty
          ? const StateView(
              icon: Icons.receipt_long_outlined,
              title: 'Aucune commande',
              message: 'Les commandes réelles apparaîtront ici après checkout.',
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: _orders.map(_orderCard).toList(),
              ),
            ),
    );
  }

  Widget _orderCard(Order order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.number,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                StatusChip(order.status),
              ],
            ),
            const SizedBox(height: 8),
            Text('${order.city} • ${moneyFormat.format(order.total)}'),
            Text('${order.lines.length} ligne(s)'),
            if (order.status == 'EN_ATTENTE') ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _cancel(order),
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Annuler'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _cancel(Order order) async {
    try {
      await FellahApi.instance.cancelOrder(order.id);
      await _load();
      if (mounted) showSnack(context, 'Commande annulée');
    } catch (e) {
      if (mounted) {
        showSnack(context, ApiClient.instance.errorMessage(e), error: true);
      }
    }
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.title});

  final String title;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfile? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _profile = await FellahApi.instance.profile();
    } catch (e) {
      _error = ApiClient.instance.errorMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.title,
      child: _loading
          ? const LoadingView()
          : _error != null
          ? StateView(
              icon: Icons.person_off_outlined,
              title: 'Profil indisponible',
              message: _error,
              actionLabel: 'Réessayer',
              onAction: _load,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppColors.softGreen,
                              child: Text(
                                (_profile?.name.isNotEmpty == true
                                        ? _profile!.name[0]
                                        : 'F')
                                    .toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _profile?.name ?? '',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(_profile?.role ?? ''),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 28),
                        _InfoRow(label: 'Email', value: _profile?.email ?? ''),
                        _InfoRow(
                          label: 'Téléphone',
                          value: _profile?.phone ?? '',
                        ),
                        _InfoRow(
                          label: 'Localisation',
                          value: _profile?.location.isNotEmpty == true
                              ? _profile!.location
                              : 'Non renseignée',
                        ),
                        if (_profile?.description.isNotEmpty == true)
                          _InfoRow(
                            label: 'Description',
                            value: _profile!.description,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.danger,
                  ),
                  onPressed: () => context.read<AuthController>().logout(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Se déconnecter'),
                ),
              ],
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
