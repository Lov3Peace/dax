import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/util/providers/TeamSocketIoProvider.dart';
import 'package:flutter_application_1/util/providers/ProjectProvider.dart';
import 'package:flutter_application_1/util/ui/CarbonCircleAvatar.dart';
import 'package:provider/provider.dart';
import 'package:readmore/readmore.dart';

class ProjectFeedPost extends StatefulWidget {
  const ProjectFeedPost(
      {super.key,
      required this.username,
      required this.content,
      required this.timestamp});

  final String username;
  final String content;
  final String timestamp;

  @override
  State<ProjectFeedPost> createState() => _ProjectFeedPostState();
}

class _ProjectFeedPostState extends State<ProjectFeedPost> {
  @override
  Widget build(BuildContext context) {
    final teamSocketIoProvider = context.watch<TeamSocketIoProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final pid = projectProvider.selectedProject?.id;
    final teammatesOnline = teamSocketIoProvider.teammatesOnline;
    bool userIsOnline =
        teammatesOnline[pid]?.contains(widget.username) ?? false;
    print("ProjectFeedPost => Teammates Online: $teammatesOnline");
    return Column(
      // crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //
        // Profile Icon, Username, Timestamp
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            //
            // Username
            Row(
              children: [
                Padding(
                  padding: EdgeInsets.only(right: max(10, 1.w(context))),
                  child: CarbonCircleAvatar(
                      username: widget.username,
                      statusColor: userIsOnline ? green : red,
                      width: max(40, 2.5.w(context))),
                ),
                Text(
                  widget.username,
                  style: TextStyle(
                      color: grey,
                      fontSize: max(16, 3.sp(context)),
                      fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(width: max(10, 1.w(context))),
                //
                // Timestamp
                Text(
                  widget.timestamp,
                  style:
                      TextStyle(color: grey, fontSize: max(14, 3.sp(context))),
                ),
              ],
            ),
          ],
        ),
        //
        // Content
        Row(
          children: [
            // Profile Icon Width + SizedBox Width (values above)
            SizedBox(width: max(50, 3.5.w(context))),
            Expanded(
              //
              // Content
              child: ReadMoreText(
                widget.content,
                trimLines: 3,
                trimMode: TrimMode.Line,
                trimCollapsedText: " Read More",
                trimExpandedText: "   Show Less",
                moreStyle:
                    TextStyle(fontSize: max(14, 3.sp(context)), color: grey),
                lessStyle:
                    TextStyle(fontSize: max(14, 3.sp(context)), color: grey),
                style: TextStyle(fontSize: max(14, 3.sp(context))),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
