import 'package:flutter/material.dart';
import '../../services/api_service.dart'; // Import the service

//-///////////////////////////////////////////////////////////////////////////
// 1. Data Model for a Player
//-///////////////////////////////////////////////////////////////////////////
class Player {
  final int id;
  final String name;
  final String club;
  final String league;
  final String position;
  final String imageUrl;

  Player({
    required this.id,
    required this.name,
    required this.club,
    required this.league,
    required this.position,
    required this.imageUrl,
  });

  factory Player.fromJson(Map<String, dynamic> json, String leagueName) {
    return Player(
      id: json['player']['id'] ?? 0,
      name: json['player']['name'] ?? 'Unknown',
      club: json['statistics'][0]['team']['name'] ?? 'Unknown',
      league: leagueName,
      position: _mapPosition(json['statistics'][0]['games']['position']),
      imageUrl: json['player']['photo'] ?? 'https://placehold.co/100x100/334155/ffffff?text=NP',
    );
  }

  static String _mapPosition(String? apiPosition) {
    switch (apiPosition) {
      case 'Goalkeeper': return 'GK';
      case 'Defender': return 'DEF';
      case 'Midfielder': return 'MID';
      case 'Attacker': return 'FWD';
      default: return 'N/A';
    }
  }
}

//-///////////////////////////////////////////////////////////////////////////
// 2. Main Team Selection Screen Widget
//-///////////////////////////////////////////////////////////////////////////
class TeamSelectionScreen extends StatefulWidget {
  const TeamSelectionScreen({super.key});

  @override
  State<TeamSelectionScreen> createState() => _TeamSelectionScreenState();
}

class _TeamSelectionScreenState extends State<TeamSelectionScreen> {
  // State variables
  List<Player> _allPlayers = [];
  List<Player> _selectedPlayers = [];
  late List<Player> _filteredPlayers;
  bool _isLoading = true;
  String? _error;

  final TextEditingController _searchController = TextEditingController();
  String? _selectedLeague;
  String? _selectedClub;
  String? _selectedPosition;

