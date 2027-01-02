import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/util/auth/LoginRes.dart';
import 'package:flutter_application_1/util/logger/CarbonLogger.dart';
import 'package:flutter_application_1/util/providers/ProjectDataInterface.dart';
import 'package:flutter_application_1/util/socket_io/socket_io_client.dart';
import 'package:http/browser_client.dart' as httpClient;

class ProjectProvider with ChangeNotifier {
  List _teammates = [];
  List _rolesNeeded = [];
  List _images = [];
  List<String> _userPids = [];
  List get userPids => _userPids;
  final client = httpClient.BrowserClient()..withCredentials = true;
  List<ProjectData> _projectsDataList = [];
  List get projectsDataList => _projectsDataList;
  List _projectTitles = [];
  List get projectTitles => _projectTitles;
  ProjectData? _selectedProject;
  ProjectData? get selectedProject => _selectedProject;

  List get teammates => _teammates;
  void saveTeammates(teammates) {
    _teammates = teammates;
    notifyListeners();
  }

  List get rolesNeeded => _rolesNeeded;
  void saveRolesNeeded(rolesNeeded) {
    _rolesNeeded = rolesNeeded;
    notifyListeners();
  }

  List get images => _images;
  void saveImages(images) {
    _images = images;
    notifyListeners();
  }

  void clearData() {
    _teammates.clear();
    _rolesNeeded.clear();
    _images.clear();
    notifyListeners();
    // print("Project Data Cleared! Teammates: $_teammates");
  }

  void setUserPids(List<String> pids) {
    _userPids = pids;
    notifyListeners();
  }

// Get PIDs Based on Username
  Future fetchUserPids(username) async {
    final userPidsEndpoint =
        Uri.parse("$hostname/api/userPids?username=$username");
    try {
      final res = await client.get(userPidsEndpoint);
      final body = jsonDecode(res.body);
      // logger.i("fetchUserPids BODY: $body");
      final pids = List<String>.from(body["pids"]);
      setUserPids(pids); // this notifies listeners
    } catch (e) {
      logger.e("Unable to Fetch User PIDs from API: $e");
    }
    notifyListeners();
  }

// Get Project Data by PIDs
  Future fetchProjectData(List<String> pids) async {
    final projectDataEndpoint = Uri.parse("$hostname/api/projectDataByPids");
    try {
      final res = await client.post(projectDataEndpoint,
          headers: {"content-type": "application/json"},
          body: jsonEncode({"pids": _userPids}));
      final body = jsonDecode(res.body);
      final bodyRes = body["res"] as List;
      logger.w("fetchProjectData BodyRes: $bodyRes");
      _projectsDataList = ProjectData.parseAll(bodyRes);
      setSelectedProject(_userPids.first);
    } catch (e) {
      logger.e("Unable to Fetch Project Data by PIDs: $e");
    }
    notifyListeners();
  }

  void setSelectedProject(String pid) {
    _selectedProject =
        _projectsDataList.firstWhere((project) => project.id == pid);
    notifyListeners();
  }

// Initialize Project Data After Login and Connect Sockets
  void initProjectData(username) async {
    await fetchUserPids(username);

    if (_userPids.isNotEmpty) {
      await fetchProjectData(_userPids);
      for (final pid in _userPids) {
        SocketIoClient.socket.emit("joinProjectRoom", [pid, username]);
        SocketIoClient.socket.emit("getProjectFeed", pid);
        SocketIoClient.socket.emit("getProjectTeammates", pid);
      }
    }
    notifyListeners();
  }
}
