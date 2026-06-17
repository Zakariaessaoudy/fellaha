import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/models/api_models.dart';
import '../../core/network/api_client.dart';
import '../../core/services/fellah_api.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_widgets.dart';
import '../client/client_shell.dart';

class FellahShell extends StatefulWidget {
  const FellahShell({super.key});

  @override
  State<FellahShell> createState() => _FellahShellState();
}

class _FellahShellState extends State<FellahShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const FellahDashboardPage(),
      const MyProductsPage(),
      const FellahOrdersPage(),
      const ProfilePage(title: 'Profil fellah'),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Tableau',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Produits',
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

class FellahDashboardPage extends StatefulWidget {
  const FellahDashboardPage({super.key});

  @override
  State<FellahDashboardPage> createState() => _FellahDashboardPageState();
}

class _FellahDashboardPageState extends State<FellahDashboardPage> {
  List<Product> _products = [];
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
      final results = await Future.wait([
        FellahApi.instance.myProducts(),
        FellahApi.instance.fellahOrders(),
      ]);
      _products = results[0] as List<Product>;
      _orders = results[1] as List<Order>;
    } catch (e) {
      _error = ApiClient.instance.errorMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = _orders
        .where((order) => order.status == 'EN_ATTENTE')
        .length;
    final revenue = _orders
        .where(
          (order) => order.status != 'ANNULEE' && order.status != 'REFUSEE',
        )
        .fold<double>(0, (sum, order) => sum + order.total);
    return AppScaffold(
      title: 'Tableau fellah',
      actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      child: _loading
          ? const LoadingView()
          : _error != null
          ? StateView(
              icon: Icons.dashboard_customize_outlined,
              title: 'Dashboard indisponible',
              message: _error,
              actionLabel: 'Réessayer',
              onAction: _load,
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Produits actifs',
                          value: '${_products.where((p) => p.isActive).length}',
                          icon: Icons.inventory_2_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'En attente',
                          value: '$pending',
                          icon: Icons.hourglass_bottom,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    label: 'Commandes réelles',
                    value: '${_orders.length}',
                    icon: Icons.receipt_long_outlined,
                    subtitle: moneyFormat.format(revenue),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProductFormPage(),
                      ),
                    ).then((_) => _load()),
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter un produit'),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Dernières commandes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_orders.isEmpty)
                    const StateView(
                      icon: Icons.receipt_long_outlined,
                      title: 'Aucune commande reçue',
                      message:
                          'Les commandes clients réelles apparaîtront ici.',
                    )
                  else
                    ..._orders
                        .take(5)
                        .map((order) => _OrderMiniCard(order: order)),
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
  });

  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            ),
            Text(label, style: const TextStyle(color: AppColors.muted)),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class MyProductsPage extends StatefulWidget {
  const MyProductsPage({super.key});

  @override
  State<MyProductsPage> createState() => _MyProductsPageState();
}

