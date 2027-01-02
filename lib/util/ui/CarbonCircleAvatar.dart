import 'dart:math';
import 'package:flutter_application_1/responsive/desktop/desk_decks.dart';
import 'package:flutter_application_1/util/imports.dart';

class CarbonCircleAvatar extends StatelessWidget {
  CarbonCircleAvatar(
      {super.key,
      required this.username,
      required this.statusColor,
      this.width = 40});
  final String username;
  final Color statusColor;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: username,
      child: Stack(
        children: [
          Container(
            width: width,
            padding: EdgeInsets.all(max(9, 0.25.w(context))),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: deckBorderColor),
            ),
            child: Image.asset("images/creator.png"),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: CircleAvatar(
              backgroundColor: statusColor,
              radius: 0.3.w(context),
            ),
          )
        ],
      ),
    );
  }
}
