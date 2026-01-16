import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models.dart';
import '../providers.dart';

class ReceiptCard extends ConsumerWidget {
  final UploadResult res;
  final String? selectedCategory;
  final ValueChanged<String?>? onCategoryChanged;
  final TextEditingController storeController;
  final TextEditingController totalController;
  final TextEditingController dateController;

  const ReceiptCard({
    super.key,
    required this.res,
    this.selectedCategory,
    this.onCategoryChanged,
    required this.storeController,
    required this.totalController,
    required this.dateController,
  });

  static const defaultCats = [
    'Utilities',
    'Food',
    'Groceries',
    'Transportation',
    'Health & Wellness',
    'Others'
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final categoriesAsync = ref.watch(categoriesProvider);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: storeController,
              builder: (context, value, _) {
                final storeName =
                    value.text.isNotEmpty ? value.text : (res.store ?? 'Unknown Store');
                return Text(storeName, style: textTheme.titleLarge);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: storeController,
              decoration: const InputDecoration(
                labelText: 'Store / Merchant',
                helperText: 'Edit if the merchant name is incorrect.',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: totalController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Total Amount',
                helperText: res.total != null
                    ? 'Detected total: ${res.total!.toStringAsFixed(2)}'
                    : 'Enter the total from the receipt.',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dateController,
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(
                labelText: 'Receipt Date (YYYY-MM-DD)',
                helperText: res.date != null
                    ? 'Detected date: ${res.date}'
                    : 'Enter an ISO date if missing.',
              ),
            ),
            const SizedBox(height: 12),
            Text('Predicted: ${res.category ?? 'No model'}'),
            const SizedBox(height: 8),
            _buildCategoryDropdown(categoriesAsync),
            const SizedBox(height: 8),
            ExpansionTile(
              title: const Text('OCR Text'),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(res.text),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(AsyncValue<CategoriesResponse> categoriesAsync) {
    return categoriesAsync.when(
      loading: () => DropdownButtonFormField<String>(
        value: selectedCategory ?? res.category ?? 'Others',
        items: defaultCats.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: onCategoryChanged,
        decoration: const InputDecoration(labelText: 'Correct / Confirm Category'),
      ),
      error: (_, __) => DropdownButtonFormField<String>(
        value: selectedCategory ?? res.category ?? 'Others',
        items: defaultCats.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: onCategoryChanged,
        decoration: const InputDecoration(labelText: 'Correct / Confirm Category'),
      ),
      data: (categories) {
        final items = <DropdownMenuItem<String>>[];

        // Add builtin categories
        for (final cat in categories.builtin) {
          items.add(DropdownMenuItem(value: cat.name, child: Text(cat.name)));
        }

        // Add separator and custom labels if any
        if (categories.custom.isNotEmpty) {
          items.add(DropdownMenuItem<String>(
            enabled: false,
            value: '__separator__',
            child: Text(
              '── Custom Labels ──',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ));

          for (final cat in categories.custom) {
            final color = cat.color != null
                ? Color(int.tryParse(cat.color!, radix: 16) ?? 0xFF6366F1)
                : null;

            items.add(DropdownMenuItem(
              value: cat.name,
              child: Row(
                children: [
                  if (color != null) ...[
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const Icon(Icons.label, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(cat.name),
                ],
              ),
            ));
          }
        }

        // Ensure selected value exists in items
        final allNames = categories.all.map((c) => c.name).toList();
        String currentValue = selectedCategory ?? res.category ?? 'Others';
        if (!allNames.contains(currentValue)) {
          currentValue = 'Others';
        }

        return DropdownButtonFormField<String>(
          value: currentValue,
          items: items,
          onChanged: onCategoryChanged,
          decoration: const InputDecoration(labelText: 'Correct / Confirm Category'),
        );
      },
    );
  }
}
