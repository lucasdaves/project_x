import 'package:flutter/material.dart';

/// Semantic spacing, padding, shape, and component-size tokens shared by the
/// migrated interface. Layout constraints that belong to one composition stay
/// with that composition.
@immutable
class AppThemeDimensions extends ThemeExtension<AppThemeDimensions> {
  const AppThemeDimensions({
    required this.gapTight,
    required this.gapCompact,
    required this.gapSmall,
    required this.gapMedium,
    required this.gapLarge,
    required this.gapSection,
    required this.pagePadding,
    required this.cardPadding,
    required this.emptyStatePadding,
    required this.demoNoticePadding,
    required this.badgePadding,
    required this.stageVerticalPadding,
    required this.outlineWidth,
    required this.dividerHeight,
    required this.dividerThickness,
    required this.cardRadius,
    required this.badgeRadius,
    required this.progressRadius,
    required this.progressThickness,
    required this.smallIconSize,
    required this.mediumIconSize,
    required this.statusBadgeIconSize,
    required this.statusBadgeMinHeight,
    required this.expandedNavigationWidth,
    required this.compactNavigationWidth,
    required this.navigationDrawerMaxWidth,
  });

  static const standard = AppThemeDimensions(
    gapTight: 4,
    gapCompact: 6,
    gapSmall: 8,
    gapMedium: 12,
    gapLarge: 16,
    gapSection: 20,
    pagePadding: EdgeInsets.all(24),
    cardPadding: EdgeInsets.all(18),
    emptyStatePadding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
    demoNoticePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    badgePadding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    stageVerticalPadding: 12,
    outlineWidth: 1,
    dividerHeight: 1,
    dividerThickness: 1,
    cardRadius: 14,
    badgeRadius: 16,
    progressRadius: 6,
    progressThickness: 8,
    smallIconSize: 18,
    mediumIconSize: 20,
    statusBadgeIconSize: 16,
    statusBadgeMinHeight: 30,
    expandedNavigationWidth: 280,
    compactNavigationWidth: 72,
    navigationDrawerMaxWidth: 360,
  );

  final double gapTight;
  final double gapCompact;
  final double gapSmall;
  final double gapMedium;
  final double gapLarge;
  final double gapSection;
  final EdgeInsets pagePadding;
  final EdgeInsets cardPadding;
  final EdgeInsets emptyStatePadding;
  final EdgeInsets demoNoticePadding;
  final EdgeInsets badgePadding;
  final double stageVerticalPadding;
  final double outlineWidth;
  final double dividerHeight;
  final double dividerThickness;
  final double cardRadius;
  final double badgeRadius;
  final double progressRadius;
  final double progressThickness;
  final double smallIconSize;
  final double mediumIconSize;
  final double statusBadgeIconSize;
  final double statusBadgeMinHeight;
  final double expandedNavigationWidth;
  final double compactNavigationWidth;
  final double navigationDrawerMaxWidth;

