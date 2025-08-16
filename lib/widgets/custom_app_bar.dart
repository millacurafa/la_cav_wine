import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum CustomAppBarVariant {
  primary,
  transparent,
  search,
  profile,
}

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final CustomAppBarVariant variant;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final bool centerTitle;
  final VoidCallback? onSearchTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onScanTap;
  final double elevation;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const CustomAppBar({
    super.key,
    this.title,
    this.variant = CustomAppBarVariant.primary,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.centerTitle = true,
    this.onSearchTap,
    this.onProfileTap,
    this.onScanTap,
    this.elevation = 1.0,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppBar(
      title: _buildTitle(context),
      centerTitle: centerTitle,
      elevation: elevation,
      backgroundColor: _getBackgroundColor(theme),
      foregroundColor: _getForegroundColor(theme),
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading ?? _buildLeading(context),
      actions: actions ?? _buildActions(context),
      titleTextStyle: GoogleFonts.playfairDisplay(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: _getForegroundColor(theme),
      ),
      iconTheme: IconThemeData(
        color: _getForegroundColor(theme),
        size: 24,
      ),
    );
  }

  Widget? _buildTitle(BuildContext context) {
    if (variant == CustomAppBarVariant.search) {
      return GestureDetector(
        onTap: onSearchTap ??
            () => Navigator.pushNamed(context, '/wine-discovery-home'),
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color:
                  Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              Icon(
                Icons.search,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Search wines...',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return title != null ? Text(title!) : null;
  }

  Widget? _buildLeading(BuildContext context) {
    if (variant == CustomAppBarVariant.search) {
      return null;
    }

    return automaticallyImplyLeading && Navigator.canPop(context)
        ? IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () => Navigator.pop(context),
          )
        : null;
  }

  List<Widget> _buildActions(BuildContext context) {
    switch (variant) {
      case CustomAppBarVariant.primary:
        return [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: onSearchTap ??
                () => Navigator.pushNamed(context, '/wine-discovery-home'),
            tooltip: 'Search wines',
          ),
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined),
            onPressed: onScanTap ??
                () => Navigator.pushNamed(context, '/wine-discovery-home'),
            tooltip: 'Scan wine label',
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: onProfileTap ??
                () => Navigator.pushNamed(context, '/user-profile'),
            tooltip: 'Profile',
          ),
        ];

      case CustomAppBarVariant.search:
        return [
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined),
            onPressed: onScanTap ??
                () => Navigator.pushNamed(context, '/wine-discovery-home'),
            tooltip: 'Scan wine label',
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: onProfileTap ??
                () => Navigator.pushNamed(context, '/user-profile'),
            tooltip: 'Profile',
          ),
        ];

      case CustomAppBarVariant.profile:
        return [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/user-profile'),
            tooltip: 'Settings',
          ),
        ];

      case CustomAppBarVariant.transparent:
        return [
          Container(
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.search),
              onPressed: onSearchTap ??
                  () => Navigator.pushNamed(context, '/wine-discovery-home'),
              tooltip: 'Search wines',
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.person_outline),
              onPressed: onProfileTap ??
                  () => Navigator.pushNamed(context, '/user-profile'),
              tooltip: 'Profile',
            ),
          ),
          const SizedBox(width: 16),
        ];
    }
  }

  Color _getBackgroundColor(ThemeData theme) {
    if (backgroundColor != null) return backgroundColor!;

    switch (variant) {
      case CustomAppBarVariant.transparent:
        return Colors.transparent;
      case CustomAppBarVariant.primary:
      case CustomAppBarVariant.search:
      case CustomAppBarVariant.profile:
        return theme.scaffoldBackgroundColor;
    }
  }

  Color _getForegroundColor(ThemeData theme) {
    if (foregroundColor != null) return foregroundColor!;
    return theme.colorScheme.onSurface;
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
