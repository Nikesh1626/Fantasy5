import 'package:flutter/material.dart';
import 'team/team_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<String> _appBarTitles = <String>[
    'My Team',
    'Predict',
    'Leaderboard',
    'Shop',
    'Profile',
  ];

  // The list of screens to show for each tab
  static final List<Widget> _widgetOptions = <Widget>[
    const TeamSelectionScreen(), // Correctly displays your team selection screen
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
        backgroundColor: const Color(0xFF0A192F),
        elevation: 0,
        title: Text(
          _appBarTitles[_selectedIndex],
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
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
        backgroundColor: const Color(0xFF0A192F),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.white.withOpacity(0.6),
        showUnselectedLabels: true,
      ),
    );
  }
}
