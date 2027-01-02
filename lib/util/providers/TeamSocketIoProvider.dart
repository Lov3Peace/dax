import 'package:flutter_application_1/util/imports.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class TeamSocketIoProvider extends ChangeNotifier {
  final IO.Socket _socket;

  TeamSocketIoProvider({IO.Socket? socket})
      : _socket = socket ?? SocketIoClient.socket;

  final Map<String, Set> _teammatesOnline = {};
  Map<String, Set> get teammatesOnline => _teammatesOnline;

  void enableTeams() {
    _socket.off("teammatesOnProject", _handleTeammatesOnProject);
    _socket.on("teammatesOnProject", _handleTeammatesOnProject);
  }

  void disableTeams() {
    _socket.off("teammatesOnProject", _handleTeammatesOnProject);
  }

  void _handleTeammatesOnProject(data) {
    final teammatesList = data[0] as List;
    if (teammatesList.isEmpty) return;

    // Can just get the first elements pid because this handler will fire
    // for every project room the user is in so the pid is the same for each teammate
    try {
      final pid = teammatesList[0]["pid"].toString();
      _teammatesOnline[pid] =
          teammatesList.map((pidUsername) => pidUsername["username"]).toSet();
      notifyListeners();
    } catch (e) {
      logger.e("Could not Parse Teammates: $e");
    }
  }
}
