import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/cubits/home_cubit.dart';
import '../../src/generated/l10n/app_localizations.dart';

class SearchSection extends StatefulWidget {
  final int? userId;
  final VoidCallback? onSearchPerformed;  // ADDED: Callback for scroll
  
  const SearchSection({
    super.key, 
    required this.userId,
    this.onSearchPerformed,  // ADDED: Optional callback
  });

  @override
  State<SearchSection> createState() => _SearchSectionState();
}

class _SearchSectionState extends State<SearchSection> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      context.read<HomeCubit>().searchProducts(query, widget.userId);
      widget.onSearchPerformed?.call();  // ADDED: Trigger scroll callback
    } else {
      // If search is empty, reload all products
      context.read<HomeCubit>().load(widget.userId, null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          // Search input field with white background and border
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              height: 45,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: loc.searchHint,
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _performSearch(),
                      onChanged: (value) {
                        // Optional: Search as user types (debounce recommended)
                        if (value.isEmpty) {
                          context.read<HomeCubit>().load(widget.userId, null);  // FIXED: Use widget.userId
                        }
                      },
                    ),
                  ),
                  // Clear button when text is entered
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                        context.read<HomeCubit>().load(widget.userId, null);  // FIXED: Use widget.userId
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Yellow search button
          GestureDetector(
            onTap: _performSearch,
            child: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: const Color(0xFFFFC107),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.search,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
