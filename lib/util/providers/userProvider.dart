import 'package:flutter/material.dart';

class UserProvider with ChangeNotifier {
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
}

String getCurrentUsername() {
  return 'User';
  // return auth.currentUser?.displayName ??
  //     auth.currentUser?.email?.allBefore('@') ??
  '';
}
