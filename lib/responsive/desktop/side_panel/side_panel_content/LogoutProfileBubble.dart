import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/responsive/desktop/dashboard/projectDashboard/projectDashFeed.dart';
import 'package:flutter_application_1/responsive/desktop/desk_decks.dart';
import 'package:flutter_application_1/responsive/desktop/profile_popup/desk_profile_popup.dart';
import 'package:flutter_application_1/responsive/desktop/routes/go_routes.dart';
import 'package:flutter_application_1/util/PopupDialog.dart';
import 'package:flutter_application_1/util/auth/registerForm.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/util/logger/CarbonLogger.dart';
import 'package:flutter_application_1/util/providers/ProjectProvider.dart';
import 'package:flutter_application_1/util/ui/CarbonCircleAvatar.dart';
import 'package:flutter_application_1/util/ui/pillButton.dart';
import 'package:flutter_application_1/util/ui/tactile_button.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';
import 'package:http/browser_client.dart' as httpClient;
import '../../../../util/providers/userAuthProvider.dart';
import '../../../../util/providers/userProvider.dart';

class LogoutProfileBubble extends StatefulWidget {
  const LogoutProfileBubble({
    Key? key,
    // required dynamic Function()? onPressed,
  }) : super(key: key);
  @override
  State<LogoutProfileBubble> createState() => _LogoutProfileBubbleState();
  // TODO: implement createState
}

/// {@macro add_todo_popup_card}
class _LogoutProfileBubbleState extends State<LogoutProfileBubble> {
  bool logoutIconClicked = false;
  // logoutIcon and avatar
  double logoutIconY = 0;
  double avatarY = 0;
  double logoutIconOpacity = 1;
  double avatarOpacity = 1;
  // logoutButton and cancelButton
  double logoutButtonY = 2;
  double cancelButtonY = 2;
  double logoutButtonOpacity = 0;
  double cancelButtonOpacity = 0;

