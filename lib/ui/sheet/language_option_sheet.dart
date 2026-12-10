import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/language/language.dart';
import 'package:teraschool/utility/utility.dart';

class LanguageOptionSheet extends StatelessWidget {
  const LanguageOptionSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(top: 200),
        child: Column(
          children: Language.languageList().map((locale) {
            return ListTile(
              onTap: () async {
                await context.setLocale(Locale(locale.languageCode));
                if (context.mounted) Navigator.pop(context);
              },
              contentPadding: const EdgeInsets.all(0),
              leading: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(width: .5, color: Colors.grey.shade400),
                ),
                child: Text(locale.flag, style: bodyBold(fontSize: 18)),
              ),
              title: Text(locale.name, style: bodyBold(fontSize: 14)),
              subtitle: Text(
                locale.languageCode,
                style: body(color: Colors.grey, style: FontStyle.italic),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
