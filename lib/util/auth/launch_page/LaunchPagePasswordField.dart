import 'package:flutter/material.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/responsive/desktop/routes/go_routes.dart';
import 'package:flutter_application_1/responsive/desktop/util/responsive_shorthand.dart';
import 'package:flutter_application_1/util/PopupDialog.dart';
import 'package:flutter_application_1/util/auth/LoginRes.dart';
import 'package:flutter_application_1/util/auth/launch_page/RiveLoadingAnimation.dart';
import 'package:flutter_application_1/util/auth/registerForm.dart';
import 'package:flutter_application_1/util/providers/FeedSocketIoProvider.dart';
import 'package:flutter_application_1/util/providers/TeamSocketIoProvider.dart';
import 'package:flutter_application_1/util/providers/ProjectProvider.dart';
import 'package:flutter_application_1/util/providers/userAuthProvider.dart';
import 'package:flutter_application_1/util/providers/userProvider.dart';
import 'package:flutter_application_1/util/socket_io/socket_io_client.dart';
import 'package:flutter_application_1/util/ui/tactile_button.dart';
import 'package:get/utils.dart';
import 'package:provider/provider.dart';
import 'package:rive/rive.dart' as rive;
import 'package:rive/rive.dart';

class LaunchPagePasswordField extends StatefulWidget {
  LaunchPagePasswordField(
      {super.key,
      required this.passwordFocusNode,
      required this.passwordController,
      required this.usernameController,
      required this.rememberMe});

  final FocusNode passwordFocusNode;
  final TextEditingController passwordController;
  final TextEditingController usernameController;
  final bool rememberMe;

  @override
  State<LaunchPagePasswordField> createState() =>
      _LaunchPagePasswordFieldState();
}

class _LaunchPagePasswordFieldState extends State<LaunchPagePasswordField> {
  late UserProvider _userProvider;
  late UserAuthProvider _userAuthProvider;
  late ProjectProvider _projectProvider;
  late FeedSocketIoProvider _feedSocketIoProvider;
  late TeamSocketIoProvider _teamSocketIoProvider;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _userProvider = context.read<UserProvider>();
    _userAuthProvider = context.read<UserAuthProvider>();
    _projectProvider = context.read<ProjectProvider>();
    _feedSocketIoProvider = context.read<FeedSocketIoProvider>();
    _teamSocketIoProvider = context.read<TeamSocketIoProvider>();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      autofocus: true,
      focusNode: widget.passwordFocusNode,
      cursorColor: red,
      style: TextStyle(fontSize: 3.sp(context)),
      controller: widget.passwordController,
      // handles pressing 'Enter'
      onSubmitted: (value) async {
        // TO-DO: MOVE THIS TO A DEDICATED WIDGET
        final LoginRes res = await _userAuthProvider.login(
          widget.usernameController.text,
          widget.passwordController.text,
          widget.rememberMe,
        );
        if (!context.mounted) return;
        if (!res.success) {
          showDialog(
              context: context,
              builder: (context) {
                return PopupDialog(message: res.error);
              });
          widget.passwordFocusNode.requestFocus();
        } else {
          _feedSocketIoProvider.enableFeed();
          _teamSocketIoProvider.enableTeams();
          _userProvider.initUserData(res);
          _projectProvider.initProjectData(_userProvider.username);
          // Navigate to Dashboard
          showDialog(
              context: context,
              builder: (context) {
                return const RiveLoadingAnimation();
              });
          Future.delayed(3.seconds, () {
            router.pop();
            router.go("/");
          });
        }

        widget.passwordController.clear();
      },
      obscureText: true,
      decoration: InputDecoration(
        hintText: "Password",
        hintStyle: TextStyle(
          color: grey,
        ),
        suffixIcon: Padding(
          padding: EdgeInsets.only(right: 1.w(context)),
          child: TactileButton(
              onTap: () async {
                // TO-DO: MOVE THIS TO A DEDICATED WIDGET
                final LoginRes res = await _userAuthProvider.login(
                  widget.usernameController.text,
                  widget.passwordController.text,
                  widget.rememberMe,
                );
                if (!context.mounted) return;
                if (!res.success) {
                  showDialog(
                      context: context,
                      builder: (context) {
                        return PopupDialog(message: res.error);
                      });
                  widget.passwordFocusNode.requestFocus();
                } else {
                  _feedSocketIoProvider.enableFeed();
                  _teamSocketIoProvider.enableTeams();
                  _userProvider.initUserData(res);
                  _projectProvider.initProjectData(_userProvider.username);
                  // Navigate to Dashboard
                  showDialog(
                      context: context,
                      builder: (context) {
                        return const RiveLoadingAnimation();
                      });
                  Future.delayed(Duration(seconds: 3), () {
                    router.pop();
                    router.go("/");
                  });
                }
                widget.passwordController.clear();
              },
              scale: 1.1,
              child: Icon(
                Icons.arrow_circle_right_rounded,
                size: 1.5.w(context),
              )),
        ),
        contentPadding: EdgeInsets.all(1.25.w(context)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.w(context)),
          borderSide: BorderSide(
            color: const Color.fromARGB(151, 255, 255, 255),
            width: 0.05.w(context),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.w(context)),
          borderSide:
              const BorderSide(color: Color.fromARGB(151, 255, 255, 255)),
        ),
      ),
    );
  }
}
