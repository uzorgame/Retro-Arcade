import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:retro_arcade_collection/features/blocks/gamer/gamer.dart';
import 'package:retro_arcade_collection/features/blocks/material/audios.dart';
import 'package:retro_arcade_collection/features/blocks/panel/page_portrait.dart';
import 'package:retro_arcade_collection/features/blocks/gamer/keyboard.dart';

class BlocksPage extends StatefulWidget {
  const BlocksPage({super.key});

  @override
  State<BlocksPage> createState() => _BlocksPageState();
}

class _BlocksPageState extends State<BlocksPage> {
  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Sound(
        child: Game(
          child: KeyboardController(
            child: const PagePortrait(),
          ),
        ),
      ),
    );
  }
}
