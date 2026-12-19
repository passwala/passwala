import 'package:flutter/material.dart' hide Text;
import '../../../../core/i18n/app_i18n.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/vendor_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../vendor_registration/data/models/vendor_registration_draft.dart';
import '../../data/models/vendor_product_draft.dart';
import '../../data/vendor_catalog_store.dart';
import '../widgets/product_category_tile.dart';

/// SCREEN 32 – PRODUCT CATEGORIES
/// Category management hub allowing vendors to define, edit, and organize product departments.
class VendorProductCategoriesScreen extends StatefulWidget {
  final VendorRegistrationDraft draft;

  const VendorProductCategoriesScreen({super.key, required this.draft});

  @override
  State<VendorProductCategoriesScreen> createState() =>
      _VendorProductCategoriesScreenState();
}

class _VendorProductCategoriesScreenState
    extends State<VendorProductCategoriesScreen> {
  void _showAddOrEditCategoryModal({ProductCategoryDraft? existing}) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descController = TextEditingController(
      text: existing?.description ?? '',
    );
    String? errorMessage;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 18,
                bottom: MediaQuery.of(modalContext).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: VendorColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    existing != null ? 'Edit Category' : 'Add New Category',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Group your products to help customers navigate your store items.',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: VendorColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Category Name Field
                  Text(
                    'Category Name *',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameController,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'e.g. Organic Produce, Men\'s Footwear',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        color: VendorColors.secondaryText,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.primaryOrange,
                          width: 1.6,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),

                  if (errorMessage != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      errorMessage!,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: const Color(0xFFDC2626),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Optional Description
                  Text(
                    'Description (Optional)',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: VendorColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: descController,
                    maxLines: 2,
                    style: GoogleFonts.poppins(fontSize: 13.5),
                    decoration: InputDecoration(
                      hintText:
                          'Short summary of items included in this category...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        color: VendorColors.secondaryText,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.border,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: VendorColors.primaryOrange,
                          width: 1.6,
                        ),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Actions
                  PrimaryButton(
                    text: existing != null
                        ? 'Save Category Changes'
                        : 'Save Category Draft',
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isEmpty) {
                        setModalState(
                          () => errorMessage = 'Please enter a category name',
                        );
                        return;
                      }

                      if (existing != null) {
                        final updated = existing.copyWith(
                          name: name,
                          description: descController.text.trim().isNotEmpty
                              ? descController.text.trim()
                              : null,
                        );
                        final success = VendorCatalogStore.instance
                            .updateCategory(updated);
                        if (!success) {
                          setModalState(
                            () => errorMessage =
                                'A category with this name already exists',
                          );
                          return;
                        }
                      } else {
                        final newCategory = ProductCategoryDraft(
                          id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
                          name: name,
                          description: descController.text.trim().isNotEmpty
                              ? descController.text.trim()
                              : null,
                          icon: Icons.category_rounded,
                        );
                        final success = VendorCatalogStore.instance.addCategory(
                          newCategory,
                        );
                        if (!success) {
                          setModalState(
                            () => errorMessage =
                                'A category with this name already exists',
                          );
                          return;
                        }
                      }

                      Navigator.pop(ctx);
                      setState(() {});

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: VendorColors.primaryText,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          content: Text(
                            existing != null
                                ? 'Category updated successfully.'
                                : 'Category "$name" created.',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    text: 'Cancel',
                    variant: ButtonVariant.secondary,
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteCategory(ProductCategoryDraft cat) {
    final assignedCount = VendorCatalogStore.instance.getCategoryProductCount(
      cat.name,
    );

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'Delete "${cat.name}"?',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: VendorColors.primaryText,
            ),
          ),
          content: Text(
            assignedCount > 0
                ? 'This category has $assignedCount assigned product draft(s). Deleting it will keep the products unassigned in your drafts.'
                : 'Are you sure you want to remove this category from your store suggestions?',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: VendorColors.secondaryText,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Keep',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: VendorColors.secondaryText,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                VendorCatalogStore.instance.deleteCategory(cat.id);
                Navigator.pop(ctx);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: VendorColors.primaryText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    content: Text(
                      'Category "${cat.name}" removed.',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              },
              child: Text(
                'Delete',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFDC2626),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final businessTitle = widget.draft.businessName.isNotEmpty
        ? widget.draft.businessName
        : 'Retail Store';
    final categories = VendorCatalogStore.instance.categories;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Product Categories',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: VendorColors.primaryText,
              ),
            ),
            Text(
              '$businessTitle • ${categories.length} Categories',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: VendorColors.secondaryText,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.add_rounded,
              size: 26,
              color: VendorColors.primaryOrange,
            ),
            tooltip: 'Add Category',
            onPressed: () => _showAddOrEditCategoryModal(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AppBackground(
        showAmbientGlow: false,
        child: ResponsiveLayout(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Informational Notice Banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VendorColors.lightOrange.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: VendorColors.primaryOrange.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: VendorColors.primaryOrange,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Category suggestions help classify your inventory. Product counts reflect local draft creations.',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: VendorColors.primaryText,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Categories List
              Expanded(
                child: categories.isEmpty
                    ? Center(
                        child: Text(
                          'No categories available. Tap + to add one.',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: VendorColors.secondaryText,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final count = VendorCatalogStore.instance
                              .getCategoryProductCount(cat.name);
                          return ProductCategoryTile(
                            category: cat,
                            productCount: count,
                            onEdit: () =>
                                _showAddOrEditCategoryModal(existing: cat),
                            onDelete: () => _confirmDeleteCategory(cat),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOrEditCategoryModal(),
        backgroundColor: VendorColors.primaryOrange,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Add Category',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