class _MyProductsPageState extends State<MyProductsPage> {
  List<Product> _products = [];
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
      _products = await FellahApi.instance.myProducts();
    } catch (e) {
      _error = ApiClient.instance.errorMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Mes produits',
      actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProductFormPage()),
        ).then((_) => _load()),
        icon: const Icon(Icons.add),
        label: const Text('Produit'),
      ),
      child: _loading
          ? const LoadingView()
          : _error != null
          ? StateView(
              icon: Icons.inventory_2_outlined,
              title: 'Produits indisponibles',
              message: _error,
              actionLabel: 'Réessayer',
              onAction: _load,
            )
          : _products.isEmpty
          ? const StateView(
              icon: Icons.add_business_outlined,
              title: 'Aucun produit',
              message: 'Ajoutez votre premier produit réel.',
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: _products.map(_productCard).toList(),
              ),
            ),
    );
  }

  Widget _productCard(Product product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                NetworkImageBox(url: product.imageUrl, width: 78, height: 78),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      Text(product.categoryName ?? ''),
                      Text(
                        '${moneyFormat.format(product.price)} / ${product.unit}',
                      ),
                      Text('Stock: ${product.quantity}'),
                    ],
                  ),
                ),
                StatusChip(product.status),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: _busy
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductFormPage(existing: product),
                          ),
                        ).then((_) => _load()),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Modifier'),
                ),
                TextButton.icon(
                  onPressed: _busy ? null : () => _toggleStatus(product),
                  icon: const Icon(Icons.power_settings_new),
                  label: Text(product.isActive ? 'Suspendre' : 'Activer'),
                ),
                TextButton.icon(
                  onPressed: _busy ? null : () => _delete(product),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Supprimer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleStatus(Product product) async {
    await _mutate(
      () => FellahApi.instance.changeProductStatus(
        product.id,
        product.isActive ? 'SUSPENDU' : 'ACTIF',
      ),
    );
  }

  Future<void> _delete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer le produit ?'),
        content: Text(product.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _mutate(() => FellahApi.instance.deleteProduct(product.id));
  }

  Future<void> _mutate(Future<Object?> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      await _load();
      if (mounted) showSnack(context, 'Action effectuée');
    } catch (e) {
      if (mounted) {
        showSnack(context, ApiClient.instance.errorMessage(e), error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.existing});

  final Product? existing;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _quantity = TextEditingController();
  final List<XFile> _images = [];
  List<Category> _categories = [];
  int? _categoryId;
  String _unit = 'KG';
  bool _loading = true;
  bool _saving = false;
  String? _error;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final product = widget.existing;
    if (product != null) {
      _name.text = product.name;
      _description.text = product.description;
      _price.text = product.price.toStringAsFixed(2);
      _quantity.text = '${product.quantity}';
      _unit = product.unit;
      _categoryId = product.categoryId;
    }
    _loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      _categories = await FellahApi.instance.categories();
      _categoryId ??= _categories.isNotEmpty ? _categories.first.id : null;
    } catch (e) {
      _error = ApiClient.instance.errorMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: _editing ? 'Modifier produit' : 'Ajouter produit',
      child: _loading
          ? const LoadingView()
          : _error != null
          ? StateView(
              icon: Icons.category_outlined,
              title: 'Catégories indisponibles',
              message: _error,
              actionLabel: 'Réessayer',
              onAction: _loadCategories,
            )
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (!_editing) _imagePicker(),
                  const SizedBox(height: 14),
                  _field(_name, 'Nom du produit'),
                  const SizedBox(height: 12),
                  _field(_description, 'Description', maxLines: 4),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _field(
                          _price,
                          'Prix',
                          keyboard: TextInputType.number,
                          number: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 120,
                        child: DropdownButtonFormField<String>(
                          initialValue: _unit,
                          items: const ['KG', 'UNITE', 'CAISSE']
                              .map(
                                (unit) => DropdownMenuItem(
                                  value: unit,
                                  child: Text(unit),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _unit = value ?? 'KG'),
                          decoration: const InputDecoration(labelText: 'Unité'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _field(
                    _quantity,
                    'Quantité disponible',
                    keyboard: TextInputType.number,
                    integer: true,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _categoryId,
                    items: _categories
                        .map(
                          (category) => DropdownMenuItem(
                            value: category.id,
                            child: Text(category.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _categoryId = value),
                    validator: (value) =>
                        value == null ? 'Catégorie requise' : null,
                    decoration: const InputDecoration(labelText: 'Catégorie'),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_upload_outlined),
                    label: Text(_editing ? 'Enregistrer' : 'Publier'),
                  ),
                  if (!_editing)
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text(
                        'Les images sont envoyées au backend, puis Cloudinary est géré côté Spring Boot. Si Cloudinary n’est pas configuré, le backend refusera la publication avec image.',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _imagePicker() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Photos Cloudinary',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                TextButton.icon(
                  onPressed: _images.length >= 4 ? null : _pickImage,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Ajouter'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_images.isEmpty)
              const Text(
                'Optionnel. Sans image, le produit est publié en JSON.',
                style: TextStyle(color: AppColors.muted),
              )
            else
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (_, index) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_images[index].path),
                          width: 92,
                          height: 92,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        right: 2,
                        top: 2,
                        child: IconButton.filled(
                          iconSize: 16,
                          onPressed: () =>
                              setState(() => _images.removeAt(index)),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ],
                  ),
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemCount: _images.length,
                ),
              ),
          ],
        ),
      ),
    );
  }

  TextFormField _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType? keyboard,
    bool number = false,
    bool integer = false,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboard,
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return 'Champ requis';
        if (number && double.tryParse(text.replaceAll(',', '.')) == null) {
          return 'Nombre invalide';
        }
        if (integer && int.tryParse(text) == null) {
          return 'Nombre entier invalide';
        }
        return null;
      },
      decoration: InputDecoration(labelText: label),
    );
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
    );
    if (picked != null) setState(() => _images.add(picked));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      if (_editing) {
        await FellahApi.instance.updateProduct(
          id: widget.existing!.id,
          name: _name.text.trim(),
          description: _description.text.trim(),
          price: double.parse(_price.text.replaceAll(',', '.')),
          unit: _unit,
          quantity: int.parse(_quantity.text),
          categoryId: _categoryId!,
        );
      } else {
        await FellahApi.instance.createProduct(
          name: _name.text.trim(),
          description: _description.text.trim(),
          price: double.parse(_price.text.replaceAll(',', '.')),
          unit: _unit,
          quantity: int.parse(_quantity.text),
          categoryId: _categoryId!,
          images: _images,
        );
      }
      if (mounted) {
        showSnack(context, _editing ? 'Produit modifié' : 'Produit publié');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        showSnack(context, ApiClient.instance.errorMessage(e), error: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class FellahOrdersPage extends StatefulWidget {
  const FellahOrdersPage({super.key});

  @override
  State<FellahOrdersPage> createState() => _FellahOrdersPageState();
}

class _FellahOrdersPageState extends State<FellahOrdersPage> {
  List<Order> _orders = [];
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
      _orders = await FellahApi.instance.fellahOrders();
    } catch (e) {
      _error = ApiClient.instance.errorMessage(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Commandes reçues',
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
              message:
                  'Quand un client achète vos produits, cela apparaît ici.',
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
            const SizedBox(height: 6),
            Text('Client: ${order.clientName ?? 'Client'}'),
            Text('${order.city} • ${moneyFormat.format(order.total)}'),
            const SizedBox(height: 8),
            ...order.lines.map(
              (line) => Text('• ${line.productName} x${line.quantity}'),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 4, children: _actions(order)),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions(Order order) {
    if (order.status == 'EN_ATTENTE') {
      return [
        FilledButton.tonalIcon(
          onPressed: _busy
              ? null
              : () => _mutate(() => FellahApi.instance.acceptOrder(order.id)),
          icon: const Icon(Icons.check),
          label: const Text('Accepter'),
        ),
        TextButton.icon(
          onPressed: _busy ? null : () => _refuse(order),
          icon: const Icon(Icons.close),
          label: const Text('Refuser'),
        ),
      ];
    }
    if (order.status == 'ACCEPTEE') {
      return [
        FilledButton.tonalIcon(
          onPressed: _busy
              ? null
              : () => _mutate(() => FellahApi.instance.shipOrder(order.id)),
          icon: const Icon(Icons.local_shipping_outlined),
          label: const Text('Expédier'),
        ),
      ];
    }
    if (order.status == 'EXPEDIEE') {
      return [
        FilledButton.tonalIcon(
          onPressed: _busy
              ? null
              : () => _mutate(() => FellahApi.instance.deliverOrder(order.id)),
          icon: const Icon(Icons.done_all),
          label: const Text('Livrer'),
        ),
      ];
    }
    return const [Text('Aucune action disponible')];
  }

  Future<void> _refuse(Order order) async {
    final controller = TextEditingController(text: 'Produit indisponible');
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Motif du refus'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Motif'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Refuser'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || reason.isEmpty) return;
    await _mutate(() => FellahApi.instance.refuseOrder(order.id, reason));
  }

  Future<void> _mutate(Future<Order> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      await _load();
      if (mounted) showSnack(context, 'Commande mise à jour');
    } catch (e) {
      if (mounted) {
        showSnack(context, ApiClient.instance.errorMessage(e), error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _OrderMiniCard extends StatelessWidget {
  const _OrderMiniCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(
          order.number,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: Text(
          '${order.clientName ?? 'Client'} • ${moneyFormat.format(order.total)}',
        ),
        trailing: StatusChip(order.status),
      ),
    );
  }
}
