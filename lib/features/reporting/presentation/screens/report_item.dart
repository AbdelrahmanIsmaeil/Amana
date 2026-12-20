import "dart:io";

import "package:amana/core/themes/app_colors.dart";
import "package:amana/core/themes/app_styles.dart";
import "package:amana/features/authentication/data/services/firestore_service.dart";
import "package:amana/features/reporting/data/models/category_model.dart";
import "package:amana/features/reporting/data/services/category_service.dart";
import "package:amana/features/reporting/data/services/report_service.dart";
import "package:amana/features/reporting/presentation/widgets/lost_found_toggle.dart";
import "package:amana/features/reporting/presentation/widgets/report_date_field.dart";
import "package:amana/features/reporting/presentation/widgets/report_image_picker.dart";
import "package:amana/features/reporting/presentation/widgets/report_submit_button.dart";
import "package:amana/features/reporting/presentation/widgets/report_text_field.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:image_picker/image_picker.dart";

class ReportItem extends StatefulWidget {
  const ReportItem({super.key, this.item, this.initialType = "lost"});

  final Map<String, dynamic>? item;
  final String initialType;

  @override
  State<ReportItem> createState() => _ReportItemState();
}

class _ReportItemState extends State<ReportItem> {
  final titleController = TextEditingController();
  final categoryController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();
  bool isLoading = false;
  DateTime? selectedDate;
  XFile? selectedImage;
  late String selectedType;
  List<CategoryModel> categories = [];
  CategoryModel? selectedCategory;
  SubCategoryModel? selectedSubCategory;
  bool isCategoriesLoading = false;
  String? categoriesError;

