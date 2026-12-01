import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class BackArrowButton extends StatelessWidget {
  const BackArrowButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.maybePop(context),
      icon: SvgPicture.asset('assets/arrow_left.svg', width: 24, height: 24),
    );
  }
}
