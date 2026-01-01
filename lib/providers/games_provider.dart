import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:tgp_games/helpers/consts.dart';
import 'package:tgp_games/models/game_model.dart';
import 'package:tgp_games/models/single_game_model.dart';

enum GamePlatform { all, pc, browser }

extension GamePlatformExtension on GamePlatform {
  String? get apiKey {
    switch (this) {
      case GamePlatform.pc:
        return "pc";
      case GamePlatform.browser:
        return "browser";
      case GamePlatform.all:
        return null;
    }
  }
}

class GamesProvider with ChangeNotifier {
  bool busy = false; // like isLoading in react
  void setBusy(bool status) {
    busy = status;
    notifyListeners();
  }

  bool failed = false;

  void setFailed(bool status) {
    failed = status;
    notifyListeners();
  }

  List<GameModel> games = [];

  void getGames(String? platformQuery) async {
    setBusy(true);
    setFailed(false);
    try {
      final url =
          "$baseUrl/games${platformQuery != null ? "?platform=${platformQuery.toLowerCase()}" : ""}";
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print(
          "RESPONSE GET : $baseUrl/games${platformQuery != null ? "?platform=${platformQuery.toLowerCase()}" : ""}",
        );
        print("RESPONSE STATUS CODE : ${response.statusCode}");
        print("RESPONSE BODY : ${response.body}");
      }
      if (response.statusCode == 200) {
        final List<dynamic> decodedData = jsonDecode(response.body);
        games = decodedData.map((g) => GameModel.fromJson(g)).toList();

        setBusy(false);
      } else {
        setFailed(true);
        setBusy(false);
      }
    } catch (e) {
      debugPrint("SocketException or Parsing Error: $e");
      setFailed(true);
      setBusy(false);
    }
  }

  SingleGameModel? currentGameModel;

  Future<void> getSingleGame(String gId) async {
    currentGameModel = null;
    setBusy(true);
    final response = await http.get(Uri.parse("$baseUrl/game?id=$gId"));

    if (kDebugMode) {
      print("RESPONSE GET : $baseUrl/game?id=$gId");
      print("RESPONSE STATUS CODE : ${response.statusCode}");
      print("RESPONSE BODY : ${response.body}");
    }

    if (response.statusCode == 200) {
      currentGameModel = SingleGameModel.fromJson(jsonDecode(response.body));
      setBusy(false);
      setFailed(false);
    } else {
      setBusy(false);
      setFailed(true);
    }
  }

  void changePlatform(GamePlatform platform) {
    getGames(platform.apiKey);
  }

  List<GameModel> get displayGames {
    if (busy && games.isEmpty) {
      return List.generate(6, (index) => GameModel.dummy());
    }
    return games;
  }
}
