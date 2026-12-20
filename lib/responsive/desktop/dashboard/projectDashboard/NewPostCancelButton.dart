import 'package:flutter/widgets.dart';
import 'package:flutter_application_1/responsive/desktop/util/responsive_shorthand.dart';
import 'package:flutter_application_1/util/ui/pillButton.dart';

import '../../../../util/imports.dart';

class NewPostCancelButton extends StatelessWidget {
  const NewPostCancelButton(
      {super.key, required this.onTap, required this.showNewPostTextbox});
  final VoidCallback onTap;
  final bool showNewPostTextbox;

  @override
  Widget build(BuildContext context) {
    return PillButton(
      onTap: onTap,
      width: 6.w(context),
      scale: 1.04,
      borderRadius: 50.w(context),
      borderColor: darkGrey,
      child: Text(
        showNewPostTextbox ? "Cancel" : "New Post",
        style: TextStyle(
          fontSize: max(12, 2.sp(context)),
          color: white,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
