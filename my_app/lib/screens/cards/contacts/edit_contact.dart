import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_app/config/app_colors.dart';
import 'package:my_app/controllers/contact_controller.dart';
import 'package:my_app/models/contact_model.dart';

class EditContactBottomSheet extends GetView<ContactController> {
  final ContactModel contact;

  const EditContactBottomSheet({super.key, required this.contact});

  @override
  Widget build(BuildContext context) {
    controller.populateForm(contact);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: controller.keyForm,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Update Contact',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: controller.txtfirstName,
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Required First name!' : null,
                decoration: InputDecoration(
                  labelText: 'First name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.person, color: AppColors.bgColor),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.txtlastName,
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Required Last name!' : null,
                decoration: InputDecoration(
                  labelText: 'Last name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.person, color: AppColors.bgColor),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() => DropdownButtonFormField<String>(
                    initialValue: controller.selectedGender.value,
                    validator: (val) => (val == null || val.isEmpty) ? 'Please select a gender!' : null,
                    decoration: InputDecoration(
                      labelText: 'Gender',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.transgender, color: AppColors.bgColor),
                    ),
                    items: ['Male', 'Female']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (val) => controller.selectedGender.value = val,
                  )),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.txtphone,
                keyboardType: TextInputType.phone,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Required Phone Number!';
                  if (val.trim().length < 9) return 'Phone Number must be at least 9 characters!';
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.phone, color: AppColors.bgColor),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: controller.txtcompany,
                decoration: InputDecoration(
                  labelText: 'Company',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.home, color: AppColors.bgColor),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  backgroundColor: AppColors.bgColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => controller.updateContact(context, contact),
                icon: const Icon(Icons.save, color: AppColors.white),
                label: const Text('Update', style: TextStyle(color: AppColors.white, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}