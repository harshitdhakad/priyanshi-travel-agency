import 'package:flutter/material.dart';
import '../services/app_theme.dart';

/// Premium Stat Card with 3D effect
class PremiumStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final LinearGradient? gradient;
  final Color? iconColor;
  final VoidCallback? onTap;
  final String? subtitle;
  final Widget? trailing;

  const PremiumStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.gradient,
    this.iconColor,
    this.onTap,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cardGradient = gradient ?? AppTheme.cardGradient;
    final iconBgColor = iconColor ?? AppTheme.accentTeal;

    return AppTheme.glassCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 24,
      blur: 30,
      borderColor: AppTheme.glassBorder.withValues(alpha: 0.5),
      shadows: AppTheme.cardShadows,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              gradient: cardGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              iconBgColor.withValues(alpha: 0.2),
                              iconBgColor.withValues(alpha: 0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: iconBgColor.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          icon,
                          color: iconBgColor,
                          size: 28,
                        ),
                      ),
                      const Spacer(),
                      if (trailing != null) trailing!,
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    value,
                    style: AppTheme.numberLarge.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: AppTheme.labelMedium.copyWith(
                      color: AppTheme.textMuted,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      subtitle!,
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.highlightGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium Action Card
class PremiumActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final VoidCallback onTap;
  final bool isLoading;
  final Widget? badge;

  const PremiumActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
    this.isLoading = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return AppTheme.glassCard(
      padding: EdgeInsets.zero,
      borderRadius: 24,
      blur: 30,
      borderColor: AppTheme.glassBorder.withValues(alpha: 0.5),
      shadows: AppTheme.cardShadows,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                colors: [
                  AppTheme.surface.withValues(alpha: 0.8),
                  AppTheme.surfaceElevated.withValues(alpha: 0.6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: gradient.colors.first.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      color: AppTheme.primaryNavy,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              title,
                              style: AppTheme.titleLarge.copyWith(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (badge != null) ...[
                              const SizedBox(width: 12),
                              badge!,
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isLoading)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppTheme.accentTeal,
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentTeal.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppTheme.accentTeal,
                        size: 22,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium Info Card
class PremiumInfoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final LinearGradient? gradient;
  final List<BoxShadow>? shadows;
  final VoidCallback? onTap;
  final Color? borderColor;

  const PremiumInfoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = 24,
    this.gradient,
    this.shadows,
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppTheme.glassCard(
      padding: EdgeInsets.zero,
      borderRadius: borderRadius,
      blur: 30,
      borderColor: borderColor ?? AppTheme.glassBorder.withValues(alpha: 0.5),
      shadows: shadows ?? AppTheme.cardShadows,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              gradient: gradient ?? AppTheme.cardGradient,
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Premium Segmented Control
class PremiumSegmentedControl<T> extends StatelessWidget {
  final List<T> options;
  final T selected;
  final String Function(T) labelBuilder;
  final IconData? Function(T)? iconBuilder;
  final ValueChanged<T> onChanged;
  final LinearGradient? selectedGradient;

  const PremiumSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onChanged,
    this.iconBuilder,
    this.selectedGradient,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = selectedGradient ?? AppTheme.accentGradient;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider, width: 1),
      ),
      child: Row(
        children: options.map((option) {
          final isSelected = option == selected;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onChanged(option),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: isSelected ? gradient : null,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: gradient.colors.first.withValues(alpha: 0.3),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (iconBuilder != null && iconBuilder!(option) != null) ...[
                          Icon(
                            iconBuilder!(option)!,
                            size: 18,
                            color: isSelected
                                ? AppTheme.primaryNavy
                                : AppTheme.textMuted,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          labelBuilder(option),
                          style: AppTheme.labelMedium.copyWith(
                            color: isSelected
                                ? AppTheme.primaryNavy
                                : AppTheme.textSecondary,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Premium Button Variants
class PremiumButtons {
  /// Primary glowing button
  static Widget primary({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = true,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 32,
      vertical: 18,
    ),
    double borderRadius = 16,
  }) {
    return AnimatedBuilder(
      animation: _glowAnimation(),
      builder: (context, child) {
        return AppTheme.glowingButton(
          onPressed: isLoading ? () {} : onPressed,
          padding: padding,
          borderRadius: borderRadius,
          shadows: [
            BoxShadow(
              color: AppTheme.accentTeal
                  .withValues(alpha: 0.4 * _glowAnimation().value),
              blurRadius: 30,
              spreadRadius: 4,
            ),
            BoxShadow(
              color: AppTheme.accentTeal
                  .withValues(alpha: 0.2 * _glowAnimation().value),
              blurRadius: 60,
              spreadRadius: 12,
            ),
          ],
          child: isLoading
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryNavy),
                  ),
                )
              : Row(
                  mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 22),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      label,
                      style: AppTheme.titleMedium.copyWith(
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  /// Gold accent button
  static Widget gold({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = true,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 32,
      vertical: 18,
    ),
    double borderRadius = 16,
  }) {
    return AppTheme.goldButton(
      onPressed: isLoading ? () {} : onPressed,
      padding: padding,
      borderRadius: borderRadius,
      child: isLoading
          ? SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryNavy),
              ),
            )
          : Row(
              mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 22),
                  const SizedBox(width: 10),
                ],
                Text(
                  label,
                  style: AppTheme.titleMedium.copyWith(
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
    );
  }

  /// Outlined button
  static Widget outlined({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = true,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 32,
      vertical: 18,
    ),
    double borderRadius = 16,
    Color? borderColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? AppTheme.accentTeal,
              width: 1.5,
            ),
            color: AppTheme.surfaceElevated.withValues(alpha: 0.5),
          ),
          child: Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: AppTheme.accentTeal),
                const SizedBox(width: 8),
              ],
              if (isLoading)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentTeal),
                  ),
                )
              else
                Text(
                  label,
                  style: AppTheme.titleMedium.copyWith(
                    color: AppTheme.accentTeal,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Ghost button
  static Widget ghost({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 14,
    ),
    double borderRadius = 14,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            color: Colors.transparent,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: AppTheme.labelLarge.copyWith(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Destructive button (delete/danger actions)
  static Widget destructive({
    required String label,
    required VoidCallback onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = true,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 32,
      vertical: 18,
    ),
    double borderRadius = 16,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: AppTheme.destructiveGradient,
            boxShadow: [
              BoxShadow(
                color: AppTheme.error.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppTheme.error.withValues(alpha: 0.15),
                blurRadius: 40,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 22, color: AppTheme.primaryNavy),
                const SizedBox(width: 10),
              ],
              if (isLoading)
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryNavy),
                  ),
                )
              else
                Text(
                  label,
                  style: AppTheme.titleMedium.copyWith(
                    color: AppTheme.primaryNavy,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static Animation<double> _glowAnimation() {
    // This is a placeholder - in real usage, you'd pass an animation controller
    return AlwaysStoppedAnimation(1.0) as Animation<double>;
  }
}

/// Premium Text Field
class PremiumTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final bool enabled;
  final int? maxLines;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final bool readOnly;
  final VoidCallback? onTap;

  const PremiumTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.textSecondary,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryNavy.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            validator: validator,
            onChanged: onChanged,
            onFieldSubmitted: onSubmitted,
            enabled: enabled,
            maxLines: maxLines,
            maxLength: maxLength,
            textCapitalization: textCapitalization,
            readOnly: readOnly,
            onTap: onTap,
            style: AppTheme.bodyLarge.copyWith(color: AppTheme.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, color: AppTheme.textMuted, size: 22)
                  : null,
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: AppTheme.surfaceElevated,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: enabled ? AppTheme.divider : AppTheme.divider.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppTheme.accentTeal,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppTheme.error,
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppTheme.error,
                  width: 2,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: AppTheme.divider.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              counterText: '',
            ),
          ),
        ),
      ],
    );
  }
}

