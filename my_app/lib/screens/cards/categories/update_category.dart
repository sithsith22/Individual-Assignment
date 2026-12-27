import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:my_app/config/app_colors.dart';
import 'package:my_app/config/app_url.dart';
import 'package:my_app/controllers/category_controller.dart';
import 'package:my_app/models/category_model.dart';

class UpdateCategory extends StatefulWidget {
  const UpdateCategory({super.key});

  @override
  State<UpdateCategory> createState() => _UpdateCategoryState();
}

class _UpdateCategoryState extends State<UpdateCategory> {
  final controller = Get.find<CategoryController>();
  final _picker = ImagePicker();
  XFile? imageSelected;

  Future<void> selectImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          imageSelected = image;
        });
      }
    } catch (ex) {
      Get.snackbar(
        'Errors',
        'Error: ${ex.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
    }
  }

  Future<void> removeImage() async {
    setState(() {
      imageSelected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final CategoryModel category = Get.arguments as CategoryModel;
    final keyform = GlobalKey<FormState>();
    final txtname = TextEditingController(text: category.categoryName);
    final txtdescription = TextEditingController(text: category.description);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FC),
      appBar: AppBar(
        backgroundColor: AppColors.bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Update Category',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Form(
          key: keyform,
          child: Column(
            children: [
              const SizedBox(height: 16),
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.grey.shade100,
                  border: Border.all(color: AppColors.grey.shade400),
                  borderRadius: BorderRadius.circular(10),
                ),
                clipBehavior: Clip.antiAlias,
                child: imageSelected == null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: category.image == null
                            ? const Icon(Icons.category_outlined, size: 60)
                            : Image.network(
                                "${AppUrl.imageUrl}${category.image}",
                                fit: BoxFit.cover,
                                width: 180,
                                height: 180,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.broken_image_outlined,
                                  size: 60,
                                ),
                              ),
                      )
                    : FutureBuilder(
                        future: imageSelected!.readAsBytes(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return Image.memory(
                              snapshot.data!,
                              fit: BoxFit.cover,
                              width: 180,
                              height: 180,
                            );
                          }
                          if (snapshot.hasError) {
                            return const Center(
                              child: Text('Cannot load image!'),
                            );
                          }
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: selectImage,
                    icon: Icon(Icons.photo_library),
                    label: const Text('Choose Image'),
                  ),
                  if (imageSelected != null) ...[
                    const SizedBox(width: 10),
                    IconButton(
                      onPressed: removeImage,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.red,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: txtname,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Required Category Name!';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Category name',
                  labelStyle: TextStyle(color: Colors.grey.shade500),
                  floatingLabelStyle: const TextStyle(
                    color: AppColors.bgColor,
                    fontWeight: FontWeight.w600,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.bgColor,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Field 2: Description
              TextFormField(
                controller: txtdescription,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Description',
                  labelStyle: TextStyle(color: Colors.grey.shade500),
                  floatingLabelStyle: const TextStyle(
                    color: AppColors.bgColor,
                    fontWeight: FontWeight.w600,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.bgColor,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: Obx(() {
                  return FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.bgColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: controller.isLoading.value
                        ? null
                        : () async {
                            if (keyform.currentState!.validate()) {
                              FocusScope.of(context).unfocus();
                              final success = await controller.updateCategory(
                                categoryId: category.id,
                                categoryName: txtname.text,
                                description: txtdescription.text,
                                image: imageSelected,
                              );
                              if (success == true) {
                                Get.back();
                                Get.snackbar(
                                  'Success',
                                  'Category updated successfully.',
                                  snackPosition: SnackPosition.BOTTOM,
                                  duration: const Duration(seconds: 4),
                                );
                              }
                            }
                          },
                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: AppColors.bgColor,
                            ),
                          )
                        : const Text('Save change'),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
