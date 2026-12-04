import 'package:flutter/material.dart';

import 'miaged_theme.dart';

const miagedCatalogPhoto = 'assets/editorial/catalogue.webp';
const miagedLoginPhoto = 'assets/editorial/connexion.webp';

class MiagedBrand extends StatelessWidget {
  const MiagedBrand({super.key, this.fontSize = 18});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      'MIAGED',
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: fontSize > 20 ? 5 : 3.5,
        color: MiagedPalette.ink,
      ),
    );
  }
}

class MiagedFrame extends StatelessWidget {
  const MiagedFrame({super.key, required this.child, this.maxWidth = 1180});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth + (wide ? 64 : 32)),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 32 : 16,
            vertical: wide ? 28 : 16,
          ),
          child: child,
        ),
      ),
    );
  }
}

class MiagedPanel extends StatelessWidget {
  const MiagedPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.color = MiagedPalette.surface,
    this.bordered = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15),
        border: bordered ? Border.all(color: MiagedPalette.line) : null,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class MiagedHeading extends StatelessWidget {
  const MiagedHeading(this.title, {super.key, this.style});

  final String title;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: style ?? Theme.of(context).textTheme.headlineSmall,
      ),
    );
  }
}

class MiagedRouteBar extends StatelessWidget implements PreferredSizeWidget {
  const MiagedRouteBar({
    super.key,
    required this.title,
    this.onBack,
    this.showBrand = false,
  });

  final String title;
  final VoidCallback? onBack;
  final bool showBrand;

  @override
  Size get preferredSize => const Size.fromHeight(58);

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 390;
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: true,
      leadingWidth: narrow ? 85 : 104,
      titleSpacing: narrow ? 2 : 10,
      title: showBrand
          ? Semantics(label: title, child: const MiagedBrand())
          : Text(title, maxLines: 2),
      leading: TextButton.icon(
        onPressed: onBack,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 7),
        ),
        icon: const Icon(Icons.arrow_back, size: 18),
        label: const Text('Retour'),
      ),
    );
  }
}
