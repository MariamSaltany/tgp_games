import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:tgp_games/helpers/consts.dart';
import 'package:tgp_games/helpers/functions_helper.dart';
import 'package:tgp_games/providers/games_provider.dart';
import 'package:tgp_games/widgets/cards/game_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

//its stateful becouse the (cIndex) + platform filter changes
class _HomeScreenState extends State<HomeScreen> {
  @override
  // .. when to use satatefule widget its means the state changes inside the widget so we need a initstate to set the initial state
  void initState() {
    super.initState();
    // type of methods future.microtask is to run the code after the build methodto render the widget first before ask for data from provider
    Future.microtask(
      () => context.read<GamesProvider>().changePlatform(GamePlatform.all),
    );
  }

  int cIndex = 0;
  @override
  // re runder when the provider notifyListeners() the Consumer listen to that and re render only this part of the widget tree
  Widget build(BuildContext context) {
    return Consumer<GamesProvider>(
      builder: (context, gamesConsumer, _) {
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            child: Text(gamesConsumer.games.length.toString()),
            onPressed: () {},
          ),
          body: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    gamesConsumer.changePlatform(GamePlatform.values[cIndex]);
                  },

                  child: Skeletonizer(
                    enabled: gamesConsumer.busy,
                    child: GridView.builder(
                      padding: const EdgeInsets.all(8),
                      physics: const AlwaysScrollableScrollPhysics(),

                      itemCount: gamesConsumer.displayGames.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.7,
                          ),
                      itemBuilder: (context, index) {
                        return GameCard(
                          gameModel: gamesConsumer.displayGames[index],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),

          bottomNavigationBar: BottomNavigationBar(
            currentIndex: cIndex,
            onTap: (value) {
              setState(() {
                cIndex = value;
              });
              gamesConsumer.changePlatform(GamePlatform.values[value]);
            },
            // TOASK : use const for things dones once
            items: [
              BottomNavigationBarItem(label: "All", icon: Icon(Icons.gamepad)),
              BottomNavigationBarItem(label: "PC", icon: Icon(Icons.tv)),
              BottomNavigationBarItem(label: "Browser", icon: Icon(Icons.web)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: getSize(context).width,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [primaryColor, purpleColor]),
      ),
      child: Image.asset(
        "assets/stupidLogo.png",
        width: getSize(context).width * 0.2,
        height: getSize(context).height * 0.1,
        fit: BoxFit.contain,
      ),
    );
  }
}
