import 'package:flutter/material.dart';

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
  String selectedLocation = "";

  final List<Tab> tabs = const [
    Tab(
      icon: Icon(Icons.cloud),
      text: 'Currently',
    ),
    Tab(
      icon: Icon(Icons.today),
      text: 'Today',
    ),
    Tab(
      icon: Icon(Icons.calendar_month),
      text: 'Weekly',
    ),
  ];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: tabs.length,
      vsync: this,
      initialIndex: 0,
    );
  }

  @override
  void dispose() {
    // Liberamos el controlador cuando la pantalla se destruye.
    _tabController.dispose();
    super.dispose();
  }

  void searchCity(String city) {
    setState(() {
      selectedLocation = city;
    });
  }

  void useGeolocation() {
    setState(() {
      selectedLocation = 'Geolocation';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          style: const TextStyle(
            fontSize: 20,
          ),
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
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
              ),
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
        backgroundColor: Color.fromARGB(255, 102, 124, 138),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          Center(child: Text('Currently\n$selectedLocation', style: TextStyle(fontSize: 32), textAlign: TextAlign.center,)),
          Center(child: Text('Today\n$selectedLocation', style: TextStyle(fontSize: 32), textAlign: TextAlign.center,)),
          Center(child: Text('Weekly\n$selectedLocation', style: TextStyle(fontSize: 32), textAlign: TextAlign.center,)),
        ]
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