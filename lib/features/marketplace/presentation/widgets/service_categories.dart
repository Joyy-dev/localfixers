import 'package:flutter/material.dart';

class ServiceCategories extends StatelessWidget {
  final ValueChanged<String>? onCategorySelected;

  const ServiceCategories({super.key, this.onCategorySelected});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CategoryTile(
            title: 'Cleaning',
            imagePath: 'assets/images/water.png',
            height: 220,
            opacity: 0.5,
            onTap: () => onCategorySelected?.call('Cleaning'),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            children: [
              _CategoryTile(
                title: 'Plumbing',
                imagePath: 'assets/images/plumber.png',
                height: 100,
                opacity: 0.4,
                onTap: () => onCategorySelected?.call('Plumbing'),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _CategoryTile(
                      title: 'Electrician',
                      imagePath: 'assets/images/electrician.png',
                      height: 100,
                      opacity: 0.5,
                      onTap: () => onCategorySelected?.call('Electrician'),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _CategoryTile(
                      title: 'Gardening',
                      imagePath: 'assets/images/clean.png',
                      height: 100,
                      opacity: 0.5,
                      onTap: () => onCategorySelected?.call('Gardening'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String title;
  final String imagePath;
  final double height;
  final double opacity;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.title,
    required this.imagePath,
    required this.height,
    required this.opacity,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        height: height,
        padding: const EdgeInsets.all(8),
        alignment: Alignment.bottomLeft,
        decoration: BoxDecoration(
          color: Colors.black,
          image: DecorationImage(
            fit: BoxFit.cover,
            opacity: opacity,
            image: AssetImage(imagePath),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
