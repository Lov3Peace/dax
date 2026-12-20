import "package:flutter/services.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:flutter_application_1/responsive/desktop/dashboard/projectDashboard/NewPostCancelButton.dart";
import "package:flutter_application_1/responsive/desktop/desk_decks.dart";
import "package:flutter_application_1/responsive/desktop/util/stagger_load.dart";
import "package:flutter_application_1/util/imports.dart";
import "package:flutter_application_1/util/logger/CarbonLogger.dart";
import "package:flutter_application_1/util/providers/FeedSocketIoProvider.dart";
import "package:flutter_application_1/util/providers/projectProvider.dart";
import "package:flutter_application_1/util/providers/userProvider.dart";
import "package:flutter_application_1/util/socket_io/socket_io_client.dart";
import "package:flutter_application_1/util/ui/pillButton.dart";
import "package:ionicons/ionicons.dart";
import "package:provider/provider.dart";

// NOTE: Controllers and FocusNodes are now created in the State object

class ProjectDashFeed extends StatefulWidget {
  const ProjectDashFeed({super.key});

  @override
  State<ProjectDashFeed> createState() => _ProjectDashFeedState();
}

class _ProjectDashFeedState extends State<ProjectDashFeed> {
  // Controllers / FocusNodes – created once per dashboard instance
  late final TextEditingController _projectFeedPostController;
  late final FocusNode _textFieldFocusNode;
  late final FocusNode _keyboardListenerFocusNode;
  bool showNewPostTextbox = false;

  @override
  void initState() {
    super.initState();
    _projectFeedPostController = TextEditingController();
    _textFieldFocusNode = FocusNode();
    _keyboardListenerFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _projectFeedPostController.dispose();
    _textFieldFocusNode.dispose();
    _keyboardListenerFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when the feed or selected project changes
    final feedSocketIoProvider = context.watch<FeedSocketIoProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final pid = projectProvider.selectedProject?.id ?? "0";
    final feed = feedSocketIoProvider.projectFeeds[pid] ?? const [];

    return BlurryContainer(
      // constraints: BoxConstraints(minWidth: 100, minHeight: 100),
      padding: EdgeInsets.all(max(5, 0.85.w(context))),
      borderRadius: max(20, 1.25.w(context)),
      color: tran,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Feed",
                style: TextStyle(
                  fontSize: max(16, 4.25.sp(context)),
                  fontWeight: FontWeight.bold,
                  color: grey,
                ),
              ),
              if (feed.isNotEmpty || showNewPostTextbox)
                NewPostCancelButton(
                  onTap: () {
                    // feedSocketIoProvider.toggleNewPostTextBox();
                    setState(() {
                      showNewPostTextbox = !showNewPostTextbox;
                    });
                    _projectFeedPostController.clear();
                    _textFieldFocusNode.requestFocus();
                  },
                  showNewPostTextbox: showNewPostTextbox,
                )
            ],
          ),
          SizedBox(
            height: max(5, 0.5.w(context)),
          ),
          NewProjectFeedPostTextfield(
              controller: _projectFeedPostController,
              textFocusNode: _textFieldFocusNode,
              keyboardFocusNode: _keyboardListenerFocusNode,
              showNewPostTextBox: showNewPostTextbox,
              close: () {
                setState(() {
                  showNewPostTextbox = !showNewPostTextbox;
                });
                _projectFeedPostController.clear();
              }),
          Expanded(
            child: StaggerLoad(
                duration: 300,
                widgets: feed.isNotEmpty
                    ? feed
                    : [
                        Visibility(
                          visible: !showNewPostTextbox,
                          child: Center(
                            child: Column(
                              children: [
                                Text(
                                  "🚀",
                                  style: TextStyle(
                                      fontSize: max(10, 2.w(context))),
                                ),
                                Text(
                                  "Be the first one to post!",
                                  style: TextStyle(
                                      fontSize: max(
                                          subheaderlowerlimit, 3.sp(context))),
                                ),
                                SizedBox(height: max(10, 1.h(context))),
                                NewPostCancelButton(
                                  onTap: () {
                                    // feedSocketIoProvider.toggleNewPostTextBox();
                                    setState(() {
                                      showNewPostTextbox = !showNewPostTextbox;
                                    });
                                    _projectFeedPostController.clear();
                                    _textFieldFocusNode.requestFocus();
                                  },
                                  showNewPostTextbox: showNewPostTextbox,
                                )
                              ],
                            ),
                          ),
                        )
                      ],
                scrollDirection: Axis.vertical,
                delay: 50),
          ),
        ],
      ),
    );
  }
}

