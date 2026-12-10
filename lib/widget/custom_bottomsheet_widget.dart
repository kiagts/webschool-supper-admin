import 'package:material_ui/material_ui.dart';

class CustomBottomSheetWidget extends StatelessWidget {
  final Widget child;
  const CustomBottomSheetWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                height: 5,
                width: 60,
                decoration: BoxDecoration(color: Colors.grey.withOpacity(0.2), borderRadius: BorderRadius.circular(15)),
              ),
            ),
            child
          ],
        ),
      ),
    );
  }
}
