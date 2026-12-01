// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'ProjectX';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionBack => 'Back';

  @override
  String get themeModeSystem => 'Use device setting';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get languagePortuguese => 'Português (Brasil)';

  @override
  String get languageEnglish => 'English';

  @override
  String get statusSuccess => 'Success';

  @override
  String get statusWarning => 'Warning';

  @override
  String get statusError => 'Error';

  @override
  String get statusInformation => 'Information';

  @override
  String get navigationMenuOpen => 'Open navigation';

  @override
  String get navigationCollapse => 'Collapse navigation';

  @override
  String get navigationExpand => 'Expand navigation';

  @override
  String get projectsTitle => 'Projects';

  @override
  String get projectsSubtitle =>
      'Follow the stages and status of each project.';

  @override
  String get projectsSearch => 'Search projects';

  @override
  String projectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '$count project',
      zero: 'No projects',
    );
    return '$_temp0';
  }

  @override
  String get projectsEmpty => 'No projects are available.';

  @override
  String get projectsNoSearchResults => 'No projects match your search.';

  @override
  String projectOpenNamed(String name) {
    return 'Open details for $name';
  }

  @override
  String get projectDetailsTitle => 'Project details';

  @override
  String get projectBackToList => 'Back to projects';

  @override
  String get projectOverviewHeading => 'Overview';

  @override
  String get projectClientLabel => 'Client';

  @override
  String get projectNoClients => 'No client associated';

  @override
  String get projectClientNameUnavailable => 'Client name unavailable';

  @override
  String get projectDescriptionLabel => 'Description';

  @override
  String get projectNoDescription => 'No description provided';

  @override
  String get projectStagesHeading => 'Project stages';

  @override
  String projectStagesProgress(int completed, int total) {
    return '$completed of $total stages complete';
  }

  @override
  String projectProgressSemantics(int percent) {
    return '$percent% complete';
  }

  @override
  String get projectsLoading => 'Loading projects';

  @override
  String get projectsLoadError => 'Could not load projects.';

  @override
  String get projectsRetry => 'Try again';

  @override
  String get projectProgressUnavailable =>
      'Progress is unavailable because some stages have an unknown status.';

  @override
  String get projectStagesEmpty => 'No stages have been provided.';

  @override
  String get projectStatusOpen => 'Open';

  @override
  String get projectStatusCompleted => 'Completed';

  @override
  String get projectStatusRescinded => 'Contract ended';

  @override
  String get projectStatusUnknown => 'Unknown status';

  @override
  String get projectStageCompleted => 'Completed';

  @override
  String get projectStageInProgress => 'In progress';

  @override
  String get projectStagePending => 'Pending';

  @override
  String get projectStageUnknown => 'Status unavailable';

  @override
  String get projectDemoNotice => 'Demo preview · fictional content';

  @override
  String get routeNotFoundTitle => 'Page not found';

  @override
  String get routeNotFoundMessage =>
      'This address does not exist or the project is unavailable.';

  @override
  String get projectNotFoundTitle => 'Project not found';
}
