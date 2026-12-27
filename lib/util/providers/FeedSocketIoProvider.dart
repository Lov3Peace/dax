import 'package:flutter_application_1/responsive/desktop/dashboard/projectDashboard/ProjectFeedPost.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/util/logger/CarbonLogger.dart';
import 'package:intl/intl.dart';

class FeedSocketIoProvider extends ChangeNotifier {
  Map<String, List> projectFeeds = {};
  bool showNewPostTextBox = false;

//
// Join Room for Project
  void joinProjectRoom(pid) {
    SocketIoClient.socket.emit("joinProjectRoom", pid);
    SocketIoClient.socket.on("roomJoined", (_) {
      logger.i("Feed Room Joined Successfully");
    });
  }

// Named Handler for the Socket Event
  void _createFeed(res) {
    List feed = res[0];
    if (feed.isNotEmpty) {
      final pid = feed.first?["pid"].toString() ?? "0";
      feed = feed
          .map((post) => ProjectFeedPost(
              username: post["username"],
              content: post["content"]["text"],
              timestamp: post["display_timestamp"]))
          .toList();
      // print("Feed After Map: $feed");
      projectFeeds[pid] = feed;
      // print("projectFeeds: $projectFeeds");

      // logger.e("Feed Response Received: $feed");
    }
    notifyListeners();
  }

// Named Handler for the Socket Event
  void _updateFeed(update) {
    logger.i("Feed Update Received: $update");
    final post = update[0];
    final pid = post["pid"].toString();
    final newPost = ProjectFeedPost(
      username: post["username"],
      timestamp: DateFormat('MMMM, dd h:mm a').format(
        DateTime.parse(post["timestamp"].toString()).toLocal(),
      ),
      content: post["content"]["text"],
    );
    projectFeeds.update(pid, (oldFeed) => [newPost, ...oldFeed],
        ifAbsent: () => [newPost]);
    notifyListeners();
  }

  void enableFeed() {
    logger.i("Feed Socket Enabled");
    logger.i("Socket ID: ${SocketIoClient.socket.id}");
    SocketIoClient.socket.off("feedResponse", _createFeed);
    SocketIoClient.socket.off("feedUpdate", _updateFeed);
    SocketIoClient.socket.on("feedResponse", _createFeed);
    SocketIoClient.socket.on("feedUpdate", _updateFeed);
  }

  // Show/Hide the New Post Text Box
  void toggleNewPostTextBox() {
    showNewPostTextBox = !showNewPostTextBox;
    notifyListeners();
  }

  // Used on StatefulWidget Disposal
  void disableFeed() {
    SocketIoClient.socket.off("feedResponse", _createFeed);
    SocketIoClient.socket.off("feedUpdate", _updateFeed);
    SocketIoClient.socket.off("roomJoined");
    logger.i("Feed Socket Disabled");
  }
}
