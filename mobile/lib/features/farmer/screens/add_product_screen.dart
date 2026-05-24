import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_theme2.dart';
//import '../../../core/services/farmer_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/shared/widgets/bottom_nav_bar.dart';
import '../../../../shared/widgets/top_app_bar.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String _category = 'Légumes';
  String _unit = 'par kg';
  DateTime? _harvestDate;
  final List<XFile> _images = [];
  bool _isLoading = false;

  final List<String> _categories = ['Légumes', 'Fruits', 'Céréales', 'Huiles', 'Produits laitiers'];
  final List<String> _units = ['par kg', 'par sac', 'par caisse', 'à l\'unité'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _quantityCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // ── Image picker ───────────────────────────────────────────────────────────
  Future<void> _pickImage() async {
    if (_images.length >= 4) return;
    // final picker = ImagePicker();
    // final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    // if (picked != null) setState(() => _images.add(File(picked.path)));
    _showSnack('ImagePicker: ajoute image_picker dans pubspec.yaml');
  }

  // ── Submit ─────────────────────────────────────────────────────────────────
  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    if (_harvestDate == null) { _showSnack('Sélectionnez la date de récolte'); return; }

    setState(() => _isLoading = true);
    try {
      // await FarmerService.createProduct(
      //   name: _nameCtrl.text.trim(),
      //   category: _category,
      //   price: double.parse(_priceCtrl.text),
      //   unit: _unit,
      //   quantity: int.parse(_quantityCtrl.text),
      //   harvestDate: _harvestDate!,
      //   description: _descCtrl.text.trim(),
      //   image: _images.isNotEmpty ? _images.first : null,
      // );
      await Future.delayed(const Duration(seconds: 1)); // mock
      if (mounted) {
        _showSnack('Produit publié avec succès ✓');
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.primaryContainer),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const FellahTopAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header
              const Text('Nouveau produit',
                  style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: AppColors.onSurface)),
              const SizedBox(height: 4),
              const Text('Détaillez votre récolte pour les acheteurs.',
                  style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant)),
              const SizedBox(height: 24),

              // ── Photo upload
              _buildPhotoUpload(),
              const SizedBox(height: 24),

              // ── Nom
              _buildLabel('Nom du produit'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _nameCtrl,
                hint: 'Ex: Tomates rondes',
                validator: (v) => v!.isEmpty ? 'Champ requis' : null,
              ),
              const SizedBox(height: 18),

              // ── Catégorie
              _buildLabel('Catégorie'),
              const SizedBox(height: 8),
              _buildDropdown(
                value: _category,
                items: _categories,
                onChanged: (v) => setState(() => _category = v!),
              ),
              const SizedBox(height: 18),

              // ── Prix + unité
              _buildLabel('Prix et Unité'),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: _buildTextField(
                    controller: _priceCtrl,
                    hint: '0.00',
                    suffix: 'DH',
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Requis' : null,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 120,
                  child: _buildDropdown(
                    value: _unit,
                    items: _units,
                    onChanged: (v) => setState(() => _unit = v!),
                  ),
                ),
              ]),
              const SizedBox(height: 18),

              // ── Quantité
              _buildLabel('Quantité disponible'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _quantityCtrl,
                hint: '0',
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Requis' : null,
              ),
              const SizedBox(height: 18),

              // ── Date de récolte
              _buildLabel('Date de récolte'),
              const SizedBox(height: 8),
              _buildDatePicker(),
              const SizedBox(height: 18),

              // ── Description
              _buildLabel('Description'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _descCtrl,
                hint: 'Décrivez la qualité, la provenance ou la méthode de culture...',
                maxLines: 4,
              ),
              const SizedBox(height: 32),

              // ── Submit
              _buildSubmitButton(),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Votre annonce sera visible immédiatement après\nvalidation par notre équipe de modération.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'WorkSans',
                      fontSize: 11,
                      color: AppColors.outline,
                      height: 1.6),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FellahBottomNavBar(
        activeTab: NavTab.tableau,
        onTabSelected: (_) {},
      ),
    );
  }

  // ── Photo upload zone ──────────────────────────────────────────────────────
  Widget _buildPhotoUpload() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 140,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.secondary.withOpacity(0.3),
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: _images.isEmpty
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.photo_camera_outlined,
                        color: AppColors.secondary, size: 26),
                  ),
                  const SizedBox(height: 10),
                  const Text('Ajouter des photos (1 à 4)',
                      style: TextStyle(
                          fontFamily: 'WorkSans',
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  const Text('Format JPG ou PNG, max 5Mo par fichier',
                      style: TextStyle(
                          fontFamily: 'WorkSans',
                          fontSize: 11,
                          color: AppColors.outline)),
                ],
              )
            : ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                itemCount: _images.length + (_images.length < 4 ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  if (i == _images.length) {
                    return GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: 100,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.add, color: AppColors.secondary),
                      ),
                    );
                  }
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                   child: Image.network(_images[i].path,
                      width: 100, height: 116, fit: BoxFit.cover),
                  );
                },
              ),
      ),
    );
  }

  // ── Date picker ────────────────────────────────────────────────────────────
  Widget _buildDatePicker() {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 365)),
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx).copyWith(
              colorScheme: const ColorScheme.light(primary: AppColors.primary),
            ),
            child: child!,
          ),
        );
        if (picked != null) setState(() => _harvestDate = picked);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.secondary.withOpacity(0.1),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.eco_outlined, color: AppColors.secondary, size: 18),
            const SizedBox(width: 10),
            Text(
              _harvestDate == null
                  ? 'jj/mm/aaaa'
                  : '${_harvestDate!.day.toString().padLeft(2, '0')}/${_harvestDate!.month.toString().padLeft(2, '0')}/${_harvestDate!.year}',
              style: TextStyle(
                fontFamily: 'WorkSans',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _harvestDate == null
                    ? AppColors.outlineVariant
                    : AppColors.onSurface,
              ),
            ),
            const Spacer(),
            const Icon(Icons.calendar_today_outlined,
                size: 16, color: AppColors.outline),
          ],
        ),
      ),
    );
  }

  // ── Submit button ──────────────────────────────────────────────────────────
  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _publish,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryContainer],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.25),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isLoading)
              const SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            else ...[
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              const Text('Publier le produit',
                  style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Colors.white)),
            ],
          ],
        ),
      ),
    );
  }

  // ── Reusable field builders ────────────────────────────────────────────────
  Widget _buildLabel(String text) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'WorkSans',
          fontWeight: FontWeight.w700,
          fontSize: 10,
          letterSpacing: 1.5,
          color: AppColors.onSurfaceVariant,
        ),
      );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? suffix,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) =>
      Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(fontFamily: 'WorkSans', fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
                color: AppColors.outlineVariant, fontSize: 13),
            suffixText: suffix,
            suffixStyle: const TextStyle(
                fontFamily: 'WorkSans',
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceVariant),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 14),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.error, width: 1.5),
            ),
          ),
        ),
      );

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            style: const TextStyle(
                fontFamily: 'WorkSans', fontSize: 14, color: AppColors.onSurface),
            icon: const Icon(Icons.expand_more, color: AppColors.outline),
            items: items
                .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      );
}