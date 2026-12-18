
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  String selectedCategory = 'All';
  String selectedSort = 'Recommended';
  RangeValues priceRange = const RangeValues(100, 5000);
  bool onlyDiscount = false;
  bool onlyAvailable = true;

  final List<String> categories = [
    'All',
    'Fashion',
    'Beauty',
    'Electronics',
    'Bags',
    'Footwear',
    'Home',
    'Jewellery',
    'Grocery',
  ];

  final List<String> sortOptions = [
    'Recommended',
    'Price: Low to High',
    'Price: High to Low',
    'Newest First',
    'Top Rated',
  ];

  void resetFilters() {
    setState(() {
      selectedCategory = 'All';
      selectedSort = 'Recommended';
      priceRange = const RangeValues(100, 5000);
      onlyDiscount = false;
      onlyAvailable = true;
    });
  }

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.warmBrown,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppTheme.softText,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text(
          'Filter & Sort',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: resetFilters,
            child: const Text(
              'Reset',
              style: TextStyle(
                color: AppTheme.primaryPink,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.lightPink),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                  'Sort By',
                  'Choose how you want to view products',
                ),
                const SizedBox(height: 15),
                ...sortOptions.map((option) {
                  return RadioListTile<String>(
                    value: option,
                    groupValue: selectedSort,
                    activeColor: AppTheme.primaryPink,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      option,
                      style: const TextStyle(
                        color: AppTheme.warmBrown,
                        fontSize: 13,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        selectedSort = value!;
                      });
                    },
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.lightPink),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                  'Categories',
                  'Select your favourite collection',
                ),
                const SizedBox(height: 15),
                Wrap(
                  spacing: 9,
                  runSpacing: 10,
                  children: categories.map((category) {
                    final selected = selectedCategory == category;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCategory = category;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppTheme.primaryPink
                              : AppTheme.cream,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? AppTheme.primaryPink
                                : AppTheme.lightPink,
                          ),
                        ),
                        child: Text(
                          category,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppTheme.warmBrown,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.lightPink),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle(
                  'Price Range',
                  'Set your comfortable shopping budget',
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${priceRange.start.round()}',
                      style: const TextStyle(
                        color: AppTheme.primaryPink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '₹${priceRange.end.round()}',
                      style: const TextStyle(
                        color: AppTheme.primaryPink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                RangeSlider(
                  values: priceRange,
                  min: 100,
                  max: 5000,
                  divisions: 49,
                  activeColor: AppTheme.primaryPink,
                  inactiveColor: AppTheme.lightPink,
                  onChanged: (value) {
                    setState(() {
                      priceRange = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.lightPink),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppTheme.primaryPink,
                  title: const Text(
                    'Discounted Products Only',
                    style: TextStyle(
                      color: AppTheme.warmBrown,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: const Text(
                    'Show products with special offers',
                    style: TextStyle(
                      color: AppTheme.softText,
                      fontSize: 11,
                    ),
                  ),
                  value: onlyDiscount,
                  onChanged: (value) {
                    setState(() {
                      onlyDiscount = value;
                    });
                  },
                ),
                const Divider(color: AppTheme.lightPink),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppTheme.primaryPink,
                  title: const Text(
                    'Available Products Only',
                    style: TextStyle(
                      color: AppTheme.warmBrown,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: const Text(
                    'Hide currently unavailable items',
                    style: TextStyle(
                      color: AppTheme.softText,
                      fontSize: 11,
                    ),
                  ),
                  value: onlyAvailable,
                  onChanged: (value) {
                    setState(() {
                      onlyAvailable = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {
                  'category': selectedCategory,
                  'sort': selectedSort,
                  'minPrice': priceRange.start,
                  'maxPrice': priceRange.end,
                  'discountOnly': onlyDiscount,
                  'availableOnly': onlyAvailable,
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryPink,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              child: const Text(
                'Apply Filters',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
