import 'dart:convert';
import 'dart:math' as math;

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_animation_progress_bar/flutter_animation_progress_bar.dart';
import 'package:flutter_application_1/responsive/desktop/dashboard/projectDashboard/projectDashFeed.dart';
import 'package:flutter_application_1/responsive/desktop/desk_decks.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/util/providers/FeedSocketIoProvider.dart';
import 'package:flutter_application_1/util/providers/projectProvider.dart';
import 'package:flutter_application_1/util/providers/userProvider.dart';
import 'package:flutter_application_1/util/ui/ShimmerButton.dart';
import 'package:flutter_application_1/util/ui/gradient_label.dart';
import 'package:flutter_application_1/util/ui/pillButton.dart';
import 'package:flutter_application_1/util/ui/tactile_button.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:provider/provider.dart';

class MyProjectsMiniDashDeck extends StatefulWidget {
  MyProjectsMiniDashDeck({super.key, this.height = 0, this.width = 0});
  final double height;
  final double width;

  @override
  State<MyProjectsMiniDashDeck> createState() => _MyProjectsMiniDashDeckState();
}

class _MyProjectsMiniDashDeckState extends State<MyProjectsMiniDashDeck> {
  late ProjectProvider _projectProvider;
  late FeedSocketIoProvider _feedSocketIoProvider;
  List<DropdownMenuItem> _projectDropDownList = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _projectProvider = context.read<ProjectProvider>();
    _feedSocketIoProvider = context.read<FeedSocketIoProvider>();
  }

  @override
  Widget build(BuildContext context) {
    _projectProvider = context.watch<ProjectProvider>();
    _projectDropDownList = _projectProvider.projectsDataList
        .map((project) => DropdownMenuItem(
              value: project.id,
              child: Text(project.title),
            ))
        .toList();
    if (_projectProvider.userPids.isEmpty) {
      return BlurryContainer(
          height: widget.height,
          width: widget.width,
          constraints: BoxConstraints(minWidth: 1000, minHeight: 450),
          padding: EdgeInsets.all(max(20, 1.w(context))),
          borderRadius: 1.5.w(context),
          color: deckBackgroundColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //
              // My Project Heading, Open Button, More Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "My Projects",
                    style: TextStyle(
                        fontSize: max(headerlowerlimit, 4.sp(context)),
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Divider(
                endIndent: math.max(550, 50.w(context)),
                color: const Color.fromRGBO(150, 150, 150, 0.50),
                height: 10,
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "You Aren't a Part of Any Projects Yet",
                        style: TextStyle(fontSize: max(16, 4.sp(context))),
                      ),
                      SizedBox(height: max(20, 3.h(context))),
                      PillButton(
                          text: "Explore",
                          onTap: () => context.push('/projects'),
                          color1: red,
                          color2: pink,
                          width: 7.w(context),
                          height: max(25, 3.w(context)),
                          borderRadius: 50.w(context))
                    ],
                  ),
                ),
              ),
            ],
          ));
    }
    print("User PIDS: ${_projectProvider.userPids}");
    return Hero(
      tag: "projectDash",
      child: BlurryContainer(
        height: widget.height,
        width: widget.width,
        constraints: BoxConstraints(minWidth: 1000, minHeight: 450),
        padding: EdgeInsets.all(max(20, 1.w(context))),
        borderRadius: 1.5.w(context),
        color: deckBackgroundColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //
            // My Project Heading, Dropdown, Open Button, More Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "My Projects",
                  style: TextStyle(
                      fontSize: max(headerlowerlimit, 4.sp(context)),
                      fontWeight: FontWeight.bold),
                ),
                Row(
                  spacing: max(10, 1.w(context)),
                  children: [
                    DropdownButton2(
                      items: _projectDropDownList,
                      value: _projectProvider.selectedProject?.id ??
                          "*No Title Found*",
                      onChanged: (selectedValue) {
                        _projectProvider.setSelectedProject(selectedValue);
                      },
                      underline: SizedBox(),
                      style: TextStyle(fontSize: 3.sp(context), color: white),
                      buttonStyleData: ButtonStyleData(
                          padding: EdgeInsetsDirectional.all(0.5.w(context)),
                          decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(1.5.w(context)),
                              border: Border.all(color: deckBorderColor))),
                      menuItemStyleData: MenuItemStyleData(
                        height: 3.5.h(context),
                      ),
                      dropdownStyleData: DropdownStyleData(
                          padding: EdgeInsetsGeometry.symmetric(
                              vertical: max(20, 1.5.h(context))),
                          maxHeight: 15.h(context),
                          decoration: BoxDecoration(
                            color: deckBackgroundColor.withAlpha(200),
                            borderRadius:
                                BorderRadius.all(Radius.circular(1.w(context))),
                            border: Border.all(
                              color: deckBorderColor,
                            ),
                          )),
                    ),
                    TactileButton(
                        onTap: () {
                          context.push("/projectDashboard");
                        },
                        scale: 1.04,
                        child: GradientContainer(
                          height: max(25, 2.w(context)),
                          width: max(100, 7.w(context)),
                          text: 'Open',
                          textSize: max(12, 2.5.sp(context)),
                          gradient1: pink,
                          gradient2: red,
                          neonGlow: tran,
                          borderColor: tran,
                          borderRadius: 50.w(context),
                        )),
                    const TactileButton(
                      scale: 1.05,
                      child: Icon(Ionicons.ellipsis_horizontal),
                    )
                  ],
                ),
              ],
            ),
            Divider(
              endIndent: max(550, 50.w(context)),
              color: const Color.fromRGBO(150, 150, 150, 0.50),
              height: 10,
            ),
            //
            // Project Title, Progress Bar, Spacer
            Padding(
              padding: EdgeInsets.only(bottom: max(10, 1.5.w(context))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: GradientText(
                        text: _projectProvider.selectedProject?.title ??
                            "No Project Found",
                        // text: "Carbon",
                        gradients: const [pink, red],
                        fontSize: max(headerlowerlimit, 5.sp(context)),
                        fontWeight: FontWeight.bold,
                        lineHeight: 1.5,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          TactileButton(
                            scale: 1.05,
                            child: Text(
                              "23%",
                              style: TextStyle(
                                  fontSize: 5.sp(context),
                                  fontWeight: FontWeight.bold,
                                  height: 1.5),
                            ),
                          ),
                          Container(
                            width: max(250, 20.w(context)),
                            child: FAProgressBar(
                              maxValue: 100,
                              currentValue: 23,
                              size: 23,
                              borderRadius:
                                  BorderRadius.circular(10.w(context)),
                              backgroundColor: deckBorderColor,
                              animatedDuration:
                                  const Duration(milliseconds: 300),
                              // border: BoxBorder.all(color: deckBorderColor),
                              progressGradient: const LinearGradient(
                                  colors: [orangeGlow, orange, orangeGlow]),
                              direction: Axis.horizontal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Spacer(),
                ],
              ),
            ),
            //
            // Feed, Team, Current Workload
            Expanded(
              child: Row(
                children: [
                  //
                  // Feed
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: max(5, 0.25.w(context))),
                      child: const ProjectDashFeed(),
                    ),
                  ),
                  //
                  // Team
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                                max(5, 0.25.w(context)),
                                0,
                                0,
                                max(5, 0.25.w(context))),
                            child: BlurryContainer(
                              color: tran,
                              padding: EdgeInsets.all(1.w(context)),
                              constraints: const BoxConstraints(
                                  minWidth: 250, minHeight: 150),
                              borderRadius: max(20, 1.5.w(context)),
                              child: Column(
                                children: [
                                  Align(
                                    alignment: Alignment.topLeft,
                                    child: Text("Team",
                                        style: TextStyle(
                                          fontSize: max(20, 3.5.sp(context)),
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey,
                                        )),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        //
                        // Current Workload
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              max(5, 0.25.w(context)),
                              max(5, 0.25.w(context)),
                              0,
                              0,
                            ),
                            child: BlurryContainer(
                              color: tran,
                              padding: EdgeInsets.all(1.w(context)),
                              constraints: const BoxConstraints(
                                  minWidth: 250, minHeight: 150),
                              borderRadius: max(20, 1.5.w(context)),
                              child: Column(
                                children: [
                                  Align(
                                    alignment: Alignment.topLeft,
                                    child: Text("Current Workload",
                                        style: TextStyle(
                                            fontSize: max(20, 3.5.sp(context)),
                                            fontWeight: FontWeight.bold,
                                            color: Colors.grey)),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
