import 'dart:math';

import 'package:flutter/material.dart';
import 'package:wosafe/Dashboard/Dashboard.dart';
import 'package:wosafe/Onboarding/onboarding_contents.dart';
import 'package:wosafe/theme.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({Key? key}) : super(key: key);

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final _controller = PageController();
  int _currentPage = 0;

  bool get _isLast => _currentPage == contents.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() => Navigator.of(
    context,
  ).pushReplacement(MaterialPageRoute(builder: (_) => const Dashboard()));

  Widget _hero(String image, double size) {
    final isLogo = image.contains('wosafe_logo');
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 6),
        color: W.lavender,
        boxShadow: [
          BoxShadow(
            color: W.lavenderDeep.withValues(alpha: 0.18),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipOval(
        child: isLogo
            ? Image.asset(image, fit: BoxFit.cover)
            : Padding(
                padding: EdgeInsets.all(size * 0.22),
                child: Image.asset(image, fit: BoxFit.contain),
              ),
      ),
    );
  }

  Widget _page(OnboardingContents c) {
    return LayoutBuilder(
      builder: (context, box) {
        final size = min(box.maxWidth * 0.72, box.maxHeight * 0.5);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _hero(c.image, size),
              const SizedBox(height: 40),
              Text(
                c.title,
                textAlign: TextAlign.center,
                style: W.display(28),
              ),
              const SizedBox(height: 12),
              Text(
                c.desc,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: W.inkSoft,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _dot(int index) {
    final active = index == _currentPage;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: active ? 24 : 8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: active ? W.lavenderDeep : W.lavenderDeep.withValues(alpha: 0.2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: W.canvas,
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: AnimatedOpacity(
                    opacity: _isLast ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: TextButton(
                      onPressed: _isLast ? null : _finish,
                      style: TextButton.styleFrom(foregroundColor: W.lavenderDeep),
                      child: const Text(
                        "Skip",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  physics: const BouncingScrollPhysics(),
                  itemCount: contents.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (_, i) => _page(contents[i]),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(contents.length, _dot),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _isLast ? W.mintDeep : W.lavenderDeep,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: _isLast
                        ? _finish
                        : () => _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                    child: Text(_isLast ? "Get Started" : "Next"),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
