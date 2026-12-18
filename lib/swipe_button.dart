import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:flutter_swipe_button/flutter_swipe_button.dart';
import 'package:wosafe/theme.dart';

/// Swipe (not tap) so the NCW helpline isn't dialled by accident.
class SwipeButtonDemo extends StatelessWidget {
  final String pageRoute;
  final String buttonTitle;
  const SwipeButtonDemo({
    super.key,
    required this.pageRoute,
    required this.buttonTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: SwipeButton(
        height: 60,
        borderRadius: BorderRadius.circular(30),
        thumbPadding: const EdgeInsets.all(5),
        activeTrackColor: W.lavender,
        activeThumbColor: W.lavenderDeep,
        thumb: const Icon(Icons.call_rounded, color: Colors.white),
        onSwipe: () => FlutterPhoneDirectCaller.callNumber("7827170170"),
        child: Text(
          buttonTitle,
          style: const TextStyle(
            color: W.lavenderDeep,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
