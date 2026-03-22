// lib/features/restaurant/presentation/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/network/api_client.dart';
import '../providers/home_provider.dart';
import '../widgets/restaurant_card.dart';

final _searchQueryProvider = StateProvider<String>((ref) => '');

final _searchResultsProvider =
    FutureProvider.family<List<RestaurantSummaryModel>, String>((ref, q) async {
  if (q.isEmpty) return [];
  final res = await ref.read(dioProvider).get('/restaurants/search', queryParameters: {'q': q});
  final restaurants = (res.data['restaurants'] as List)
      .map((e) => RestaurantSummaryModel.fromJson(e))
      .toList();
  return restaurants;
});

class SearchScreen extends ConsumerStatefulWidget {
  final String? query;
  const SearchScreen({super.key, this.query});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.query ?? '');
    if (widget.query != null && widget.query!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(_searchQueryProvider.notifier).state = widget.query!;
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(_searchQueryProvider);
    final resultsAsync = ref.watch(_searchResultsProvider(query));

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: (v) {
            Future.delayed(const Duration(milliseconds: 400), () {
              ref.read(_searchQueryProvider.notifier).state = v;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search restaurants or dishes…',
            prefixIcon:
                const Icon(Icons.search, color: AppColors.textHint),
            suffixIcon: _ctrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _ctrl.clear();
                      ref.read(_searchQueryProvider.notifier).state = '';
                    },
                  )
                : null,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            fillColor: Colors.transparent,
          ),
        ),
      ),
      body: query.isEmpty
          ? _EmptySearch()
          : resultsAsync.when(
              loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary)),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (restaurants) => restaurants.isEmpty
                  ? Center(
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                        const Icon(Icons.search_off,
                            size: 64, color: AppColors.textHint),
                        const SizedBox(height: 12),
                        Text('No results for "$query"',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 16)),
                      ]))
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: restaurants.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 10),
                      itemBuilder: (_, i) =>
                          RestaurantCard(restaurant: restaurants[i]),
                    ),
            ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  final _recent = const ['Burger King', 'Pizza Hut', 'KFC', 'Sushi'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Recent searches',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _recent.map((s) => Chip(
            label: Text(s),
            avatar: const Icon(Icons.history, size: 16,
                color: AppColors.textSecondary),
            deleteIcon: const Icon(Icons.close, size: 14),
            onDeleted: () {},
          )).toList(),
        ),
      ]),
    );
  }
}