/// Premium Chip
class PremiumChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback? onTap;
  final Color? selectedColor;
  final Color? unselectedColor;
  final LinearGradient? selectedGradient;

  const PremiumChip({
    super.key,
    required this.label,
    this.icon,
    this.isSelected = false,
    this.onTap,
    this.selectedColor,
    this.unselectedColor,
    this.selectedGradient,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = selectedGradient ?? AppTheme.accentGradient;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected ? gradient : null,
              color: isSelected ? null : (unselectedColor ?? AppTheme.surfaceElevated),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : (AppTheme.divider.withValues(alpha: 0.5)),
                width: 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: gradient.colors.first.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: isSelected
                        ? AppTheme.primaryNavy
                        : AppTheme.textMuted,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: AppTheme.labelSmall.copyWith(
                    color: isSelected
                        ? AppTheme.primaryNavy
                        : AppTheme.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium Status Badge
class PremiumStatusBadge extends StatelessWidget {
  final String label;
  final StatusType type;
  final bool showDot;

  const PremiumStatusBadge({
    super.key,
    required this.label,
    required this.type,
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    late Color bgColor;
    late Color textColor;
    late Color dotColor;
    late LinearGradient gradient;

    switch (type) {
      case StatusType.success:
        bgColor = AppTheme.success.withValues(alpha: 0.15);
        textColor = AppTheme.success;
        dotColor = AppTheme.success;
        gradient = LinearGradient(
          colors: [
            AppTheme.success.withValues(alpha: 0.2),
            AppTheme.success.withValues(alpha: 0.1),
          ],
        );
        break;
      case StatusType.warning:
        bgColor = AppTheme.warning.withValues(alpha: 0.15);
        textColor = AppTheme.warning;
        dotColor = AppTheme.warning;
        gradient = LinearGradient(
          colors: [
            AppTheme.warning.withValues(alpha: 0.2),
            AppTheme.warning.withValues(alpha: 0.1),
          ],
        );
        break;
      case StatusType.error:
        bgColor = AppTheme.error.withValues(alpha: 0.15);
        textColor = AppTheme.error;
        dotColor = AppTheme.error;
        gradient = LinearGradient(
          colors: [
            AppTheme.error.withValues(alpha: 0.2),
            AppTheme.error.withValues(alpha: 0.1),
          ],
        );
        break;
      case StatusType.info:
        bgColor = AppTheme.info.withValues(alpha: 0.15);
        textColor = AppTheme.info;
        dotColor = AppTheme.info;
        gradient = LinearGradient(
          colors: [
            AppTheme.info.withValues(alpha: 0.2),
            AppTheme.info.withValues(alpha: 0.1),
          ],
        );
        break;
      case StatusType.premium:
        bgColor = AppTheme.highlightGold.withValues(alpha: 0.15);
        textColor = AppTheme.highlightGold;
        dotColor = AppTheme.highlightGold;
        gradient = AppTheme.goldGradient;
        break;
      case StatusType.active:
        bgColor = AppTheme.accentTeal.withValues(alpha: 0.15);
        textColor = AppTheme.accentTeal;
        dotColor = AppTheme.accentTeal;
        gradient = AppTheme.accentGradient;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: dotColor.withValues(alpha: 0.5),
                    blurRadius: 6,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: AppTheme.labelSmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

enum StatusType {
  success,
  warning,
  error,
  info,
  premium,
  active,
}

/// Premium List Tile
class PremiumListTile extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;
  final EdgeInsetsGeometry padding;

  const PremiumListTile({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  });

  @override
  Widget build(BuildContext context) {
    return AppTheme.glassCard(
      padding: EdgeInsets.zero,
      borderRadius: 20,
      blur: 20,
      borderColor: AppTheme.glassBorder.withValues(alpha: 0.3),
      shadows: [
        BoxShadow(
          color: AppTheme.primaryNavy.withValues(alpha: 0.2),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: AppTheme.cardGradient,
            ),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTheme.titleMedium.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium Empty State
class PremiumEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final LinearGradient? iconGradient;

  const PremiumEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.iconGradient,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = iconGradient ?? AppTheme.accentGradient;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: gradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: gradient.colors.first.withValues(alpha: 0.3),
                    blurRadius: 40,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 64,
                color: AppTheme.primaryNavy,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              title,
              style: AppTheme.headlineMedium.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: AppTheme.bodyLarge.copyWith(
                color: AppTheme.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 28),
              PremiumButtons.primary(
                label: actionLabel!,
                onPressed: onAction!,
                isFullWidth: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Premium Search Bar
class PremiumSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool autofocus;

  const PremiumSearchBar({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.onClear,
    this.autofocus = false,
  });

  @override
  State<PremiumSearchBar> createState() => _PremiumSearchBarState();
}

class _PremiumSearchBarState extends State<PremiumSearchBar> {
  bool _hasFocus = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryNavy.withValues(alpha: _hasFocus ? 0.4 : 0.2),
            blurRadius: _hasFocus ? 20 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Focus(
        onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
        child: TextField(
          controller: widget.controller,
          autofocus: widget.autofocus,
          onChanged: widget.onChanged,
          style: AppTheme.bodyLarge.copyWith(color: AppTheme.textPrimary),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: _hasFocus ? AppTheme.accentTeal : AppTheme.textMuted,
              size: 24,
            ),
            suffixIcon: widget.controller.text.isNotEmpty
                ? IconButton(
                    icon: Icon(
                      Icons.clear_rounded,
                      color: AppTheme.textMuted,
                      size: 22,
                    ),
                    onPressed: () {
                      widget.controller.clear();
                      widget.onClear?.call();
                      widget.onChanged?.call('');
                    },
                  )
                : null,
            filled: true,
            fillColor: AppTheme.surfaceElevated,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 18,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: _hasFocus ? AppTheme.accentTeal : AppTheme.divider,
                width: _hasFocus ? 2 : 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: AppTheme.accentTeal,
                width: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium Divider
class PremiumDivider extends StatelessWidget {
  final String? label;
  final double thickness;
  final Color? color;
  final EdgeInsetsGeometry margin;

  const PremiumDivider({
    super.key,
    this.label,
    this.thickness = 1,
    this.color,
    this.margin = const EdgeInsets.symmetric(vertical: 16),
  });

  @override
  Widget build(BuildContext context) {
    if (label != null) {
      return Padding(
        padding: margin,
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: thickness,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      (color ?? AppTheme.divider).withValues(alpha: 0.3),
                      color ?? AppTheme.divider,
                      (color ?? AppTheme.divider).withValues(alpha: 0.3),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                label!,
                style: AppTheme.labelSmall.copyWith(
                  color: AppTheme.textMuted,
                  letterSpacing: 1,
                ),
              ),
            ),
            Expanded(
              child: Container(
                height: thickness,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      (color ?? AppTheme.divider).withValues(alpha: 0.3),
                      color ?? AppTheme.divider,
                      (color ?? AppTheme.divider).withValues(alpha: 0.3),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: margin,
      child: Container(
        height: thickness,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              (color ?? AppTheme.divider).withValues(alpha: 0.3),
              color ?? AppTheme.divider,
              (color ?? AppTheme.divider).withValues(alpha: 0.3),
            ],
          ),
        ),
      ),
    );
  }
}

/// Premium Page Header
class PremiumPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final Widget? leading;
  final LinearGradient? gradient;

  const PremiumPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.leading,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return AppTheme.gradientHeader(
      gradient: gradient ?? AppTheme.heroGradient,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.displaySmall.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitle!,
                        style: AppTheme.bodyLarge.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (action != null) action!,
            ],
          ),
        ],
      ),
    );
  }
}