import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/widget/widget.dart';

import '../../utility/utility.dart';

class ErrorPage extends StatelessWidget {
  const ErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Image(image: AssetImage('assets/images/404.png'), width: 250),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SolidButtonWidget(
                onTap: () => context.go(Url.home),
                child: Text(tr('home').toTitleCase(), style: body(color: white)),
              )
            ],
          )
        ],
      ),
    );
  }
}
