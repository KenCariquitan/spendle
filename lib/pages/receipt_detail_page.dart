import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models.dart';
import '../api_client.dart';
import '../providers.dart';

final apiProvider = Provider<ApiClient>((ref) => ApiClient());

class ReceiptDetailPage extends ConsumerStatefulWidget {
  final Receipt receipt;
  const ReceiptDetailPage({super.key, required this.receipt});

  @override
  ConsumerState<ReceiptDetailPage> createState() => _ReceiptDetailPageState();
}

class _ReceiptDetailPageState extends ConsumerState<ReceiptDetailPage> {
  late final TextEditingController storeCtl;
  late final TextEditingController dateCtl;
  late final TextEditingController totalCtl;
  String? category;
  bool _isCustomLabel = false;
  String? _selectedCustomLabelId;

  static const defaultCats = [
    'Utilities',
    'Food',
    'Groceries',
    'Transportation',
    'Health & Wellness',
    'Others'
  ];

  @override
  void initState() {
    super.initState();
    storeCtl = TextEditingController(text: widget.receipt.store ?? '');
    dateCtl = TextEditingController(text: widget.receipt.date ?? '');
    totalCtl = TextEditingController(
        text: widget.receipt.total?.toStringAsFixed(2) ?? '');
    category = widget.receipt.category ?? 'Others';
    // Check if the current category is a custom label (not in defaults)
    _isCustomLabel = !defaultCats.contains(category);
  }

  @override
  void dispose() {
    storeCtl.dispose();
    dateCtl.dispose();
    totalCtl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final api = ref.read(apiProvider);
    final t = double.tryParse(totalCtl.text);
    
    // Note: Usage count increment is now handled by backend when updating receipt
    final ok = await api.updateReceipt(
      id: widget.receipt.id,
      store: storeCtl.text.isEmpty ? null : storeCtl.text,
      date: dateCtl.text.isEmpty ? null : dateCtl.text,
      total: t,
      category: category,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? 'Saved' : 'Failed')),
      );
      if (ok) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = widget.receipt;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F0FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: const Text('Receipt Details'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: ListView(
            children: [
              // Top summary card with image + store + total
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        color: Colors.grey.shade200,
                        height: 160,
                        width: double.infinity,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.receipt_long,
                          size: 48,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.store ?? 'Unknown store',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                r.date ?? '',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (category != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: scheme.primary.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    category!,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              r.total != null
                                  ? '₱${r.total!.toStringAsFixed(2)}'
                                  : '₱0.00',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Editable fields card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: storeCtl,
                      decoration: const InputDecoration(
                        labelText: 'Store',
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: dateCtl,
                      decoration: const InputDecoration(
                        labelText: 'Date (YYYY-MM-DD)',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: totalCtl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Total (₱)',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildCategoryDropdown(),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Bottom actions (Cancel / Save)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text('Save changes'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a category dropdown that includes both builtin categories and custom labels.
  Widget _buildCategoryDropdown() {
    final categoriesAsync = ref.watch(categoriesProvider);

    return categoriesAsync.when(
      loading: () => DropdownButtonFormField<String>(
        value: defaultCats.contains(category) ? category : 'Others',
        items: defaultCats
            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
            .toList(),
        onChanged: (v) => setState(() {
          category = v;
          _isCustomLabel = false;
          _selectedCustomLabelId = null;
        }),
        decoration: const InputDecoration(
          labelText: 'Category',
          prefixIcon: Icon(Icons.category_outlined),
        ),
      ),
      error: (_, __) => DropdownButtonFormField<String>(
        value: defaultCats.contains(category) ? category : 'Others',
        items: defaultCats
            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
            .toList(),
        onChanged: (v) => setState(() {
          category = v;
          _isCustomLabel = false;
          _selectedCustomLabelId = null;
        }),
        decoration: const InputDecoration(
          labelText: 'Category',
          prefixIcon: Icon(Icons.category_outlined),
        ),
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
                mainAxisSize: MainAxisSize.min,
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
        String currentValue = category ?? 'Others';
        if (!allNames.contains(currentValue)) {
          currentValue = 'Others';
        }

        // Check if it's a custom label
        final customCat = categories.custom.where((c) => c.name == currentValue).firstOrNull;

        return DropdownButtonFormField<String>(
          value: currentValue,
          items: items,
          onChanged: (v) {
            if (v == null || v == '__separator__') return;
            final selectedCustom = categories.custom.where((c) => c.name == v).firstOrNull;
            setState(() {
              category = v;
              _isCustomLabel = selectedCustom != null;
              _selectedCustomLabelId = selectedCustom?.id;
            });
          },
          decoration: const InputDecoration(
            labelText: 'Category',
            prefixIcon: Icon(Icons.category_outlined),
          ),
        );
      },
    );
  }
}
