import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import 'package:wosafe/Fake%20call/fake_incoming_call_screen.dart';

class Fake extends StatefulWidget {
  @override
  _FakeState createState() => _FakeState();
}

class _FakeState extends State<Fake> {
  var uuid = Uuid();
  int quoteIndex = 0;

  void _incomingCall() {
    // Navigate to fake incoming call screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FakeCallScreen(),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
  }

  getRandomInt(fromClick) {
    Random rnd = Random();

    quoteIndex = rnd.nextInt(4);
    if (mounted && fromClick) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          iconTheme: IconThemeData(
            color: Colors.black, //change your color here
          ),
          backgroundColor: Colors.white,
          title: Text("Fake Call", style: TextStyle(color: Colors.black)),
        ),
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/bg-top.png'),
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.topCenter,
                  ),
                  color: Color.fromRGBO(243, 243, 243, 0.3),
                ),
                // child: Container(
                //   height:MediaQuery.of(context).size.height,
                //   width: MediaQuery.of(context).size.width,
                //   decoration: new BoxDecoration(
                //     color: const Color(0xff7c94b6),
                //     image: new DecorationImage(
                //         fit: BoxFit.fitWidth,
                //         colorFilter: new ColorFilter.mode(Colors.redAccent.withOpacity(0.2), BlendMode.dstATop),
                //         image: AssetImage('assets/call3.jpg')
                //     ),
                //   ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SizedBox(height: MediaQuery.of(context).size.height / 20),
                    SizedBox(height: 25),
                    GestureDetector(
                      onTap: _incomingCall,
                      child: Container(
                        padding: EdgeInsets.all(10),
                        margin: EdgeInsets.all(15),
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFD8080),
                              Color(0xFFFB8580),
                              Color(0xFFFBD079),
                            ],
                          ),
                        ),
                        // width: MediaQuery.of(context).size.width/1.8,
                        // color: Colors.orange,
                        child: Text(
                          "Incoming call now",
                          style: GoogleFonts.lato(
                            textStyle: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    GestureDetector(
                      onTap: () =>
                          Future.delayed(Duration(seconds: 5), _incomingCall),
                      child: Container(
                        // padding: EdgeInsets.all(10),
                        margin: EdgeInsets.all(15),
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFD8080),
                              Color(0xFFFB8580),
                              Color(0xFFFBD079),
                            ],
                          ),
                        ),
                        // width: MediaQuery.of(context).size.width/1.8,
                        // color: Colors.orange,
                        child: Text(
                          "Incoming call delay 5 sec",
                          style: GoogleFonts.lato(
                            textStyle: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        // End current call - just pop the navigator if call screen is open
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                      child: Container(
                        // padding: EdgeInsets.all(10),
                        margin: EdgeInsets.all(15),
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFD8080),
                              Color(0xFFFB8580),
                              Color(0xFFFBD079),
                            ],
                          ),
                        ),
                        // width: MediaQuery.of(context).size.width/1.8,
                        // color: Colors.orange,
                        child: Text(
                          "End current call",
                          style: GoogleFonts.lato(
                            textStyle: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        // End all calls - navigate back to dismiss any open dialogs/screens
                        Navigator.of(
                          context,
                        ).popUntil((route) => route.isFirst);
                      },
                      child: Container(
                        // padding: EdgeInsets.all(10),
                        margin: EdgeInsets.all(15),
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFD8080),
                              Color(0xFFFB8580),
                              Color(0xFFFBD079),
                            ],
                          ),
                        ),
                        // width: MediaQuery.of(context).size.width/1.8,
                        // color: Colors.orange,
                        child: Text(
                          "End all calls",
                          style: GoogleFonts.lato(
                            textStyle: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    Image.asset(
                      "assets/bk_women.png",
                      height: MediaQuery.of(context).size.height / 5,
                      alignment: AlignmentDirectional.bottomCenter,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
