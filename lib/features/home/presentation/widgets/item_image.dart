import 'package:flutter/material.dart';

class ItemImage extends StatelessWidget {
  const ItemImage({super.key, required this.item});
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.network(
          item["imageUrl"] ?? "",
          fit: BoxFit.fill,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.black12,
              child: Icon(
                Icons.image_not_supported_outlined,
                size: 48,
                color: Colors.black45,
              ),
            );
          },
        ),
      ),
    );
  }
}
