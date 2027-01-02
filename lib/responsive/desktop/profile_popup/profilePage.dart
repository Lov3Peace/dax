import 'package:flutter/material.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/responsive/desktop/profile_popup/desk_profile_popup.dart';
import 'package:flutter_application_1/util/providers/userProvider.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    return Hero(
      tag: 'profileHeroTag',
      flightShuttleBuilder: flightShuttleBuilder,
      child: ProfilePopup(username: userProvider.username),
    );
  }
}
