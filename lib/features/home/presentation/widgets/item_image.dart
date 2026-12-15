
import 'package:flutter/material.dart';

class ItemImage extends StatelessWidget {
  const ItemImage({super.key, required this.item});
    final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.network(
          item["imageUrl"] ?? "",
          fit: BoxFit.fill,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return Image.asset(
              "assets/images/leather-wallet-hero.png",
              fit: BoxFit.cover,
            );
          },
        ),
      ),
    );
  }
}