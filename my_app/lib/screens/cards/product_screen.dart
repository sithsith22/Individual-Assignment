import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/config/app_colors.dart';
import 'package:my_app/config/app_url.dart';
import 'package:my_app/controllers/product_controller.dart';
import 'package:my_app/models/product_model.dart';

class ProductScreen extends GetView<ProductController> {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FC),
      appBar: AppBar(
        backgroundColor: AppColors.bgColor,
        foregroundColor: Colors.white,
        title: const Text('Products'),
        actions: [
          IconButton(
            onPressed: controller.loadProducts,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.bgColor,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.bgColor),
          );
        }
        if (controller.products.isEmpty) {
          return const Center(child: Text('No products found.'));
        }

        return RefreshIndicator(
          onRefresh: controller.loadProducts,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: controller.products.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: Colors.black12),
            itemBuilder: (context, index) {
              final product = controller.products[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: _productImage(product.image, 64),
                ),
                title: Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${product.categoryName.isEmpty ? 'Category ${product.categoryId}' : product.categoryName}'
                  '  |  Qty: ${product.quantity}'
                  '  |  \$${product.unitPriceOut.toStringAsFixed(2)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Obx(() {
                  if (controller.deletingId.value == product.id) {
                    return const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }
                  return PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') {
                        _openForm(context, product: product);
                      } else if (action == 'delete') {
                        controller.deleteProduct(product);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  );
                }),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _productImage(String? path, double size) {
    if (path == null || path.isEmpty) {
      return SizedBox(
        width: size,
        height: size,
        child: const Icon(Icons.inventory_2_outlined),
      );
    }
    return Image.network(
      '${AppUrl.imageUrl}$path',
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => SizedBox(
        width: size,
        height: size,
        child: const Icon(Icons.broken_image_outlined),
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {ProductModel? product}) async {
    await showDialog<void>(
      context: context,
      builder: (_) => ProductFormDialog(product: product),
    );
  }
}

class ProductFormDialog extends StatefulWidget {
  final ProductModel? product;

  const ProductFormDialog({super.key, this.product});

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _barcode;
  late final TextEditingController _expireDate;
  late final TextEditingController _quantity;
  late final TextEditingController _priceIn;
  late final TextEditingController _priceOut;
  XFile? _image;
  String? _categoryId;

  ProductController get controller => Get.find<ProductController>();

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _name = TextEditingController(text: product?.name ?? '');
    _description = TextEditingController(text: product?.description ?? '');
    _barcode = TextEditingController(text: product?.barcode ?? '');
    _expireDate = TextEditingController(text: product?.expireDate ?? '');
    _quantity = TextEditingController(text: product?.quantity.toString() ?? '');
    _priceIn = TextEditingController(
      text: product?.unitPriceIn.toString() ?? '',
    );
    _priceOut = TextEditingController(
      text: product?.unitPriceOut.toString() ?? '',
    );
    _categoryId = product?.categoryId;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _barcode.dispose();
    _expireDate.dispose();
    _quantity.dispose();
    _priceIn.dispose();
    _priceOut.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null && mounted) setState(() => _image = image);
    } catch (error) {
      Get.snackbar('Error', error.toString());
    }
  }

  Future<void> _selectExpireDate() async {
    final initialDate = DateTime.tryParse(_expireDate.text) ?? DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) {
      _expireDate.text = selected.toIso8601String().split('T').first;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final saved = await controller.saveProduct(
      id: widget.product?.id,
      name: _name.text,
      categoryId: _categoryId!,
      quantity: _quantity.text,
      unitPriceIn: _priceIn.text,
      unitPriceOut: _priceOut.text,
      description: _description.text,
      barcode: _barcode.text,
      expireDate: _expireDate.text,
      image: _image,
    );
    if (saved && mounted) Navigator.of(context).pop();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  String? _nonNegativeNumber(String? value, {bool integer = false}) {
    final parsed = integer
        ? int.tryParse(value?.trim() ?? '')
        : double.tryParse(value?.trim() ?? '');
    if (parsed == null) return 'Enter a valid number';
    if (parsed < 0) return 'Must be zero or greater';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 110,
                  height: 110,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _image == null
                        ? ProductScreen()._productImage(
                            widget.product?.image,
                            110,
                          )
                        : FutureBuilder(
                            future: _image!.readAsBytes(),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                return Image.memory(
                                  snapshot.data!,
                                  fit: BoxFit.cover,
                                );
                              }
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                          ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose image'),
                ),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Product name'),
                  validator: _required,
                ),
                Obx(() {
                  final categories = controller.categories;
                  return DropdownButtonFormField<String>(
                    initialValue: categories.any((c) => c.id == _categoryId)
                        ? _categoryId
                        : null,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: categories
                        .map(
                          (category) => DropdownMenuItem(
                            value: category.id,
                            child: Text(category.categoryName),
                          ),
                        )
                        .toList(),
                    onChanged: categories.isEmpty
                        ? null
                        : (value) => setState(() => _categoryId = value),
                    validator: (value) =>
                        value == null ? 'Select a category' : null,
                  );
                }),
                TextFormField(
                  controller: _description,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                TextFormField(
                  controller: _barcode,
                  decoration: const InputDecoration(labelText: 'Barcode'),
                ),
                TextFormField(
                  controller: _expireDate,
                  readOnly: true,
                  onTap: _selectExpireDate,
                  decoration: const InputDecoration(
                    labelText: 'Expiration date (optional)',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                ),
                TextFormField(
                  controller: _quantity,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                  validator: (value) =>
                      _required(value) ??
                      _nonNegativeNumber(value, integer: true),
                ),
                TextFormField(
                  controller: _priceIn,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Purchase price',
                  ),
                  validator: (value) =>
                      _required(value) ?? _nonNegativeNumber(value),
                ),
                TextFormField(
                  controller: _priceOut,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Selling price'),
                  validator: (value) =>
                      _required(value) ?? _nonNegativeNumber(value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        Obx(
          () => FilledButton(
            onPressed: controller.isSaving.value ? null : _save,
            child: controller.isSaving.value
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ),
      ],
    );
  }
}
