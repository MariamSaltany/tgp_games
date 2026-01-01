import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tgp_games/helpers/consts.dart';
import 'package:tgp_games/helpers/functions_helper.dart';
import 'package:tgp_games/providers/games_provider.dart';
import 'package:tgp_games/widgets/statics/shimmer_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class SingleGameScreen extends StatefulWidget {
  const SingleGameScreen({super.key, required this.gameId});
  final String gameId;
  @override
  State<SingleGameScreen> createState() => _SingleGameScreenState();
}

class _SingleGameScreenState extends State<SingleGameScreen> {
  bool textExpanded = false;
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<GamesProvider>().getSingleGame(widget.gameId);
      }
    });
  }

  Future<void> _openUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      debugPrint("Could not launch $url");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GamesProvider>(
      builder: (context, gamesConsumer, _) {
        final game = gamesConsumer.currentGameModel;
        final bool isLoading = game == null;

        return Scaffold(
          appBar: AppBar(title: Text(isLoading ? "Loading..." : game.title)),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isLoading
                    ? SizedBox(
                        width: getSize(context).width,
                        height: getSize(context).height * 0.25,
                        child: const ShimmerWidget(),
                      )
                    : Image.network(
                        game.thumbnail,
                        width: getSize(context).width,
                        height: getSize(context).height * 0.25,
                        fit: BoxFit.cover,
                        errorBuilder: (context, _, __) =>
                            const Icon(Icons.broken_image, size: 50),
                      ),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    isLoading ? "Loading..." : game.title,
                    style: labelLarge,
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Text(
                        isLoading
                            ? "Loading description..."
                            : (game.description ?? game.shortDescription),
                        style: bodyMedium,
                        maxLines: textExpanded ? 100 : 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => textExpanded = !textExpanded),
                        icon: Icon(
                          textExpanded
                              ? CupertinoIcons.chevron_up
                              : CupertinoIcons.chevron_down,
                        ),
                      ),
                    ],
                  ),
                ),

                if (!isLoading && (game.screenshots?.isNotEmpty ?? false))
                  SizedBox(
                    height: getSize(context).height * 0.2,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: game.screenshots?.length ?? 0,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              game.screenshots?[index].image ?? "",
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 20),

                if (!isLoading) ...[
                  if (game.gameUrl.isNotEmpty)
                    _buildButton(
                      label: "PLAY NOW",
                      icon: Icons.play_circle_fill,
                      onPressed: () => _openUrl(game.gameUrl),
                      isPrimary: true,
                    ),
                  const SizedBox(height: 12),
                  if (game.freetogameProfileUrl.isNotEmpty)
                    _buildButton(
                      label: "VIEW FREETOGAME PROFILE",
                      icon: Icons.account_box_rounded,
                      onPressed: () => _openUrl(game.freetogameProfileUrl),
                      isPrimary: false,
                    ),
                ],

                if (!isLoading && game.minimumSystemRequirements != null)
                  _buildRequirementsSection(game.minimumSystemRequirements!),

                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRequirementsSection(requirements) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const Text(
            "Minimum System Requirements",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildReqRow("OS", requirements.os),
          _buildReqRow("Processor", requirements.processor),
          _buildReqRow("Memory", requirements.memory),
          _buildReqRow("Graphics", requirements.graphics),
          _buildReqRow("Storage", requirements.storage),
        ],
      ),
    );
  }

  Widget _buildReqRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          children: [
            TextSpan(
              text: "$label: ",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isPrimary,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: isPrimary
          ? ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
            )
          : OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(label),
            ),
    );
  }
}
