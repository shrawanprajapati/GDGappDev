import 'dart:async';
import 'dart:js_interop';
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import '../core/app_routes.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});
  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  web.HTMLIFrameElement? frame;
  late final JSFunction listener;
  Timer? fallback;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    listener = ((web.MessageEvent event) {
      if (event.origin == web.window.location.origin &&
          frame != null &&
          event.source == frame!.contentWindow &&
          event.data == 'uniloop:intro-complete'.toJS) {
        finish();
      }
    }).toJS;
    web.window.addEventListener('message', listener);
    fallback = Timer(const Duration(seconds: 20), finish);
  }

  void finish() {
    if (!mounted || finished) return;
    finished = true;
    Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
  }

  @override
  void dispose() {
    fallback?.cancel();
    web.window.removeEventListener('message', listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.black,
    child: HtmlElementView.fromTagName(
      tagName: 'iframe',
      onElementCreated: (element) {
        frame = (element as web.HTMLIFrameElement)
          ..title = 'UniLoop introduction'
          ..style.border = '0'
          ..style.width = '100%'
          ..style.height = '100%'
          ..src = 'uniloop-intro.html';
      },
    ),
  );
}
