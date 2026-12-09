import 'dart:convert';

import 'package:flutter/material.dart';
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

  List<String> _userPids = [];
  List get userPids => _userPids;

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

  void setUserPids(pids) {
    _userPids = pids;
    notifyListeners();
  }

  Future fetchUserPids(username) async {
    final userPidsEndpoint =
        Uri.parse("$hostname/api/userPids?username=$username");
    try {
      final res = await client.get(userPidsEndpoint);
      final body = jsonDecode(res.body);
      final pids = body.pids;
      setUserPids(pids); // this notifies listeners
    } catch (e) {
      logger.e("Unable to Fetch User PIDs from API: $e");
    }
  }

  void initUserData(res) {
    saveUsername(res.body["username"]);
    saveUserData(res.body);
    setOnlineStatus(true);
    fetchUserPids(_username);
    if (userPids.isNotEmpty) {
      for (final pid in userPids) {
        SocketIoClient.socket.emit("joinProjectRoom", pid);
        SocketIoClient.socket.emit("getProjectFeed", pid);
      }
    }
    print("Online Status: $isOnline");
    notifyListeners();
  }
}

String getCurrentUsername() {
  return 'User';
  // return auth.currentUser?.displayName ??
  //     auth.currentUser?.email?.allBefore('@') ??
  '';
}
