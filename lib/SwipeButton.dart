import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:flutter_swipe_button/flutter_swipe_button.dart';
import 'package:flutter/services.dart';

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
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return Column(
      children: <Widget>[
        Container(
          alignment: Alignment.center,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: SwipeButton(
              height: 56,
              child: Text(
                'Report to NCW cell',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: MediaQuery.of(context).size.width * 0.043,
                ),
              ),
              onSwipe: () async {
                await _callNumber("7827170170");
              },
              activeThumbColor: Colors.white,
              activeTrackColor: Colors.redAccent,
            ),
          ),
        ),
      ],
    );
  }

  _callNumber(number) async {
    await FlutterPhoneDirectCaller.callNumber(number);
  }
}
