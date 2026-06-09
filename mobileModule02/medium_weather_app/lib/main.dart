import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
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

  String selectedLocation = 'No location selected';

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
    super.dispose();
  }

  void searchCity(String city) {
    setState(() {
      selectedLocation = city;
    });
  }

  Future<void> useGeolocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      setState(() {
        selectedLocation = 'Geolocalitation is not available, please enable it in your App settings';;
      });
      return;
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      setState(() {
        selectedLocation = 'Geolocalitation is not available, please enable it in your App settings';;
      });
      return;
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        selectedLocation = 'Geolocalitation is not available, please enable it in your App settings';
      });
      return;
    }

    final Position position = await Geolocator.getCurrentPosition();

    setState(() {
      selectedLocation =
          '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
    });
  }
  Color getTextColor() {
    if (selectedLocation == 'Geolocalitation is not available, please enable it in your App settings') {
      return Colors.red;
    }

    return Colors.black;
  }
  Widget buildPage(String tabName) {
    return Center(
      child: Text(
        '$tabName\n$selectedLocation',
        style: TextStyle(
          fontSize: 28,
          color: getTextColor(),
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
          style: const TextStyle(fontSize: 20),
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
      body: TabBarView(
        controller: _tabController,
        children: [
          buildPage('Currently'),
          buildPage('Today'),
          buildPage('Weekly'),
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