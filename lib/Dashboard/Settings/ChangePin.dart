import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wosafe/theme.dart';

class ChangePinScreen extends StatefulWidget {
  final int? pin;
  const ChangePinScreen({Key? key, this.pin}) : super(key: key);

  @override
  _ChangePinScreenState createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final TextEditingController _pinPutController1 = TextEditingController();
  final FocusNode _pinPutFocusNode1 = FocusNode();
  final TextEditingController _pinPutController2 = TextEditingController();
  final FocusNode _pinPutFocusNode2 = FocusNode();
  String currentPin = "";
  bool pinChanged = false;

  PinTheme get _pinTheme {
    return PinTheme(
      width: 58,
      height: 58,
      textStyle: W.display(22),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: W.line),
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  PinTheme get _focusedPinTheme => _pinTheme.copyWith(
    decoration: _pinTheme.decoration!.copyWith(
      border: Border.all(color: W.lavenderDeep, width: 2),
    ),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 12),
    child: Text(
      text,
      style: const TextStyle(color: W.inkSoft, fontWeight: FontWeight.w600),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final hasPin = (widget.pin ?? -1111) != -1111;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const BackButtonIcon(),
          onPressed: () {
            ScaffoldMessenger.of(context).removeCurrentSnackBar();
            Navigator.pop(context);
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  hasPin ? "Change your PIN" : "Create a PIN",
                  style: W.display(28),
                ),
              ),
              Container(
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: W.lavender,
                  shape: BoxShape.circle,
                ),
                child: Image.asset("assets/pin.png"),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            "Four digits needed to stop an SOS alert, so no one else can cancel it.",
            style: TextStyle(color: W.inkSoft, fontSize: 15),
          ),
          if (hasPin) ...[
            _label("Current PIN"),
            Pinput(
              length: 4,
              onCompleted: (String pin) {
                currentPin = pin;
                _pinPutFocusNode1.unfocus();
              },
              focusNode: _pinPutFocusNode1,
              controller: _pinPutController1,
              defaultPinTheme: _pinTheme,
              focusedPinTheme: _focusedPinTheme,
              submittedPinTheme: _pinTheme,
            ),
          ],
          _label("New PIN"),
          Pinput(
            length: 4,
            onCompleted: (String pin) => _showSnackBar(pin, context),
            focusNode: _pinPutFocusNode2,
            controller: _pinPutController2,
            defaultPinTheme: _pinTheme,
            focusedPinTheme: _focusedPinTheme,
            submittedPinTheme: _pinTheme,
          ),
          const SizedBox(height: 48),
          if (pinChanged)
            FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).removeCurrentSnackBar();

                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text("Done"),
            ),
        ],
      ),
    );
  }

  void _showSnackBar(String pin, BuildContext context) {
    if ((widget.pin ?? -1111) != -1111) {
      if (currentPin.isEmpty || currentPin.length != 4) {
        toast('Enter your current PIN first', bad: true);
        _pinPutFocusNode2.unfocus();
        return;
      }
      if (currentPin != (widget.pin ?? -1111).toString()) {
        final snackBar = SnackBar(
          duration: const Duration(seconds: 10),
          content: Container(
            height: 20.0,
            child: Center(
              child: Text(
                "Current PIN doesn't match. Try again.",
                style: const TextStyle(fontSize: 16.0),
              ),
            ),
          ),
        );

        ScaffoldMessenger.of(context).removeCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      } else {
        changePinSnakBar(pin);
      }
    } else {
      changePinSnakBar(pin);
    }
  }

  void changePin(int parse) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setInt("pin", parse);
  }

  void changePinSnakBar(pin) {
    final snackBar = SnackBar(
      duration: const Duration(seconds: 10),
      content: Container(
        height: 20.0,
        child: Center(
          child: Text(
            'PIN changed to $pin',
            style: const TextStyle(fontSize: 16.0),
          ),
        ),
      ),
    );
    changePin(int.parse(pin));
    setState(() {
      pinChanged = true;
    });
    _pinPutController1.clear();
    _pinPutController2.clear();
    _pinPutFocusNode1.unfocus();
    _pinPutFocusNode2.unfocus();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
