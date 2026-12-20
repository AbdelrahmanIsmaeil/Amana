import 'package:amana/core/themes/app_colors.dart';
import 'package:amana/core/themes/app_styles.dart';
import 'package:flutter/material.dart';

class SearchTextField extends StatelessWidget {
  const SearchTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.filterOptions = const [],
    this.selectedFilter,
    this.onFilterChanged,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final List<String> filterOptions;
  final String? selectedFilter;
  final ValueChanged<String>? onFilterChanged;

  Future<void> _showFilters(BuildContext context) async {
    if (filterOptions.isEmpty || onFilterChanged == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Material(
          color: AppColors.whiteClr,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  "Filter by category",
                  style: AppStyles.style18ExtraBold,
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.65,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: filterOptions.length,
                  itemBuilder: (context, index) {
                    final option = filterOptions[index];
                    return Material(
                      color: AppColors.whiteClr,
                      child: ListTile(
                        title: Text(option),
                        trailing: selectedFilter == option
                            ? Icon(Icons.check, color: AppColors.primaryClr)
                            : null,
                        onTap: () {
                          onFilterChanged!(option);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      cursorColor: AppColors.primaryClr,
      cursorWidth: 2.5,
      decoration: InputDecoration(
        fillColor: AppColors.whiteClr,
        filled: true,
        prefixIcon: Padding(
          padding: EdgeInsets.only(left: 15),
          child: Icon(
            Icons.search,
            color: AppColors.skipClr,
            fontWeight: FontWeight.w900,
          ),
        ),
        hintText: hintText,
        hintStyle: AppStyles.style14Regular.copyWith(
          color: AppColors.textSecondaryClr,
        ),
        suffixIcon: Padding(
          padding: EdgeInsets.only(right: 8),
          child: CircleAvatar(
            backgroundColor: AppColors.primaryClr,
            child: IconButton(
              onPressed: () => _showFilters(context),
              icon: Icon(
                Icons.tune,
                color: AppColors.scaffoldClr,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: AppColors.borderClr, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: AppColors.primaryClr, width: 2.5),
        ),
      ),
    );
  }
}
