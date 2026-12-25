import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/util/auth/LoginRes.dart';
import 'package:flutter_application_1/util/logger/CarbonLogger.dart';
import 'package:flutter_application_1/util/socket_io/socket_io_client.dart';
import 'package:http/browser_client.dart' as httpClient;
import '../../main.dart';

class UserProvider with ChangeNotifier {
  final client = httpClient.BrowserClient()..withCredentials = true;

  String _username = '';

  String get username => _username;

  Map _userdata = {};
  Map get userData => _userdata;

  bool _isOnline = false;
  bool get isOnline => _isOnline;

  void loadUsername(String? user) {
    if (user != null) {
      // _username = user.displayName ?? user.email?.split('@')[0] ?? '';
      notifyListeners();
    }
  }

  void setOnlineStatus(bool isOnline) {
    _isOnline = isOnline;
    notifyListeners();
  }

  void saveUserData(Map userData) {
    _userdata = userData;
    notifyListeners();
  }

  void saveUsername(username) {
    _username = username;
    notifyListeners();
  }

  void updateUsername(String newName) {
    _username = newName;
    notifyListeners();
  }

  void initUserData(LoginRes res) async {
    saveUsername(res.body["username"]);
    saveUserData(res.body);
    setOnlineStatus(true);
    print("Online Status: $isOnline");
    notifyListeners();
  }
}

@Deprecated(
    "not using firebase anymore but mobile still requires this right now")
String getCurrentUsername() {
  return 'User';
  // return auth.currentUser?.displayName ??
  //     auth.currentUser?.email?.allBefore('@') ??
  '';
}
