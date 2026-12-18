import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:wosafe/theme.dart';

class Ho extends StatefulWidget {
  const Ho({super.key});

  @override
  State<Ho> createState() => _HoState();
}

class _HoState extends State<Ho> {
  late YoutubePlayerController _controller;
  final List<YoutubePlayerController> _controllers = [];
  static const _tileColors = [W.peach, W.lavender, W.mint, W.sky, W.butter, W.blush];
  List<String> urls = [
    'https://youtu.be/tD9JPEq0lJ0',
    'https://youtu.be/T7aNSRoDCmg',
    'https://youtu.be/bR476k1hPNk',
    'https://youtu.be/Gx3_x6RH1J4',
    'https://youtu.be/bLB85VwjkY0',
    'https://youtu.be/kPdnSPjuucE',
    'https://youtu.be/Ww1DeUSC94o',
  ];
  @override
  void initState() {
    for (var url in urls) {
      String? videoId = YoutubePlayer.convertUrlToId(url);
      if (videoId != null) {
        _controller = YoutubePlayerController(initialVideoId: videoId);
        _controllers.add(_controller);
      }
    }

    super.initState();
  }

  Widget buildController(int no) {
    return YoutubePlayer(
      controller: _controllers[no],
      showVideoProgressIndicator: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      // Column (not a lazy list) so players are not torn down while scrolling.
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Self defence', style: W.display(28)),
            const SizedBox(height: 6),
            const Text(
              'Short videos with simple moves you can practise at home.',
              style: TextStyle(color: W.inkSoft, fontSize: 15),
            ),
            for (var i = 0; i < _controllers.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Tile(
                  color: _tileColors[i % _tileColors.length],
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: buildController(i),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                        child: Text('Lesson ${i + 1}', style: W.display(18)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
