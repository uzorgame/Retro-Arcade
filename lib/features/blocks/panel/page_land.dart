part of 'page_portrait.dart';

class PageLand extends StatelessWidget {
  const PageLand({super.key});

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    height -= MediaQuery.of(context).viewInsets.vertical;
    return SizedBox.expand(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1A1A),
              Color(0xFF0A0A0A),
              Color(0xFF0A0A0A),
            ],
          ),
        ),
        child: Padding(
          padding: MediaQuery.of(context).padding,
          child: Stack(
            children: [

              Positioned.fill(
                child: CustomPaint(
                  painter: _RetroGridPainter(),
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Spacer(),
                        SystemButtonGroup(),
                        Spacer(),
                        Padding(
                          padding: EdgeInsets.only(left: 40, bottom: 40),
                          child: DropButton(),
                        )
                      ],
                    ),
                  ),
                  _ScreenDecoration(child: Screen.fromHeight(height * 0.8)),
                  const Expanded(
                    child: Column(
                      children: <Widget>[
                        Spacer(),
                        DirectionController(),
                        SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),

              const Positioned(
                top: 8,
                right: 8,
                child: HomeButton(),
              ),

              Positioned(
                top: 16,
                left: 16,
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [retroGold, retroBronze],
                  ).createShader(bounds),
                  child: const Text(
                    'Blocks',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'monospace',
                      letterSpacing: 4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
