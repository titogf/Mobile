import 'package:flutter/material.dart';

import 'models/city_suggestion.dart';
import 'services/geocoding_service.dart';
import 'services/geolocation_service.dart';
import 'services/weather_service.dart';
import 'widgets/suggestion_list.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final TextEditingController searchController = TextEditingController();

  String selectedLocation = 'No location selected';
  bool locationError = false;

  List<CitySuggestion> suggestions = [];
  bool isLoadingSuggestions = false;

  final GeocodingService geocodingService = GeocodingService();
  final GeolocationService geolocationService = GeolocationService();
  final WeatherService weatherService = WeatherService();

  final List<Tab> tabs = const [
    Tab(icon: Icon(Icons.cloud), text: 'Currently'),
    Tab(icon: Icon(Icons.today), text: 'Today'),
    Tab(icon: Icon(Icons.calendar_month), text: 'Weekly'),
  ];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: tabs.length,
      vsync: this,
      initialIndex: 0,
    );

    useGeolocation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> searchSuggestions(String query) async {
    if (query.length < 2) {
      setState(() {
        suggestions = [];
      });
      return;
    }

    setState(() {
      isLoadingSuggestions = true;
    });

    final List<CitySuggestion> results =
        await geocodingService.searchCities(query);

    setState(() {
      suggestions = results;
      isLoadingSuggestions = false;
    });
  }

  Future<void> searchCity(String city) async {
    setState(() {
      selectedLocation = city;
      locationError = false;
      suggestions = [];
    });
  }

  Future<void> selectCity(CitySuggestion city) async {
    searchController.text = city.name;

    setState(() {
      selectedLocation =
          '${city.name}, ${city.region}, ${city.country}\n'
          '${city.latitude.toStringAsFixed(6)} ${city.longitude.toStringAsFixed(6)}';
      locationError = false;
      suggestions = [];
    });

    await weatherService.fetchWeather(city.latitude, city.longitude);
  }

  Future<void> useGeolocation() async {
    final GeolocationResult result =
        await geolocationService.getCurrentCoordinates();

    if (!result.success) {
      setState(() {
        selectedLocation = result.message;
        locationError = true;
      });
      return;
    }

    setState(() {
      selectedLocation =
          '${result.latitude!.toStringAsFixed(6)} ${result.longitude!.toStringAsFixed(6)}';
      locationError = false;
      suggestions = [];
    });

    await weatherService.fetchWeather(result.latitude!, result.longitude!);
  }

  Widget buildPage(String tabName) {
    return Center(
      child: Text(
        '$tabName\n$selectedLocation',
        style: TextStyle(
          fontSize: 28,
          color: locationError ? Colors.red : Colors.black,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: searchController,
          style: const TextStyle(fontSize: 20),
          onChanged: searchSuggestions,
          onSubmitted: searchCity,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search location...',
            border: InputBorder.none,
          ),
        ),
        actions: [
          const Center(
            child: Text(
              '|',
              style: TextStyle(fontSize: 24, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 40),
            child: IconButton(
              onPressed: useGeolocation,
              icon: const Icon(Icons.near_me),
              color: Colors.white,
            ),
          ),
        ],
        backgroundColor: const Color.fromARGB(255, 102, 124, 138),
      ),
      body: Column(
        children: [
          SuggestionList(
            isLoading: isLoadingSuggestions,
            suggestions: suggestions,
            onCitySelected: selectCity,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                buildPage('Currently'),
                buildPage('Today'),
                buildPage('Weekly'),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: TabBar(
          controller: _tabController,
          tabs: tabs,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
        ),
      ),
    );
  }
}