  bool get isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    titleController.text = item?["title"]?.toString() ?? "";
    categoryController.text = item?["category"]?.toString() ?? "";
    descriptionController.text = item?["description"]?.toString() ?? "";
    locationController.text = item?["location"]?.toString() ?? "";
    selectedType =
        item?["type"]?.toString() ??
        (widget.initialType == "found" ? "found" : "lost");
    selectedDate = _dateFrom(item?["date"]);
    loadCategories();
  }
  Future<void> loadCategories() async {
    setState(() => isCategoriesLoading = true);
    try {
      final result = await CategoryService().getCategories();
      if (!mounted) return;
      final subCategoryId = widget.item?["subCategoryId"];
      CategoryModel? foundCategory;
      SubCategoryModel? foundSubCategory;
      if (subCategoryId != null) {
        for (final category in result) {
          for (final sub in category.subCategories) {
            if (sub.id.toString() == subCategoryId.toString()) {
              foundCategory = category;
              foundSubCategory = sub;
              break;
            }
          }
          if (foundSubCategory != null) break;
        }
      }
      setState(() {
        categories = result;
        selectedCategory = foundCategory;
        selectedSubCategory = foundSubCategory;
        categoryController.text = foundSubCategory?.name ?? "";
        isCategoriesLoading = false;
        categoriesError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        categoriesError = "Could not load categories";
        isCategoriesLoading = false;
      });
      debugPrint("Categories Error: $e");
    }
  }

  DateTime? _dateFrom(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
    );
    if (date != null && mounted) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.whiteClr,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                child: ListTile(
                  leading: Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.primaryClr,
                  ),
                  title: Text("Take a photo"),
                  onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
                ),
              ),
              Material(
                child: ListTile(
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primaryClr,
                  ),
                  title: Text("Choose from gallery"),
                  onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || source == null) return;

    try {
      final image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() => selectedImage = image);
      }
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message ?? "Could not select that photo."),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not select that photo: $error")),
      );
    }
  }

  Future<void> _showFeedback({
    required String title,
    required String message,
    required String buttonLabel,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }

  Future<void> submitReport() async {
    if (titleController.text.trim().isEmpty ||
        selectedSubCategory == null ||
        descriptionController.text.trim().isEmpty ||
        locationController.text.trim().isEmpty ||
        selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }
    setState(() => isLoading = true);
    try {
      if (isEditing) {
        final imageIds = selectedImage == null
            ? <int>[]
            : (widget.item?["imageIds"] as List? ?? [])
                .map((id) => int.tryParse(id.toString()))
                .whereType<int>()
                .toList();
        await ReportService().updateReport(
          id: int.parse(widget.item!["id"].toString()),
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          type: selectedType == "found" ? "FoundItem" : "LostItem",
          subCategoryId: selectedSubCategory!.id,
          date: selectedDate!,
          location: locationController.text.trim(),
          imageIdsToRemove: imageIds,
          image: selectedImage == null ? null : File(selectedImage!.path),
        );
      } else {
        await ReportService().createReport(
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          type: selectedType == "found" ? "FoundItem" : "LostItem",
          subCategoryId: selectedSubCategory!.id,
          date: selectedDate!,
          location: locationController.text.trim(),
          image: selectedImage == null ? null : File(selectedImage!.path),
        );
      }
      if (!mounted) return;
      setState(() => isLoading = false);
      await _showFeedback(
        title: isEditing ? "Report updated" : "Report submitted",
        message: isEditing
            ? "Your report has been updated successfully."
            : "Your report has been submitted successfully.",
        buttonLabel: "Done",
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      setState(() => isLoading = false);
      await _showFeedback(
        title: isEditing ? "Couldn't save changes" : "Couldn't submit report",
        message: error.toString(),
        buttonLabel: "Done",
      );
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemImageUrl = widget.item?["imageUrl"]?.toString();
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: EdgeInsets.fromLTRB(23, 8, 0, 12),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryClr,
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        title: Text(
          isEditing ? "Edit report" : "Report an item",
          style: AppStyles.style24ExtraBold,
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20),
                      LostFoundToggle(
                        first: "I lost something",
                        second: "I found something",
                        initialValue: selectedType,
                        onChanged: (value) =>
                            setState(() => selectedType = value),
                      ),
                      SizedBox(height: 20),
                      ReportImagePicker(
                        selectedImage: selectedImage == null
                            ? null
                            : File(selectedImage!.path),
                        currentImageUrl: itemImageUrl,
                        onTap: pickImage,
                      ),
                      SizedBox(height: 24),
                      Text("Item title", style: AppStyles.style12Medium),
                      SizedBox(height: 8),
                      ReportTextField(
                        hintText: "Navy canvas backpack",
                        controller: titleController,
                      ),
                      SizedBox(height: 12),
                      Text("Category", style: AppStyles.style12Medium),
                    SizedBox(height: 8),

                    DropdownButtonFormField<CategoryModel>(
                      value: selectedCategory,
                      isExpanded: true,
                      decoration: InputDecoration(
                        hintText: "Select category",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem<CategoryModel>(
                          value: category,
                          child: Text(category.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value;
                          selectedSubCategory = null;
                          categoryController.clear();
                        });
                      },
                    ),

                    SizedBox(height: 12),

                    Text("SubCategory", style: AppStyles.style12Medium),
                    SizedBox(height: 8),

                    DropdownButtonFormField<SubCategoryModel>(
                      value: selectedSubCategory,
                      isExpanded: true,
                      decoration: InputDecoration(
                        hintText: "Select subcategory",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: (selectedCategory?.subCategories ?? [])
                          .map((sub) {
                        return DropdownMenuItem<SubCategoryModel>(
                          value: sub,
                          child: Text(sub.name),
                        );
                      }).toList(),
                      onChanged: selectedCategory == null
                          ? null
                          : (value) {
                              setState(() {
                                selectedSubCategory = value;
                                categoryController.text = value?.name ?? "";
                              });
                            },
                    ),

                    if (isCategoriesLoading)
                      Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: CircularProgressIndicator(),
                      ),

                    if (categoriesError != null)
                      Text(
                        categoriesError!,
                        style: TextStyle(color: Colors.red),
                      ),
                      SizedBox(height: 12),
                      Text("Description", style: AppStyles.style12Medium),
                      SizedBox(height: 8),
                      ReportTextField(
                        hintText: "Describe your item...",
                        maxLines: 4,
                        maxLength: 500,
                        controller: descriptionController,
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Last seen",
                                  style: AppStyles.style12Medium,
                                ),
                                SizedBox(height: 8),
                                ReportTextField(
                                  hintText: "Library",
                                  controller: locationController,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: ReportDateField(
                              selectedDate: selectedDate,
                              onTap: pickDate,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 18),
                      Center(
                        child: Text(
                          "Keep private details out of your public report",
                          textAlign: TextAlign.center,
                          style: AppStyles.style12Medium.copyWith(
                            color: AppColors.skipClr,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: ReportSubmitButton(
                isLoading: isLoading,
                label: isEditing ? "Save changes" : "Submit report",
                onPressed: submitReport,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