  @override
  AppThemeDimensions copyWith({
    double? gapTight,
    double? gapCompact,
    double? gapSmall,
    double? gapMedium,
    double? gapLarge,
    double? gapSection,
    EdgeInsets? pagePadding,
    EdgeInsets? cardPadding,
    EdgeInsets? emptyStatePadding,
    EdgeInsets? demoNoticePadding,
    EdgeInsets? badgePadding,
    double? stageVerticalPadding,
    double? outlineWidth,
    double? dividerHeight,
    double? dividerThickness,
    double? cardRadius,
    double? badgeRadius,
    double? progressRadius,
    double? progressThickness,
    double? smallIconSize,
    double? mediumIconSize,
    double? statusBadgeIconSize,
    double? statusBadgeMinHeight,
    double? expandedNavigationWidth,
    double? compactNavigationWidth,
    double? navigationDrawerMaxWidth,
  }) {
    return AppThemeDimensions(
      gapTight: gapTight ?? this.gapTight,
      gapCompact: gapCompact ?? this.gapCompact,
      gapSmall: gapSmall ?? this.gapSmall,
      gapMedium: gapMedium ?? this.gapMedium,
      gapLarge: gapLarge ?? this.gapLarge,
      gapSection: gapSection ?? this.gapSection,
      pagePadding: pagePadding ?? this.pagePadding,
      cardPadding: cardPadding ?? this.cardPadding,
      emptyStatePadding: emptyStatePadding ?? this.emptyStatePadding,
      demoNoticePadding: demoNoticePadding ?? this.demoNoticePadding,
      badgePadding: badgePadding ?? this.badgePadding,
      stageVerticalPadding: stageVerticalPadding ?? this.stageVerticalPadding,
      outlineWidth: outlineWidth ?? this.outlineWidth,
      dividerHeight: dividerHeight ?? this.dividerHeight,
      dividerThickness: dividerThickness ?? this.dividerThickness,
      cardRadius: cardRadius ?? this.cardRadius,
      badgeRadius: badgeRadius ?? this.badgeRadius,
      progressRadius: progressRadius ?? this.progressRadius,
      progressThickness: progressThickness ?? this.progressThickness,
      smallIconSize: smallIconSize ?? this.smallIconSize,
      mediumIconSize: mediumIconSize ?? this.mediumIconSize,
      statusBadgeIconSize: statusBadgeIconSize ?? this.statusBadgeIconSize,
      statusBadgeMinHeight: statusBadgeMinHeight ?? this.statusBadgeMinHeight,
      expandedNavigationWidth:
          expandedNavigationWidth ?? this.expandedNavigationWidth,
      compactNavigationWidth:
          compactNavigationWidth ?? this.compactNavigationWidth,
      navigationDrawerMaxWidth:
          navigationDrawerMaxWidth ?? this.navigationDrawerMaxWidth,
    );
  }

  @override
  AppThemeDimensions lerp(covariant AppThemeDimensions? other, double t) {
    if (other == null) return this;
    return AppThemeDimensions(
      gapTight: _lerp(gapTight, other.gapTight, t),
      gapCompact: _lerp(gapCompact, other.gapCompact, t),
      gapSmall: _lerp(gapSmall, other.gapSmall, t),
      gapMedium: _lerp(gapMedium, other.gapMedium, t),
      gapLarge: _lerp(gapLarge, other.gapLarge, t),
      gapSection: _lerp(gapSection, other.gapSection, t),
      pagePadding: EdgeInsets.lerp(pagePadding, other.pagePadding, t)!,
      cardPadding: EdgeInsets.lerp(cardPadding, other.cardPadding, t)!,
      emptyStatePadding: EdgeInsets.lerp(
        emptyStatePadding,
        other.emptyStatePadding,
        t,
      )!,
      demoNoticePadding: EdgeInsets.lerp(
        demoNoticePadding,
        other.demoNoticePadding,
        t,
      )!,
      badgePadding: EdgeInsets.lerp(badgePadding, other.badgePadding, t)!,
      stageVerticalPadding: _lerp(
        stageVerticalPadding,
        other.stageVerticalPadding,
        t,
      ),
      outlineWidth: _lerp(outlineWidth, other.outlineWidth, t),
      dividerHeight: _lerp(dividerHeight, other.dividerHeight, t),
      dividerThickness: _lerp(dividerThickness, other.dividerThickness, t),
      cardRadius: _lerp(cardRadius, other.cardRadius, t),
      badgeRadius: _lerp(badgeRadius, other.badgeRadius, t),
      progressRadius: _lerp(progressRadius, other.progressRadius, t),
      progressThickness: _lerp(progressThickness, other.progressThickness, t),
      smallIconSize: _lerp(smallIconSize, other.smallIconSize, t),
      mediumIconSize: _lerp(mediumIconSize, other.mediumIconSize, t),
      statusBadgeIconSize: _lerp(
        statusBadgeIconSize,
        other.statusBadgeIconSize,
        t,
      ),
      statusBadgeMinHeight: _lerp(
        statusBadgeMinHeight,
        other.statusBadgeMinHeight,
        t,
      ),
      expandedNavigationWidth: _lerp(
        expandedNavigationWidth,
        other.expandedNavigationWidth,
        t,
      ),
      compactNavigationWidth: _lerp(
        compactNavigationWidth,
        other.compactNavigationWidth,
        t,
      ),
      navigationDrawerMaxWidth: _lerp(
        navigationDrawerMaxWidth,
        other.navigationDrawerMaxWidth,
        t,
      ),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
