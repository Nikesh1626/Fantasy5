import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../mainscreen/team/team_selection_screen.dart'; // Required for the Player class definition

//-///////////////////////////////////////////////////////////////////////////
// API Service Class
//-///////////////////////////////////////////////////////////////////////////
class ApiService {
  static const String _baseUrl = 'https://v3.football.api-sports.io';
  static final String? _apiKey = dotenv.env['API_FOOTBALL_KEY'];

  static const Map<String, int> _leagueIds = {
    'Premier League': 39,
    'La Liga': 140,
    'Serie A': 135,
    'Bundesliga': 78,
    'Ligue 1': 61,
  };

  static Map<String, String> get _headers {
    if (_apiKey == null) {
      throw Exception("API Key not found in .env file. Make sure it's loaded in main.dart");
    }
    return {
      'x-rapidapi-host': 'v3.football.api-sports.io',
      'x-rapidapi-key': _apiKey!,
    };
  }

  /// Fetches all players from all leagues concurrently to speed up loading.
  static Future<List<Player>> getAllPlayers({required int season}) async {
    // Create a list of future operations, one for each league.
    final List<Future<List<Player>>> futurePlayerLists = [];

    for (var entry in _leagueIds.entries) {
      // Add the future returned by _fetchPlayersForLeague to the list.
      // The code doesn't wait here; it just adds the task to be run in parallel.
      futurePlayerLists.add(_fetchPlayersForLeague(season: season, leagueName: entry.key, leagueId: entry.value));
    }

    // `Future.wait` runs all the futures in the list at the same time and waits for all to complete.
    final List<List<Player>> results = await Future.wait(futurePlayerLists);

    // Flatten the list of lists into a single, combined list of players.
    final List<Player> allPlayers = results.expand((playerList) => playerList).toList();

    print('Finished fetching all players concurrently. Total players found: ${allPlayers.length}');
    return allPlayers;
  }

  /// Helper function that fetches all players for a SINGLE league, handling pagination up to a limit.
  static Future<List<Player>> _fetchPlayersForLeague({required int season, required String leagueName, required int leagueId}) async {
    List<Player> playersInLeague = [];
    int currentPage = 1;
    int totalPages = 1;
    const int pageLimit = 10; // Limit to fetching a maximum of 10 pages per league.

    do {
      final uri = Uri.parse('$_baseUrl/players?league=$leagueId&season=$season&page=$currentPage');
      try {
        final response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['response'] != null) {
            final playersJson = data['response'] as List;
            playersInLeague.addAll(playersJson.map((p) => Player.fromJson(p, leagueName)));

            // Get the total number of pages from the first successful response
            if (currentPage == 1) {
              totalPages = data['paging']['total'] ?? 1;
            }
          }
        } else {
          print('Failed to load players for $leagueName (Page $currentPage): ${response.body}');
          break; // Exit loop for this league on error
        }
      } catch (e) {
        print('Error fetching players for $leagueName (Page $currentPage): $e');
        break; // Exit loop for this league on error
      }

      print('Fetched page $currentPage of $totalPages for $leagueName...');
      currentPage++;

    } while (currentPage <= totalPages && currentPage <= pageLimit); // Stop if we reach the total pages OR our 10-page limit.

    return playersInLeague;
  }

  /// Fetches all fixtures (matches).
  static Future<List<dynamic>> getAllFixtures({required int season, String? status}) async {
    // This function can also be made concurrent if needed in the future.
    List<dynamic> allFixtures = [];
    for (var leagueId in _leagueIds.values) {
      String url = '$_baseUrl/fixtures?league=$leagueId&season=$season';
      if (status != null) {
        url += '&status=$status';
      }
      final uri = Uri.parse(url);

      try {
        final response = await http.get(uri, headers: _headers);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['response'] != null) {
            allFixtures.addAll(data['response'] as List);
          }
        } else {
          print('Failed to load fixtures for league $leagueId: ${response.body}');
        }
      } catch (e) {
        print('Error fetching fixtures for league $leagueId: $e');
      }
    }
    return allFixtures;
  }
}
