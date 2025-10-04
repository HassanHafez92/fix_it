import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fix_it/core/utils/bloc_utils.dart';
import 'package:fix_it/l10n/app_localizations.dart';
import 'package:fix_it/features/services/presentation/bloc/search_bloc/search_bloc.dart';
import 'package:fix_it/features/services/presentation/widgets/search_service_card.dart';
import 'package:fix_it/features/providers/presentation/widgets/provider_card.dart';

/// SearchScreen
///
/// Business rules:
/// - Describe the business rules that this class enforces.
///
/// Dependencies:
/// - List important dependencies or preconditions.
///
/// Error scenarios:
/// - Describe common error conditions and how they are handled.
/// SearchScreen
///
/// Business rules:
/// - Describe the business rules that this class enforces.
///
/// Dependencies:
/// - List important dependencies or preconditions.
///
/// Error scenarios:
/// - Describe common error conditions and how they are handled.

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  /// initState
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)

  @override

  /// initState
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)
  void initState() {
    super.initState();
    // Focus on search field when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  /// dispose
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)

  @override

  /// dispose
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  /// build
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)

  @override

  /// build
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.search),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: l10n.searchForServiceOrProvider,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    safeAddEvent<SearchBloc>(context, const ClearSearchEvent());
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (query) {
                if (query.isNotEmpty) {
                  safeAddEvent<SearchBloc>(
                      context, SearchQueryChangedEvent(query));
                } else {
                  safeAddEvent<SearchBloc>(context, const ClearSearchEvent());
                }
              },
              onSubmitted: (query) {
                if (query.isNotEmpty) {
                  safeAddEvent<SearchBloc>(context, PerformSearchEvent(query));
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: FilterChip(
                    label: Text(l10n.services),
                    selected: true,
                    onSelected: (value) {
                      // Toggle services filter
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilterChip(
                    label: Text(l10n.providers),
                    selected: true,
                    onSelected: (value) {
                      // Toggle providers filter
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                if (state is SearchInitial) {
                  return _buildRecentSearches(context);
                } else if (state is SearchLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is SearchResultsLoaded) {
                  if (state.services.isEmpty && state.providers.isEmpty) {
                    return Center(
                      child: Text(l10n.noSearchResults),
                    );
                  }
                  return _buildSearchResults(context, state);
                } else if (state is SearchError) {
                  return Center(
                    child: Text(l10n.errorOcurred(state.message)),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSearches(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            l10n.recentSearches,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            children: [
              _buildRecentSearchItem(l10n.plumber),
              _buildRecentSearchItem(l10n.electrician),
              _buildRecentSearchItem(l10n.cleaning),
              _buildRecentSearchItem(l10n.ac),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentSearchItem(String query) {
    return ListTile(
      leading: const Icon(Icons.history),
      title: Text(query),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        _searchController.text = query;
        safeAddEvent<SearchBloc>(context, PerformSearchEvent(query));
      },
    );
  }

  Widget _buildSearchResults(BuildContext context, SearchResultsLoaded state) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: l10n.services),
              Tab(text: l10n.providers),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildServicesTab(context, state.services),
                _buildProvidersTab(context, state.providers),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesTab(BuildContext context, List services) {
    final l10n = AppLocalizations.of(context)!;
    if (services.isEmpty) {
      return Center(
        child: Text(l10n.noServicesMatchYourSearch),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: services.length,
      itemBuilder: (context, index) {
        return SearchServiceCard(service: services[index]);
      },
    );
  }

  Widget _buildProvidersTab(BuildContext context, List providers) {
    final l10n = AppLocalizations.of(context)!;
    if (providers.isEmpty) {
      return Center(
        child: Text(l10n.noProvidersMatchYourSearch),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: providers.length,
      itemBuilder: (context, index) {
        return ProviderCard(provider: providers[index]);
      },
    );
  }
}
