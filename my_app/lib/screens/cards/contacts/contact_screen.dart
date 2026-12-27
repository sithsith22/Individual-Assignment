import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_app/config/app_colors.dart';
import 'package:my_app/controllers/contact_controller.dart';
import 'package:my_app/models/contact_model.dart';
import 'package:my_app/screens/cards/contacts/add_contacts.dart';
import 'package:my_app/screens/cards/contacts/edit_contact.dart';

class ContactScreen extends GetView<ContactController> {
  const ContactScreen({super.key});

  void _showAddModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const AddContactBottomSheet(),
    );
  }

  void _showEditModal(BuildContext context, ContactModel contact) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditContactBottomSheet(contact: contact),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String id, String name) async {
    final isDeleted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text("Are you sure you want to delete contact: '$name'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('NO'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('YES'),
          ),
        ],
      ),
    );

    if (isDeleted == true) {
      controller.deleteContact(id);
    }
  }

  Widget _buildFilterChip(String label) {
    return Obx(() {
      final isSelected = controller.selectedCategory.value == label;
      return ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) controller.setCategory(label);
        },
        selectedColor: AppColors.bgColor,
        backgroundColor: Colors.grey[200],
        labelStyle: TextStyle(
          color: isSelected ? AppColors.white : AppColors.bgColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        showCheckmark: false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Obx(() {
          if (controller.isSearching.value) {
            return TextField(
              autofocus: true,
              style: const TextStyle(color: AppColors.white),
              decoration: const InputDecoration(
                hintText: 'Search contact...',
                hintStyle: TextStyle(color: Colors.white70),
                border: InputBorder.none,
              ),
              onChanged: (val) => controller.searchQuery.value = val,
            );
          }
          return const Text('Contacts', style: TextStyle(color: AppColors.white));
        }),
        actions: [
          Obx(() => IconButton(
                onPressed: () => controller.toggleSearch(),
                icon: Icon(
                  controller.isSearching.value ? Icons.close : Icons.search,
                  color: AppColors.white,
                ),
              )),
          IconButton(
            onPressed: () => _showAddModal(context),
            icon: const Icon(Icons.person_add_alt_1, color: AppColors.white),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFilterChip('All Contacts'),
                _buildFilterChip('Recent'),
                _buildFilterChip('Favourites'),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ContactModel>>(
              stream: controller.contactsStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final allContacts = snapshot.data ?? [];

                return Obx(() {
                  final filteredContacts = controller.filterContacts(allContacts);

                  if (filteredContacts.isEmpty) {
                    return const Center(child: Text('No contact found...'));
                  }

                  return ListView.builder(
                    itemCount: filteredContacts.length,
                    itemBuilder: (context, index) {
                      final mycontact = filteredContacts[index];
                      final fullName = '${mycontact.firstName} ${mycontact.lastName}';
                      final isFavorite = mycontact.favorite == 1;

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        elevation: 0,
                        color: const Color(0xFFF6F4FB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppColors.bgColor,
                                child: Text(
                                  mycontact.firstName.isNotEmpty
                                      ? mycontact.firstName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fullName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${mycontact.gender}, ${mycontact.phone}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (mycontact.company != null &&
                                  mycontact.company!.trim().isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.blue.shade200,
                                    ),
                                  ),
                                  child: Text(
                                    mycontact.company!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                              ],
                              PopupMenuButton<String>(
                                icon: Icon(Icons.more_vert, color: Colors.grey[700]),
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showEditModal(context, mycontact);
                                  } else if (value == 'delete') {
                                    _confirmDelete(context, mycontact.id, fullName);
                                  } else if (value == 'favorite') {
                                    controller.toggleFavorite(mycontact);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit, color: AppColors.bgColor),
                                        SizedBox(width: 12),
                                        Text('Edit'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, color: Colors.red),
                                        SizedBox(width: 12),
                                        Text('Delete', style: TextStyle(color: Colors.red)),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'favorite',
                                    child: Row(
                                      children: [
                                        Icon(
                                          isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: Colors.red,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          isFavorite
                                              ? 'Remove Favorite'
                                              : 'Add to Favorites',
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}