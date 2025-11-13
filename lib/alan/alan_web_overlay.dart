import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class AlanWebOverlay extends StatefulWidget {
  final void Function(Map<String, dynamic> command) onCommand;
  final String apiKey;
  final double width;
  final double height;

  const AlanWebOverlay({
    Key? key,
    required this.onCommand,
    required this.apiKey,
    this.width = 140,
    this.height = 140,
  }) : super(key: key);

  @override
  State<AlanWebOverlay> createState() => _AlanWebOverlayState();
}

class _AlanWebOverlayState extends State<AlanWebOverlay> {
  // Keep controller reference for potential future enhancements (e.g., hide/show button)
  InAppWebViewController? _controller; // ignore: unused_field

  String _html(String key) =>
      """
<!doctype html>
<html>
  <head>
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no\" />
    <style>
      html, body { margin:0; padding:0; background:transparent; overflow:hidden; }
      #root { position:fixed; inset:0; background:transparent; }
    </style>
    <script src=\"https://studio.alan.app/web/lib/alan_lib.min.js\"></script>
  </head>
  <body>
    <div id=\"root\"></div>
    <script>
      try {
        var alanBtnInstance = alanBtn({
          key: '${key}',
          left: '12px',
          bottom: '12px',
          zIndex: 9999,
          onCommand: function (payload) {
            try {
              if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
                window.flutter_inappwebview.callHandler('alanCommand', payload);
              } else {
                console.log('alanCommand:' + JSON.stringify(payload));
              }
            } catch (e) { console.log('handler-error:' + e); }
          }
        });
      } catch (e) { console.log('alan-init-error:' + e); }
    </script>
  </body>
</html>
""";

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: IgnorePointer(
        ignoring: false, // Allow tapping the Alan button
        child: InAppWebView(
          initialSettings: InAppWebViewSettings(
            transparentBackground: true,
            javaScriptEnabled: true,
            supportZoom: false,
            mediaPlaybackRequiresUserGesture: false,
            allowsInlineMediaPlayback: true,
            useShouldOverrideUrlLoading: true,
          ),
          initialData: InAppWebViewInitialData(
            data: _html(widget.apiKey),
            baseUrl: WebUri('about:blank'),
          ),
          onWebViewCreated: (controller) async {
            _controller = controller;
            controller.addJavaScriptHandler(
              handlerName: 'alanCommand',
              callback: (args) {
                if (args.isNotEmpty) {
                  final raw = args.first;
                  try {
                    if (raw is Map) {
                      widget.onCommand(Map<String, dynamic>.from(raw));
                    } else if (raw is String) {
                      widget.onCommand(
                        Map<String, dynamic>.from(json.decode(raw)),
                      );
                    }
                  } catch (_) {}
                }
                return null;
              },
            );
          },
          onPermissionRequest: (controller, request) async {
            // Auto-grant microphone permission requested by Alan Web SDK
            return PermissionResponse(
              resources: request.resources,
              action: PermissionResponseAction.GRANT,
            );
          },
        ),
      ),
    );
  }
}
