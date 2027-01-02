import 'package:flutter/widgets.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/util/providers/TeamSocketIoProvider.dart';
import 'package:flutter_application_1/util/providers/ProjectProvider.dart';
import 'package:flutter_application_1/util/ui/CarbonCircleAvatar.dart';
import 'package:provider/provider.dart';

class TeamWidget extends StatefulWidget {
  const TeamWidget({super.key});

  @override
  State<TeamWidget> createState() => _TeamWidgetState();
}

class _TeamWidgetState extends State<TeamWidget> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teamProvider = context.watch<TeamSocketIoProvider>();
    final projectProvider = context.watch<ProjectProvider>();
    final pid = projectProvider.selectedProject?.id.toString();
    final teammatesSet =
        projectProvider.selectedProject?.teammates.toSet() ?? <dynamic>{};
    final teammatesOnline = teamProvider.teammatesOnline[pid];
    return Padding(
      padding: EdgeInsets.fromLTRB(
          max(5, 0.25.w(context)), 0, 0, max(5, 0.25.w(context))),
      child: BlurryContainer(
        color: tran,
        padding: EdgeInsets.all(0.85.w(context)),
        constraints: const BoxConstraints(minWidth: 250, minHeight: 150),
        borderRadius: max(20, 1.25.w(context)),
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
            Expanded(
              child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount:
                      projectProvider.selectedProject?.teammates.length ?? 0,
                  itemBuilder: (context, index) {
                    print("TeamWidget => Teammates Online: $teammatesOnline");
                    final teammate = teammatesSet.elementAt(index);
                    bool userOnline =
                        teammatesOnline?.contains(teammate) ?? false;
                    return Padding(
                      padding: EdgeInsets.only(right: max(5, 0.25.w(context))),
                      child: Column(
                        children: [
                          CarbonCircleAvatar(
                            width: max(45, 2.55.w(context)),
                            statusColor: userOnline ? green : red,
                            username: teammate,
                          ),
                        ],
                      ),
                    );
                  }),
            )
          ],
        ),
      ),
    );
  }
}