class NewProjectFeedPostTextfield extends StatefulWidget {
  const NewProjectFeedPostTextfield({
    super.key,
    required this.controller,
    required this.textFocusNode,
    required this.keyboardFocusNode,
    required this.showNewPostTextBox,
    required this.close,
  });

  final TextEditingController controller;
  final FocusNode textFocusNode;
  final FocusNode keyboardFocusNode;
  final bool showNewPostTextBox;
  final Function close;

  @override
  State<NewProjectFeedPostTextfield> createState() =>
      _NewProjectFeedPostTextfieldState();
}

class _NewProjectFeedPostTextfieldState
    extends State<NewProjectFeedPostTextfield> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Visibility(
        visible: widget.showNewPostTextBox,
        child: Column(
          children: [
            SizedBox(height: max(5, 0.5.w(context))),
            Focus(
              focusNode: widget.keyboardFocusNode,
              onKeyEvent: (node, event) {
                // only submit on enter if SHIFT is not held down and the
                // content is not empty
                if (event is KeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.enter &&
                    !HardwareKeyboard.instance.isShiftPressed &&
                    widget.controller.text.trim().isNotEmpty) {
                  // Enable Loading Icon on Post Button
                  setState(() {
                    isLoading = true;
                  });
                  // Submit Post
                  post();
                  // Handle the Key Press Which Stops Propagation and Prevents Adding a Newline
                  return KeyEventResult.handled;
                }
                // Ignore the Key Press If the Condition is Not Met
                return KeyEventResult.ignored;
              },
              child: TextField(
                focusNode: widget.textFocusNode,
                autofocus: true,
                maxLines: 3,
                minLines: 1,
                cursorColor: red,
                style: TextStyle(fontSize: 3.sp(context)),
                controller: widget.controller,
                decoration: InputDecoration(
                  contentPadding:
                      EdgeInsetsGeometry.all(max(15, 0.75.w(context))),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1.5.w(context)),
                    borderSide: BorderSide(
                      color: deckBorderColor,
                      width: 0.05.w(context),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(1.w(context)),
                    borderSide: const BorderSide(color: white),
                  ),
                ),
              ),
            ),
            SizedBox(height: max(5, 1.w(context))),
            Align(
              alignment: Alignment.bottomRight,
              child: PillButton(
                  onTap: () {
                    // Post If Textfield is Not Empty
                    if (widget.controller.text.trim() != "") {
                      // Enable Loading Icon on Post Button
                      setState(() {
                        isLoading = true;
                      });
                      // Send Post
                      post();
                    }
                  },
                  width: 6.w(context),
                  isLoading: isLoading,
                  scale: 1.04,
                  // width: max(75, 5.w(context)),
                  // height: max(30, 2.w(context)),
                  // horizontalPadding: 1.5.w(context),
                  color1: pink,
                  color2: red,
                  borderRadius: 50.w(context),
                  borderColor: tran,
                  child: Text(
                    "Post",
                    style: TextStyle(
                      fontSize: max(12, 2.sp(context)),
                      color: white,
                    ),
                  )),
            ),
          ],
        ).animate().fadeIn(duration: Duration(milliseconds: 300)));
  }

  void post() {
    final selectedProject = context.read<ProjectProvider>().selectedProject;
    if (selectedProject == null) return;

    final username = context.read<UserProvider>().username;

    logger.i("Emitting createProjectFeedPost...");
    SocketIoClient.socket.timeout(5000).emitWithAck("createProjectFeedPost", {
      "pid": selectedProject.id,
      "username": username,
      "content": {"text": widget.controller.text},
      "event_type": 1
    }, ack: (err) {
      // The user may have left this screen while the request was in flight
      if (!mounted) return;

      if (err != null) {
        logger.e(err);
        showDialog(
            barrierLabel: "errorPosting",
            barrierDismissible: true,
            context: context,
            builder: (context) {
              return Center(
                child: BlurryContainer(
                    height: 5.w(context),
                    width: 25.w(context),
                    padding: EdgeInsets.all(1.w(context)),
                    child: Center(
                        child: Row(
                      children: [
                        const Icon(
                          Icons.error,
                          color: red,
                        ),
                        SizedBox(
                          width: 1.w(context),
                        ),
                        const Text(
                            "Unable to Submit Post. Server Might be Down"),
                      ],
                    ))),
              );
            });
      }
      setState(() {
        isLoading = false;
      });
      widget.close();
      // Hide Textfield After
    });
  }
}
