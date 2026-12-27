import 'package:material_ui/material_ui.dart';

/// The widest that a list page gets.
const pageWidth = 1080.0;

/// From this width, the menu is at the side.
const sideMenuWidth = 900.0;

/// Keeps a page readable on a wide screen.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: pageWidth),
      child: child,
    ),
  );
}

/// One column of cards, or two on a wide screen.
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final large = MediaQuery.textScalerOf(context).scale(10) > 13;
      if (box.maxWidth < 700 || large) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: cards,
        );
      }
      return Column(
        children: [
          for (var i = 0; i < cards.length; i += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cards[i]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < cards.length
                        ? cards[i + 1]
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
