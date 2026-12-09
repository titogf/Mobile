import 'package:flutter/material.dart';

import 'models/city_suggestion.dart';
import 'models/weather_data.dart';
import 'services/geocoding_service.dart';
import 'services/geolocation_service.dart';
import 'services/weather_service.dart';
import 'widgets/suggestion_list.dart';
import 'widgets/temperature_chart.dart';
import 'widgets/weather_condition_icon.dart';
import 'widgets/weekly_temperature_chart.dart';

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

    final List<CitySuggestion> results = await geocodingService.searchCities(
      query,
    );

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

    final List<CitySuggestion> results = await geocodingService.searchCities(
      cityName,
    );

    if (results.isEmpty) {
      setState(() {
        errorMessage =
            'Could not find any result for the supplied address or coordinates';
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

    final WeatherData? data = await weatherService.fetchWeather(
      city.latitude,
      city.longitude,
    );

    setState(() {
      weatherData = data;
      if (data == null) {
        errorMessage =
            'The service connection is lost, please check your internet connection or try again later';
      }
    });
  }

  Future<void> useGeolocation() async {
    final GeolocationResult result = await geolocationService
        .getCurrentCoordinates();

    if (!result.success) {
      setState(() {
        errorMessage = result.message;
        weatherData = null;
      });
      return;
    }

    final CitySuggestion? city = await geocodingService.reverseGeocode(
      result.latitude!,
      result.longitude!,
    );

    setState(() {
      if (city != null) {
        locationName = '${city.name}, ${city.region}, ${city.country}';
      } else {
        locationName =
            '${result.latitude!.toStringAsFixed(6)} '
            '${result.longitude!.toStringAsFixed(6)}';
      }

      errorMessage = '';
      suggestions = [];
    });

    final WeatherData? data = await weatherService.fetchWeather(
      result.latitude!,
      result.longitude!,
    );

    setState(() {
      weatherData = data;

      if (data == null) {
        errorMessage =
            'The service connection is lost, please check your internet connection or try again later';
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

    final CurrentWeather current = weatherData!.current;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
            decoration: BoxDecoration(
              color: const Color.fromARGB(190, 0, 0, 0),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 20,
                      color: Colors.white70,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        locationName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                WeatherConditionIcon(
                  weatherCode: current.weatherCode,
                  size: 78,
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      current.temperature,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 64,
                        height: 1.05,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        '°C',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  current.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(color: Colors.white24, height: 1),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.air,
                      color: Colors.lightBlueAccent,
                      size: 24,
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'Wind',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${current.windSpeed} km/h',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Location data © OpenStreetMap contributors',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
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

    final List<HourlyWeather> hourly = weatherData!.hourly;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.white70),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  locationName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: BoxDecoration(
            color: const Color.fromARGB(190, 0, 0, 0),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Temperature today (°C)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              TemperatureChart(hourlyWeather: hourly),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Hourly forecast',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: hourly.isEmpty ? 1 : hourly.length,
            itemBuilder: (context, index) {
              if (hourly.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No hourly forecast available.'),
                );
              }

              final HourlyWeather hour = hourly[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(190, 0, 0, 0),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 56,
                          child: Text(
                            hour.time,
                            style: const TextStyle(
                              color: Colors.lightBlueAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        WeatherConditionIcon(
                          weatherCode: hour.weatherCode,
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            hour.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${hour.temperature}°C',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        const Icon(Icons.air, color: Colors.white54, size: 18),
                        const SizedBox(width: 7),
                        const Text(
                          'Wind',
                          style: TextStyle(color: Colors.white54),
                        ),
                        const Spacer(),
                        Text(
                          '${hour.windSpeed} km/h',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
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

    final List<DailyWeather> daily = weatherData!.daily;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.white70),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  locationName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: BoxDecoration(
            color: const Color.fromARGB(190, 0, 0, 0),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Minimum and maximum temperatures (°C)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              WeeklyTemperatureChart(dailyWeather: daily),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '7-day forecast',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: daily.isEmpty ? 1 : daily.length,
            itemBuilder: (context, index) {
              if (daily.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No weekly forecast available.'),
                );
              }

              final DailyWeather day = daily[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(190, 0, 0, 0),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        _weekdayName(day.date),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    WeatherConditionIcon(
                      weatherCode: day.weatherCode,
                      size: 32,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: Text(
                        day.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '↑ ${day.maxTemperature}°',
                          style: const TextStyle(
                            color: Color(0xFFFFB74D),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '↓ ${day.minTemperature}°',
                          style: const TextStyle(
                            color: Colors.lightBlueAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _weekdayName(String date) {
    const List<String> weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    try {
      return weekdays[DateTime.parse(date).weekday - 1];
    } on FormatException {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/background.jpg', fit: BoxFit.cover),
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
          body: Stack(
            children: [
              Positioned.fill(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    buildCurrentPage(),
                    buildTodayPage(),
                    buildWeeklyPage(),
                  ],
                ),
              ),
              if (isLoadingSuggestions || suggestions.isNotEmpty)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SuggestionList(
                    isLoading: isLoadingSuggestions,
                    suggestions: suggestions,
                    onCitySelected: selectCity,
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
