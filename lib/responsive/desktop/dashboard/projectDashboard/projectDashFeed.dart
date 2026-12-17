import "package:flutter/services.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:flutter_application_1/responsive/desktop/desk_decks.dart";
import "package:flutter_application_1/util/imports.dart";
import "package:flutter_application_1/util/logger/CarbonLogger.dart";
import "package:flutter_application_1/util/providers/FeedSocketIoProvider.dart";
import "package:flutter_application_1/util/providers/projectProvider.dart";
import "package:flutter_application_1/util/providers/userProvider.dart";
import "package:flutter_application_1/util/socket_io/socket_io_client.dart";
import "package:flutter_application_1/util/ui/pillButton.dart";
import "package:provider/provider.dart";

class ProjectDashFeed extends StatefulWidget {
  const ProjectDashFeed({super.key});

  @override
  State<ProjectDashFeed> createState() => _ProjectDashFeedState();
}

class _ProjectDashFeedState extends State<ProjectDashFeed> {
  // Shared with the New Post text field below
  final TextEditingController _projectFeedPostController =
      TextEditingController();
  final FocusNode _textFieldFocusNode = FocusNode();
  final FocusNode _keyboardListenerFocusNode = FocusNode();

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
    final feedProvider = context.watch<FeedSocketIoProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final pid = projectProvider.selectedProject?.id ?? "0";
    final feed = feedProvider.projectFeeds[pid] ?? const [];

    return BlurryContainer(
      // constraints: BoxConstraints(minWidth: 100, minHeight: 100),
      padding: EdgeInsets.all(max(5, 1.w(context))),
      color: tran,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Feed",
                style: TextStyle(
                  fontSize: max(16, 4.sp(context)),
                  fontWeight: FontWeight.bold,
                  color: grey,
                ),
              ),
              PillButton(
                onTap: () {
                  context.read<FeedSocketIoProvider>().toggleNewPostTextBox();
                  _textFieldFocusNode.requestFocus();
                  _projectFeedPostController.clear();
                },
                width: 8.w(context),
                scale: 1.04,
                horizontalPadding: max(10, 2.w(context)),
                borderRadius: 10.w(context),
                borderColor: darkGrey,
                child: Text(
                  feedProvider.showNewPostTextBox ? "Cancel" : "New Post",
                  style: TextStyle(
                    fontSize: max(12, 2.sp(context)),
                    color: white,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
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
          ),
          Expanded(
            child: ListView.builder(
              itemCount: feed.length,
              itemBuilder: (context, index) => feed[index] as Widget,
            ),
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
  });

  final TextEditingController controller;
  final FocusNode textFocusNode;
  final FocusNode keyboardFocusNode;

  @override
  State<NewProjectFeedPostTextfield> createState() =>
      _NewProjectFeedPostTextfieldState();
}

class _NewProjectFeedPostTextfieldState
    extends State<NewProjectFeedPostTextfield> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final feedProvider = context.watch<FeedSocketIoProvider>();
    return Visibility(
        visible: feedProvider.showNewPostTextBox,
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
                    if (widget.controller.text != "") {
                      // Enable Loading Icon on Post Button
                      setState(() {
                        isLoading = true;
                      });
                      // Send Post
                      post();
                    }
                  },
                  width: 7.w(context),
                  isLoading: isLoading,
                  scale: 1.03,
                  // width: max(75, 5.w(context)),
                  // height: max(30, 2.w(context)),
                  horizontalPadding: 1.5.w(context),
                  color1: pink,
                  color2: red,
                  borderRadius: 20.w(context),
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
    final feedProvider = context.read<FeedSocketIoProvider>();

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
      // Hide Textfield After
      feedProvider.toggleNewPostTextBox();
    });
  }
}
