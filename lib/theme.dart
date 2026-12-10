import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:pinput/pinput.dart';
import 'package:google_fonts/google_fonts.dart';

/// wosafe pastel design tokens. Every screen pulls colour and type from here.
class W {
  static const canvas = Color(0xFFFBF8FF);
  static const ink = Color(0xFF2D2440);
  static const inkSoft = Color(0xFF6E6584);
  static const line = Color(0xFFEAE3F5);

  static const lavender = Color(0xFFE9E0FB);
  static const lavenderDeep = Color(0xFF7B5CC4);
  static const blush = Color(0xFFFFDFE6);
  static const coral = Color(0xFFE8546E);
  static const mint = Color(0xFFD7F2E7);
  static const mintDeep = Color(0xFF2B8F6D);
  static const butter = Color(0xFFFFF0C4);
  static const butterDeep = Color(0xFF9A7209);
  static const sky = Color(0xFFDCEBFF);
  static const skyDeep = Color(0xFF3569B8);
  static const peach = Color(0xFFFFE3D2);
  static const peachDeep = Color(0xFFB65A2B);

  static TextStyle display(double size, {Color color = ink}) =>
      GoogleFonts.figtree(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.15,
        letterSpacing: -0.2,
      );

  static ThemeData theme() {
    final text = GoogleFonts.figtreeTextTheme().apply(
      bodyColor: ink,
      displayColor: ink,
    );
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: lavenderDeep,
        primary: lavenderDeep,
        secondary: coral,
        surface: canvas,
        onSurface: ink,
      ),
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: display(22),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: lavenderDeep,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lavenderDeep,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: lavenderDeep,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : inkSoft,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? mintDeep : line,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: line),
        ),
      ),
      listTileTheme: const ListTileThemeData(iconColor: inkSoft),
      dividerTheme: const DividerThemeData(color: line, thickness: 1),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: line,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: display(20),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: lavenderDeep,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: lavenderDeep,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// A flat pastel surface: the one building block for tiles and panels.
class Tile extends StatelessWidget {
  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double radius;
  const Tile({
    super.key,
    required this.color,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Round white badge holding one of the app's PNG icons.
class IconBadge extends StatelessWidget {
  final String asset;
  final double size;
  const IconBadge(this.asset, {super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        shape: BoxShape.circle,
      ),
      child: Image.asset(asset),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? hint;
  const SectionTitle(this.title, {super.key, this.hint});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: W.display(21)),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                hint!,
                style: const TextStyle(color: W.inkSoft, fontSize: 13.5),
              ),
            ),
        ],
      ),
    );
  }
}

/// The app's one toast style. Works without a BuildContext (SOS code uses it).
void toast(String msg, {bool bad = false, bool good = false}) {
  Fluttertoast.showToast(
    msg: msg,
    backgroundColor: bad
        ? W.coral
        : good
        ? W.mintDeep
        : W.ink,
    textColor: Colors.white,
    fontSize: 15,
  );
}

/// Bottom sheet with our handle, title and padding.
Future<T?> showSheet<T>(
  BuildContext context, {
  required String title,
  String? hint,
  required Widget Function(BuildContext, StateSetter) builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (_) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(c).size.height * 0.85,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: W.display(22)),
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      hint,
                      style: const TextStyle(color: W.inkSoft, height: 1.4),
                    ),
                  ),
                const SizedBox(height: 16),
                Flexible(child: builder(c, set)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

const avatarTints = [
  (W.lavender, W.lavenderDeep),
  (W.mint, W.mintDeep),
  (W.peach, W.peachDeep),
  (W.sky, W.skyDeep),
  (W.butter, W.butterDeep),
];

/// Pastel circle with the person's first letter; the tint is stable per name.
class InitialAvatar extends StatelessWidget {
  final String name;
  final double radius;
  const InitialAvatar(this.name, {super.key, this.radius = 22});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = avatarTints[name.hashCode.abs() % avatarTints.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: Text(
        name.isEmpty ? "?" : name.characters.first.toUpperCase(),
        style: W.display(radius * 0.8, color: fg),
      ),
    );
  }
}

/// One saved SOS contact ("name***number") as a row.
class ContactRow extends StatelessWidget {
  final String entry;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;
  const ContactRow(
    this.entry, {
    super.key,
    this.trailing,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final parts = entry.split("***");
    final name = parts.first.isEmpty ? "No name" : parts.first;
    final number = parts.length > 1 && parts[1].isNotEmpty
        ? parts[1]
        : "No number saved";
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tile(
        color: selected ? W.lavender : Colors.white,
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
        child: Row(
          children: [
            InitialAvatar(name),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                    ),
                  ),
                  Text(number, style: const TextStyle(color: W.inkSoft)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// Four PIN boxes in the app style.
class PinBoxes extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;
  const PinBoxes({
    super.key,
    this.controller,
    this.focusNode,
    this.onCompleted,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final box = PinTheme(
      width: 58,
      height: 58,
      textStyle: W.display(22),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: W.line),
        borderRadius: BorderRadius.circular(14),
      ),
    );
    return Pinput(
      length: 4,
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      obscureText: true,
      keyboardType: TextInputType.number,
      defaultPinTheme: box,
      focusedPinTheme: box.copyWith(
        decoration: box.decoration!.copyWith(
          border: Border.all(color: W.lavenderDeep, width: 2),
        ),
      ),
      onCompleted: onCompleted,
    );
  }
}