  late UserProvider _userProvider;
  late ProjectProvider _projectProvider;
  @override
  void initState() {
    super.initState();
    _userProvider = context.read<UserProvider>();
    _projectProvider = context.read<ProjectProvider>();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlurryContainer(
        borderRadius: 50.w(context),
        height: max(50, 4.w(context)),
        color: tran,
        // padding: EdgeInsetsGeometry.symmetric(
        // vertical: 2.w(context), horizontal: 5.w(context)),
        child: Stack(
          // fit: StackFit.expand,
          children: [
            //
            // Logout Arrow Icon
            Wrap(
              spacing: 1.5.w(context),
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AnimatedSlide(
                  duration: Duration(milliseconds: 250),
                  offset: Offset(0, logoutIconY),
                  curve: Curves.fastOutSlowIn,
                  child: AnimatedOpacity(
                    opacity: logoutIconOpacity,
                    duration: Duration(milliseconds: 250),
                    child: Visibility(
                      visible: !logoutIconClicked,
                      child: TactileButton(
                          scale: 1.05,
                          onTap: () {
                            setState(() {
                              logoutIconClicked = !logoutIconClicked;
                              // logoutIcon and avatar
                              logoutIconY = -1;
                              avatarY = -1;
                              logoutIconOpacity = 0;
                              avatarOpacity = 0;
                              // logoutButton and cancelButton
                              logoutButtonOpacity = 1;
                              cancelButtonOpacity = 1;
                              logoutButtonY = 0;
                              cancelButtonY = 0;
                            });
                          },
                          child: Container(
                              padding: EdgeInsets.all(0.5.w(context)),
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: deckBorderColor)),
                              child: Icon(
                                Ionicons.chevron_back,
                                size: 1.5.w(context),
                              ))),
                    ),
                  ),
                ),
                //
                // User Avatar
                AnimatedSlide(
                    duration: Duration(milliseconds: 500),
                    offset: Offset(0, avatarY),
                    curve: Curves.fastOutSlowIn,
                    child: AnimatedOpacity(
                      opacity: avatarOpacity,
                      duration: const Duration(milliseconds: 250),
                      child: Visibility(
                        visible: !logoutIconClicked,
                        child: TactileButton(
                          onTap: () {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                opaque: false,
                                barrierDismissible: true,
                                fullscreenDialog: false,
                                transitionDuration:
                                    const Duration(milliseconds: 700),
                                pageBuilder: (_, __, ___) {
                                  return Hero(
                                    tag: 'profileHeroTag',
                                    flightShuttleBuilder: flightShuttleBuilder,
                                    child: Center(
                                      child: ProfilePopup(
                                        username: context
                                            .read<UserProvider>()
                                            .username,
                                      ),
                                    ),
                                  );
                                },
                                transitionsBuilder: (_, anim, __, child) =>
                                    FadeTransition(opacity: anim, child: child),
                              ),
                            );
                          },
                          scale: 1.05,
                          child: Stack(
                            children: [
                              CarbonCircleAvatar(
                                  username: _userProvider.username,
                                  statusColor:
                                      _userProvider.isOnline ? green : red,
                                  width: 2.5.w(context)),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: CircleAvatar(
                                  backgroundColor:
                                      _userProvider.isOnline ? green : red,
                                  radius: 0.3.w(context),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    )),
              ],
            ),
            Wrap(
              spacing: 0.5.w(context),
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                //
                // Cancel Button
                AnimatedSlide(
                    duration: Duration(milliseconds: 250),
                    offset: Offset(0, cancelButtonY),
                    curve: Curves.fastOutSlowIn,
                    child: AnimatedOpacity(
                      duration: Duration(milliseconds: 250),
                      opacity: cancelButtonOpacity,
                      child: Visibility(
                        visible: logoutIconClicked,
                        child: TactileButton(
                          scale: 1.05,
                          onTap: () => setState(() {
                            logoutIconClicked = !logoutIconClicked;
                            // logoutIcon and avatar
                            logoutIconOpacity = 1;
                            avatarOpacity = 1;
                            logoutIconY = 0;
                            avatarY = 0;
                            // logoutButton and cancelButton
                            logoutButtonOpacity = 0;
                            cancelButtonOpacity = 0;
                            logoutButtonY = 1;
                            cancelButtonY = 1;
                          }),
                          child: Container(
                              padding: EdgeInsets.all(0.5.w(context)),
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: deckBorderColor)),
                              child: Icon(
                                Icons.close,
                                size: 1.5.w(context),
                              )),
                        ),
                      ),
                    )),
                //
                // Logout Button
                AnimatedSlide(
                    duration: Duration(milliseconds: 500),
                    offset: Offset(0, logoutButtonY),
                    curve: Curves.fastOutSlowIn,
                    child: AnimatedOpacity(
                      opacity: logoutButtonOpacity,
                      duration: Duration(milliseconds: 250),
                      child: Visibility(
                        visible: logoutIconClicked,
                        child: PillButton(
                          onTap: () async {
                            final userAuthProvider =
                                context.read<UserAuthProvider>();
                            bool res = await userAuthProvider.logout(context);
                            if (!res && context.mounted) {
                              showPopupMessage("Unable to log out!", context);
                            } else {
                              print(
                                  "Socket before logout: ${SocketIoClient.socket.connected}");

                              SocketIoClient.socket.disconnect();

                              print(
                                  "Socket after logout: ${SocketIoClient.socket.connected}");
                              _userProvider.setOnlineStatus(false);
                              _userProvider.updateUsername('');
                              router.go("/launch");
                            }
                          },
                          width: 5.75.w(context),
                          height: 2.25.w(context),
                          color1: red,
                          color2: red,
                          scale: 1.05,
                          horizontalPadding: max(10, 1.w(context)),
                          borderRadius: 50.w(context),
                          borderColor: tran,
                          text: "Logout",
                          textStyle:
                              TextStyle(fontSize: max(10, 2.sp(context))),
                        ),
                      ),
                    )),
              ],
            ),
          ],
        ));
  }
}
