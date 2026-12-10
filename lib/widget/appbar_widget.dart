import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/utility/text_style.dart';

class AppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final List<Widget>? actions;
  const AppBarWidget({super.key, this.title, this.actions});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Remix.close_line)),
      title: Text(title ?? '', style: bodyBold(fontSize: 16)),
      actions: actions ?? [],
    );
  }
}
