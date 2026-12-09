import 'package:flutter/material.dart';
import '../models/city_suggestion.dart';

class SuggestionList extends StatelessWidget {
  final bool isLoading;
  final List<CitySuggestion> suggestions;
  final Function(CitySuggestion) onCitySelected;

  const SuggestionList({
    super.key,
    required this.isLoading,
    required this.suggestions,
    required this.onCitySelected,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const LinearProgressIndicator();
    }

    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Material(
      color: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 250),
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final CitySuggestion city = suggestions[index];

            return ListTile(
              title: Text(city.name),
              subtitle: Text('${city.region}, ${city.country}'),
              onTap: () {
                onCitySelected(city);
              },
            );
          },
        ),
      ),
    );
  }
}