import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class FilterModal extends StatefulWidget {
  final String? selectedSort;
  final Set<String> selectedTypes;
  final Function(String?, Set<String>) onApply;

  const FilterModal({
    super.key,
    required this.selectedSort,
    required this.selectedTypes,
    required this.onApply,
  });

  @override
  State<FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  late String? _selectedSort;
  late Set<String> _selectedTypes;

  @override
  void initState() {
    super.initState();
    _selectedSort = widget.selectedSort;
    _selectedTypes = Set.from(widget.selectedTypes);
  }

  void _applyFilter() {
    widget.onApply(_selectedSort, _selectedTypes);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const Align(
                alignment: Alignment.center,
                child: Text(
                  "Filters",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.black,
                    child: Icon(Icons.close, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            "Sort by",
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _FilterPill(
                label: "Newest first",
                selected: _selectedSort == "Newest first",
                onTap: () {
                  setState(() => _selectedSort = "Newest first");
                  _applyFilter();
                },
              ),
              _FilterPill(
                label: "Oldest first",
                selected: _selectedSort == "Oldest first",
                onTap: () {
                  setState(() => _selectedSort = "Oldest first");
                  _applyFilter();
                },
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            "Fossil type",
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _FilterPill(
                label: "Mammals",
                selected: _selectedTypes.contains("Mammals"),
                onTap: () {
                  setState(() {
                    _selectedTypes.contains("Mammals")
                        ? _selectedTypes.remove("Mammals")
                        : _selectedTypes.add("Mammals");
                  });
                  _applyFilter();
                },
              ),
              _FilterPill(
                label: "Marine mammals",
                selected: _selectedTypes.contains("Marine mammals"),
                onTap: () {
                  setState(() {
                    _selectedTypes.contains("Marine mammals")
                        ? _selectedTypes.remove("Marine mammals")
                        : _selectedTypes.add("Marine mammals");
                  });
                  _applyFilter();
                },
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedSort = null;
                      _selectedTypes.clear();
                    });
                    _applyFilter();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[100],
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: const Text(
                    "Clear All",
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _FilterPill({
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.white,
          border: Border.all(color: Colors.black, width: 1),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }
}