  // A helper to check if any filter is currently active
  bool get _isFilterActive =>
      _selectedLeague != null ||
          _selectedClub != null ||
          _selectedPosition != null ||
          _searchController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _filteredPlayers = [];
    _fetchPlayersData();
    _searchController.addListener(_filterPlayers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Fetches player data using the ApiService and updates the UI state.
  Future<void> _fetchPlayersData() async {
    try {
      final players = await ApiService.getAllPlayers(season: 2023);
      if (mounted) {
        setState(() {
          _allPlayers = players;
          _filteredPlayers = players;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _filterPlayers() {
    setState(() {
      _filteredPlayers = _allPlayers.where((player) {
        final searchLower = _searchController.text.toLowerCase();
        final nameMatch = player.name.toLowerCase().contains(searchLower);
        final leagueMatch = _selectedLeague == null || player.league == _selectedLeague;
        final clubMatch = _selectedClub == null || player.club == _selectedClub;
        final positionMatch = _selectedPosition == null || player.position == _selectedPosition;
        return nameMatch && leagueMatch && clubMatch && positionMatch;
      }).toList();
    });
  }

  /// NEW: Resets all active filters to their default state.
  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedLeague = null;
      _selectedClub = null;
      _selectedPosition = null;
    });
    // The search controller's listener will automatically call _filterPlayers,
    // but we call it here as well to ensure the UI updates if only dropdowns were active.
    _filterPlayers();
  }

  void _togglePlayerSelection(Player player) {
    setState(() {
      if (_selectedPlayers.contains(player)) {
        _selectedPlayers.remove(player);
      } else {
        if (_selectedPlayers.length < 15) {
          _selectedPlayers.add(player);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("You can only select a maximum of 15 players.")),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _buildBody(),
      floatingActionButton: _buildConfirmButton(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('Error: $_error', style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
        ),
      );
    }
    if (_allPlayers.isEmpty) {
      return const Center(child: Text('No players found for the current season.', style: TextStyle(color: Colors.white)));
    }
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildSelectedPlayersBar()),
        SliverToBoxAdapter(child: _buildFilters()),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 80),
          sliver: _buildSliverGrid(),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    final leagues = _allPlayers.map((p) => p.league).toSet().toList();
    final clubs = _allPlayers.map((p) => p.club).toSet().toList();
    final positions = ['GK', 'DEF', 'MID', 'FWD'];

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search for a player...',
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: const Icon(Icons.search, color: Colors.white54),
              filled: true,
              fillColor: Colors.grey[900],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildDropdown(leagues, 'League', _selectedLeague, (val) => setState(() { _selectedLeague = val; _filterPlayers(); }))),
              const SizedBox(width: 8),
              Expanded(child: _buildDropdown(clubs, 'Club', _selectedClub, (val) => setState(() { _selectedClub = val; _filterPlayers(); }))),
              const SizedBox(width: 8),
              Expanded(child: _buildDropdown(positions, 'Position', _selectedPosition, (val) => setState(() { _selectedPosition = val; _filterPlayers(); }))),
            ],
          ),
          // NEW: Conditionally display the "Clear Filters" button
          if (_isFilterActive)
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: TextButton.icon(
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Clear All Filters'),
                onPressed: _clearFilters,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white70,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ... All other code (_buildSliverGrid, PlayerCard, etc.) remains the same

  Widget _buildSliverGrid() {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          final player = _filteredPlayers[index];
          final isSelected = _selectedPlayers.contains(player);
          return PlayerCard(
            player: player,
            isSelected: isSelected,
            onTap: () => _togglePlayerSelection(player),
          );
        },
        childCount: _filteredPlayers.length,
      ),
    );
  }

  Widget _buildSelectedPlayersBar() {
    return Container(
      padding: const EdgeInsets.all(12.0),
      color: const Color(0xFF0A192F),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_selectedPlayers.length}/15 Players Selected',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _selectedPlayers.length / 15.0,
            backgroundColor: Colors.grey[800],
            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 60,
            child: _selectedPlayers.isEmpty
                ? const Center(child: Text('Select players to see your squad', style: TextStyle(color: Colors.white54)))
                : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedPlayers.length,
              itemBuilder: (context, index) {
                final player = _selectedPlayers[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: CircleAvatar(
                    radius: 30,
                    backgroundImage: NetworkImage(player.imageUrl),
                    onBackgroundImageError: (_, __) {},
                    child: InkWell(
                      onTap: () => _togglePlayerSelection(player),
                      child: const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.close, color: Colors.white),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(List<String> items, String hint, String? value, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          hint: Text(hint, style: const TextStyle(color: Colors.white54)),
          dropdownColor: Colors.grey[800],
          style: const TextStyle(color: Colors.white),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: _selectedPlayers.length == 15 ? () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Squad Confirmed!")),
          );
        } : null,
        child: const Text(
          'Confirm Squad',
          style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class PlayerCard extends StatelessWidget {
  final Player player;
  final bool isSelected;
  final VoidCallback onTap;

  const PlayerCard({
    super.key,
    required this.player,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: CircleAvatar(
                        radius: 40,
                        backgroundImage: NetworkImage(player.imageUrl),
                        onBackgroundImageError: (_, __) {},
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(player.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(player.club, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _getPositionColor(player.position),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  player.position,
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            if (isSelected)
              Positioned(
                top: 8,
                left: 8,
                child: Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary, size: 20),
              ),
          ],
        ),
      ),
    );
  }

  Color _getPositionColor(String position) {
    switch (position) {
      case 'GK': return Colors.orange;
      case 'DEF': return Colors.blue;
      case 'MID': return Colors.green;
      case 'FWD': return Colors.red;
      default: return Colors.grey;
    }
  }
}
