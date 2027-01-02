import 'package:flutter_animation_progress_bar/flutter_animation_progress_bar.dart';
import 'package:flutter_application_1/responsive/desktop/desk_decks.dart';
import 'package:flutter_application_1/responsive/desktop/util/scaledButton.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/util/providers/ProjectProvider.dart';
import 'package:flutter_application_1/util/ui/pillButton.dart';
import 'package:flutter_application_1/util/ui/tactile_button.dart';
import 'package:provider/provider.dart';

class ProjectDashHeadingProgress extends StatefulWidget {
  const ProjectDashHeadingProgress({super.key});

  @override
  State<ProjectDashHeadingProgress> createState() =>
      _ProjectDashHeadingProgressState();
}

class _ProjectDashHeadingProgressState
    extends State<ProjectDashHeadingProgress> {
  late ProjectProvider _projectProvider;

  @override
  Widget build(BuildContext context) {
    _projectProvider = context.watch<ProjectProvider>();
    //
    // Project Title, Creators, Mission Statement, Progress Bar
    return Column(
      // spacing is being determined by the flex ratio in projectDashboard.dart
      // crossAxisAlignment: CrossAxisAlignment.start,
      // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            //
            // Project Title
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: GradientText(
                  text: _projectProvider.selectedProject?.title ?? "",
                  gradients: const [pink, red],
                  fontSize: max(36, 8.sp(context)),
                  fontWeight: FontWeight.bold,
                  // lineHeight: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            //
            // Overview Button
            PillButton(
              onTap: () {},
              width: 7.w(context),
              scale: 1.04,
              // horizontalPadding: max(10, 2.w(context)),
              borderRadius: 50.w(context),
              borderColor: darkGrey,
              child: Text(
                'Overview',
                style:
                    TextStyle(fontSize: max(12, 2.sp(context)), color: white),
              ),
            ),
          ],
        ),
        //
        // Creators
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: EdgeInsets.only(top: max(10, 2.h(context))),
            child: Text(
              "Creator: ${_projectProvider.selectedProject?.creator ?? "Unknown"}",
              style: TextStyle(
                  fontSize: max(12, 3.sp(context)),
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade400),
            ),
          ),
        ),
        //
        // Mission Statement
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  _projectProvider.selectedProject?.description ??
                      "No description found...",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: max(12, 3.sp(context)),
                      fontWeight: FontWeight.normal),
                ),
              ),
              //
              // Progress Percentage
              Expanded(
                flex: 1,
                child: TactileButton(
                  scale: 1.05,
                  child: Text(
                    "23%",
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: max(headerlowerlimit, 5.5.sp(context)),
                        fontWeight: FontWeight.w800,
                        height: 1),
                  ),
                ),
              ),
            ],
          ),
        ),
        //
        // Progress Bar (FUTURE: RIVE ANIMATION)
        Container(
          width: max(250, double.infinity),
          child: FAProgressBar(
            maxValue: 100,
            currentValue: 23,
            size: 1.w(context),
            borderRadius: BorderRadius.circular(10.w(context)),
            backgroundColor: deckBorderColor,
            animatedDuration: const Duration(milliseconds: 300),
            // border: BoxBorder.all(color: deckBorderColor),
            progressGradient:
                const LinearGradient(colors: [orangeGlow, orange, orangeGlow]),
            direction: Axis.horizontal,
          ),
        ),
        //
        // TO-DO: MILESTONES
      ],
    );
  }
}
