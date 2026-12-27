import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:my_app/models/contact_model.dart';
import 'package:my_app/services/contact_service.dart';

class ContactController extends GetxController {
  final ContactService _contactService;

  ContactController(this._contactService);

  // Filter & Search States
  final RxString selectedCategory = 'All Contacts'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isSearching = false.obs;

  // Form Key & Controllers
  final keyForm = GlobalKey<FormState>();
  final txtfirstName = TextEditingController();
  final txtlastName = TextEditingController();
  final txtphone = TextEditingController();
  final txtcompany = TextEditingController();
  final selectedGender = RxnString();

  void setCategory(String category) {
    selectedCategory.value = category;
  }

  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) {
      searchQuery.value = '';
    }
  }

  void clearForm() {
    txtfirstName.clear();
    txtlastName.clear();
    txtphone.clear();
    txtcompany.clear();
    selectedGender.value = null;
  }

  void populateForm(ContactModel contact) {
    txtfirstName.text = contact.firstName;
    txtlastName.text = contact.lastName;
    txtphone.text = contact.phone;
    txtcompany.text = contact.company ?? '';
    selectedGender.value = contact.gender;
  }

  Stream<List<ContactModel>> get contactsStream =>
      _contactService.getContacts();

  // Logic Filter/Search
  List<ContactModel> filterContacts(List<ContactModel> contacts) {
    List<ContactModel> result = List.from(contacts);

    // 1. Filter Chips
    if (selectedCategory.value == 'Favourites') {
      result = result.where((c) => c.favorite == 1).toList();
    } else if (selectedCategory.value == 'Recent') {
      final cutoffDate = DateTime.now().subtract(const Duration(days: 1));
      result = result.where((c) {
        if (c.createAt == null) return false;
        return c.createAt!.isAfter(cutoffDate);
      }).toList();

      // Sort by new to old
      result.sort((a, b) {
        if (a.createAt == null) return 1;
        if (b.createAt == null) return -1;
        return b.createAt!.compareTo(a.createAt!);
      });
    }

    // 2. Filter Search Query
    if (searchQuery.value.trim().isNotEmpty) {
      final query = searchQuery.value.trim().toLowerCase();
      result = result.where((c) {
        final firstName = c.firstName.trim().toLowerCase();
        final lastName = c.lastName.trim().toLowerCase();
        final fullName = '$firstName $lastName';
        final phone = c.phone.toLowerCase();
        final company = c.company?.toLowerCase() ?? '';
        
        final gender = c.gender.toLowerCase();
        return fullName.contains(query) ||
            firstName.contains(query) ||
            lastName.contains(query) ||
            phone.contains(query) ||
            company.contains(query) ||
            gender.contains(query);
      }).toList();
    }

    return result;
  }

  // Toggle Favorite Action
  Future<void> toggleFavorite(ContactModel contact) async {
    final success =
        await _contactService.toggleFavorite(contact.id, contact.favorite ?? 0);
    if (success) {
      EasyLoading.showSuccess(
        (contact.favorite == 1)
            ? 'Removed from Favorites'
            : 'Added to Favorites',
      );
    } else {
      EasyLoading.showError('Failed to update favorite!');
    }
  }

  Future<void> addContact(BuildContext context) async {
    if (keyForm.currentState!.validate()) {
      EasyLoading.show();
      try {
        final contact = ContactModel(
          id: '',
          firstName: txtfirstName.text.trim(),
          lastName: txtlastName.text.trim(),
          gender: selectedGender.value!,
          phone: txtphone.text.trim(),
          company: txtcompany.text.trim(),
          favorite: 0,
          createAt: DateTime.now(),
        );
        await _contactService.addContact(contact);
        EasyLoading.dismiss();
        if (context.mounted) Navigator.pop(context);
        EasyLoading.showSuccess('Contact added!');
        clearForm();
      } catch (e) {
        EasyLoading.dismiss();
        EasyLoading.showError('Failed to add contact!');
      }
    }
  }

  Future<void> updateContact(
      BuildContext context, ContactModel oldContact) async {
    if (keyForm.currentState!.validate()) {
      EasyLoading.show();
      try {
        final updatedContact = ContactModel(
          id: oldContact.id,
          firstName: txtfirstName.text.trim(),
          lastName: txtlastName.text.trim(),
          gender: selectedGender.value!,
          phone: txtphone.text.trim(),
          company: txtcompany.text.trim(),
          favorite: oldContact.favorite,
          createAt: oldContact.createAt ?? DateTime.now(),
        );
        await _contactService.updateContact(updatedContact);
        EasyLoading.dismiss();
        if (context.mounted) Navigator.pop(context);
        EasyLoading.showSuccess('Contact updated!');
        clearForm();
      } catch (e) {
        EasyLoading.dismiss();
        EasyLoading.showError('Failed to update contact!');
      }
    }
  }

  Future<void> deleteContact(String id) async {
    EasyLoading.show();
    try {
      final success = await _contactService.deleteContact(id);
      if (success == true) {
        EasyLoading.showSuccess('One contact has been deleted!');
      } else {
        EasyLoading.showError('Failed to delete the contact!');
      }
    } catch (e) {
      EasyLoading.showError('Error deleting contact!');
    } finally {
      EasyLoading.dismiss();
    }
  }

  @override
  void onClose() {
    txtfirstName.dispose();
    txtlastName.dispose();
    txtphone.dispose();
    txtcompany.dispose();
    super.onClose();
  }
}