import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // A list of titles for the AppBar that corresponds to each bottom nav item.
  static const List<String> _appBarTitles = <String>[
    'My Team',
    'Predict',
    'Leaderboard',
    'Shop',
    'Profile',
  ];

  // A list of placeholder widgets for the body of each screen.
  static final List<Widget> _widgetOptions = <Widget>[
    const Center(child: Text('Team Screen', style: TextStyle(fontSize: 24, color: Colors.white))),
    const Center(child: Text('Predict Screen', style: TextStyle(fontSize: 24, color: Colors.white))),
    const Center(child: Text('Leaderboard Screen', style: TextStyle(fontSize: 24, color: Colors.white))),
    const Center(child: Text('Shop Screen', style: TextStyle(fontSize: 24, color: Colors.white))),
    const Center(child: Text('Profile Screen', style: TextStyle(fontSize: 24, color: Colors.white))),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A192F), // Dark navy blue from your theme
        elevation: 0,
        title: Text(
          _appBarTitles[_selectedIndex],
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        // You can add other AppBar icons here if needed, like notifications or settings.
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.group_outlined),
            activeIcon: Icon(Icons.group),
            label: 'Team',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.online_prediction_outlined),
            activeIcon: Icon(Icons.online_prediction),
            label: 'Predict',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard_outlined),
            activeIcon: Icon(Icons.leaderboard),
            label: 'Leaderboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            activeIcon: Icon(Icons.shopping_bag),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        // Styling to match your theme
        backgroundColor: const Color(0xFF0A192F),
        type: BottomNavigationBarType.fixed, // Ensures all labels are visible
        selectedItemColor: Theme.of(context).colorScheme.primary, // The accent blue
        unselectedItemColor: Colors.white.withOpacity(0.6),
        showUnselectedLabels: true,
      ),
    );
  }
}
