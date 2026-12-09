import 'package:flutter/material.dart';

import 'models/city_suggestion.dart';
import 'models/weather_data.dart';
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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent,
      ),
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

  final GeocodingService geocodingService = GeocodingService();
  final GeolocationService geolocationService = GeolocationService();
  final WeatherService weatherService = WeatherService();

  List<CitySuggestion> suggestions = [];
  bool isLoadingSuggestions = false;

  String locationName = 'No location selected';
  String errorMessage = '';
  WeatherData? weatherData;

  final List<Tab> tabs = const [
    Tab(icon: Icon(Icons.cloud), text: 'Current'),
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

  Future<void> searchCity(String cityName) async {
    setState(() {
      locationName = cityName;
      errorMessage = '';
      suggestions = [];
    });

    final List<CitySuggestion> results =
        await geocodingService.searchCities(cityName);

    if (results.isEmpty) {
      setState(() {
        errorMessage = 'Could not find any result for the supplied address or coordinates';
        weatherData = null;
      });
      return;
    }

    await selectCity(results.first);
  }

  Future<void> selectCity(CitySuggestion city) async {
    searchController.text = city.name;

    setState(() {
      locationName = '${city.name}, ${city.region}, ${city.country}';
      errorMessage = '';
      suggestions = [];
    });

    final WeatherData? data =
        await weatherService.fetchWeather(city.latitude, city.longitude);

    setState(() {
      weatherData = data;
      if (data == null) {
        errorMessage = 'The service connection is lost, please check your internet connection or try again later';
      }
    });
  }

  Future<void> useGeolocation() async {
    final GeolocationResult result =
        await geolocationService.getCurrentCoordinates();

    if (!result.success) {
      setState(() {
        errorMessage = result.message;
        weatherData = null;
      });
      return;
    }

    final CitySuggestion? city =
        await geocodingService.reverseGeocode(
      result.latitude!,
      result.longitude!,
    );

    setState(() {
      if (city != null) {
        locationName =
            '${city.name}, ${city.region}, ${city.country}';
      } else {
        locationName =
            '${result.latitude!.toStringAsFixed(6)} '
            '${result.longitude!.toStringAsFixed(6)}';
      }

      errorMessage = '';
      suggestions = [];
    });

    final WeatherData? data =
        await weatherService.fetchWeather(
      result.latitude!,
      result.longitude!,
    );

    setState(() {
      weatherData = data;

      if (data == null) {
        errorMessage = 'The service connection is lost, please check your internet connection or try again later';
      }
    });
  }

  Widget buildCurrentPage() {
    if (errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          errorMessage,
          style: const TextStyle(fontSize: 24, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (weatherData == null) {
      return const Center(child: Text('Loading weather...'));
    }

    return Center(
      child: Text(
        '$locationName\n\n'
        'Temperature: ${weatherData!.current.temperature} °C\n'
        'Weather: ${weatherData!.current.description}\n'
        'Wind speed: ${weatherData!.current.windSpeed} km/h',
        style: const TextStyle(fontSize: 24),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget buildTodayPage() {
    if (errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          errorMessage,
          style: const TextStyle(fontSize: 24, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (weatherData == null) {
      return const Center(child: Text('Loading weather...'));
    }

    return ListView.builder(
      itemCount: weatherData!.hourly.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              locationName,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          );
        }

        if (index == 1) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Hour',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Temp',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Wind',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }

        final HourlyWeather hour = weatherData!.hourly[index - 2];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(hour.time),
              ),
              Expanded(
                flex: 2,
                child: Text('${hour.temperature} °C'),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text('${hour.windSpeed} km/h'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildWeeklyPage() {
    if (errorMessage.isNotEmpty) {
      return Center(
        child: Text(
          errorMessage,
          style: const TextStyle(fontSize: 24, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (weatherData == null) {
      return const Center(child: Text('Loading weather...'));
    }

    return ListView.builder(
      itemCount: weatherData!.daily.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              locationName,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          );
        }

        if (index == 1) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Day',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Min',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Max',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Weather',
                    textAlign: TextAlign.right,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        }

        final DailyWeather day = weatherData!.daily[index - 2];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(day.date),
              ),
              Expanded(
                flex: 1,
                child: Text('${day.minTemperature}°'),
              ),
              Expanded(
                flex: 1,
                child: Text('${day.maxTemperature}°'),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(day.description),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/background.jpg',
          fit: BoxFit.cover,
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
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
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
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
                    buildCurrentPage(),
                    buildTodayPage(),
                    buildWeeklyPage(),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: BottomAppBar(
            color: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            child: TabBar(
              controller: _tabController,
              tabs: tabs,
              labelColor: Colors.blue,
              unselectedLabelColor: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}
