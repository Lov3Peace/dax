import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_application_1/responsive/desktop/desk_decks.dart';
import 'package:flutter_application_1/util/imports.dart';
import 'package:flutter_application_1/util/providers/projectProvider.dart';
import 'package:provider/provider.dart';

class ProjectsDropdown extends StatelessWidget {
  const ProjectsDropdown(
      {super.key, required this.buttonPadding, this.height, this.buttonColor});

  final double buttonPadding;
  final double? height;
  final Color? buttonColor;

  @override
  Widget build(BuildContext context) {
    final projectProvider = context.watch<ProjectProvider>();
    final projectDropDownList = projectProvider.projectsDataList
        .map((project) => DropdownMenuItem(
              value: project.id,
              child: Text(project.title),
            ))
        .toList();
    return DropdownButton2(
      items: projectDropDownList,
      value: projectProvider.selectedProject?.id ?? "*No Project Found*",
      onChanged: (selectedValue) {
        projectProvider.setSelectedProject(selectedValue.toString());
      },
      underline: const SizedBox(),
      iconStyleData: IconStyleData(iconSize: max(20, 1.5.w(context))),
      style: TextStyle(fontSize: 3.sp(context), color: white),
      buttonStyleData: ButtonStyleData(
          padding: EdgeInsetsDirectional.all(buttonPadding),
          decoration: BoxDecoration(
              color: buttonColor ?? tran,
              borderRadius: BorderRadius.circular(50.w(context)),
              border: Border.all(color: deckBorderColor))),
      menuItemStyleData: MenuItemStyleData(
        height: height ?? 50,
      ),
      dropdownStyleData: DropdownStyleData(
          scrollPadding:
              EdgeInsetsGeometry.symmetric(vertical: max(10, 0.75.h(context))),
          padding: EdgeInsetsGeometry.symmetric(
              vertical: max(10, 0.75.h(context)), horizontal: 10),
          maxHeight: 30.h(context),
          decoration: BoxDecoration(
            color: deckBackgroundColor.withAlpha(255),
            borderRadius: BorderRadius.all(Radius.circular(1.w(context))),
            border: Border.all(
              color: deckBorderColor,
            ),
          )),
    );
  }
}
