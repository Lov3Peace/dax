import 'package:flutter_application_1/responsive/desktop/dashboard/projectDashboard/ProjectFeedPost.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/util/logger/CarbonLogger.dart';
import 'package:intl/intl.dart';

class FeedSocketIoProvider extends ChangeNotifier {
  Map<String, List> projectFeeds = {};
  Map<String, Widget> projectPost = {}; // {PID : Feed[]}
  bool showNewPostTextBox = false;

//
// Join Room for Project
  void joinProjectRoom(pid) {
    SocketIoClient.socket.emit("joinProjectRoom", pid);
    SocketIoClient.socket.on("roomJoined", (_) {
      logger.i("Feed Room Joined Successfully");
    });
  }

  void enableFeed() {
    logger.i("Feed Socket Enabled");
    logger.i("Socket ID: ${SocketIoClient.socket.id}");
    //
    // Register Listener for Getting the Feed from Server
    SocketIoClient.socket.on("feedResponse", (res) {
      // print("Incoming feed.rows: $res");
      List feed = res[0];
      if (feed.isNotEmpty) {
        final pid = feed.first?["pid"];
        feed = feed
            .map((post) => ProjectFeedPost(
                username: post["username"],
                content: post["content"]["text"],
                timestamp: post["timestamp"]))
            .toList();
        print("Feed After Map: $feed");
        projectFeeds.addAll({pid: feed});
        print("projectFeeds: $projectFeeds");

        // logger.e("Feed Response Received: $feed");
        print("Project Feeds: $projectFeeds");
      }
      notifyListeners();
    });
    //
    // Register Listener for Getting a New Project Feed Post from Server (after someone posted)
    SocketIoClient.socket.on("feedUpdate", (update) {
      logger.i("Feed Update Received: $update");
      final post = update[0];
      final pid = post["pid"];
      // Map<String, List<ProjectFeedPost>>projectFeeds
      // projectFeeds[pid].add(update);
      projectFeeds["$pid"]?.add(ProjectFeedPost(
        username: post["username"],
        timestamp: DateFormat('MMMM, dd h:mm a').format(
          DateTime.parse(post["timestamp"].toString()).toLocal(),
        ),
        content: post["content"]["text"],
      ));
      // projectFeeds.reversed;
      notifyListeners();
    });
  }

  // Show/Hide the New Post Text Box
  void toggleNewPostTextBox() {
    showNewPostTextBox = !showNewPostTextBox;
    notifyListeners();
  }

  // Used on StatefulWidget Disposal
  void disableFeed() {
    SocketIoClient.socket.off("feedResponse");
    SocketIoClient.socket.off("feedUpdate");
    SocketIoClient.socket.off("roomJoined");
    logger.i("Feed Socket Disabled");
  }
}
