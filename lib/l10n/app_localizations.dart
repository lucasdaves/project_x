import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('pt'),
    Locale('en'),
  ];

  /// Nome do aplicativo.
  ///
  /// In pt, this message translates to:
  /// **'ProjectX'**
  String get appName;

  /// Ação para salvar o formulário atual.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get actionSave;

  /// Ação para cancelar a operação atual.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get actionCancel;

  /// Ação para retornar à tela anterior.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get actionBack;

  /// Configuração de tema que segue o dispositivo.
  ///
  /// In pt, this message translates to:
  /// **'Seguir configuração do dispositivo'**
  String get themeModeSystem;

  /// Nome do tema claro.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeModeLight;

  /// Nome do tema escuro.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeModeDark;

  /// Nome do português brasileiro no seletor de idioma.
  ///
  /// In pt, this message translates to:
  /// **'Português (Brasil)'**
  String get languagePortuguese;

  /// Nome do inglês no seletor de idioma.
  ///
  /// In pt, this message translates to:
  /// **'Inglês'**
  String get languageEnglish;

  /// Texto acessível para um estado de sucesso.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get statusSuccess;

  /// Texto acessível para um estado de atenção.
  ///
  /// In pt, this message translates to:
  /// **'Atenção'**
  String get statusWarning;

  /// Texto acessível para um estado de erro.
  ///
  /// In pt, this message translates to:
  /// **'Erro'**
  String get statusError;

  /// Texto acessível para um estado informativo.
  ///
  /// In pt, this message translates to:
  /// **'Informação'**
  String get statusInformation;

  /// Rótulo acessível para abrir o menu de navegação.
  ///
  /// In pt, this message translates to:
  /// **'Abrir navegação'**
  String get navigationMenuOpen;

  /// Rótulo acessível para recolher a navegação lateral.
  ///
  /// In pt, this message translates to:
  /// **'Recolher navegação'**
  String get navigationCollapse;

  /// Rótulo acessível para expandir a navegação lateral.
  ///
  /// In pt, this message translates to:
  /// **'Expandir navegação'**
  String get navigationExpand;

  /// Título da área de projetos.
  ///
  /// In pt, this message translates to:
  /// **'Projetos'**
  String get projectsTitle;

  /// Resumo da tela de projetos.
  ///
  /// In pt, this message translates to:
  /// **'Acompanhe as etapas e a situação de cada projeto.'**
  String get projectsSubtitle;

  /// Dica do campo que busca projetos pelo nome, cliente ou descrição.
  ///
  /// In pt, this message translates to:
  /// **'Buscar projetos'**
  String get projectsSearch;

  /// Quantidade de projetos visível após a busca.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum projeto} one{{count} projeto} other{{count} projetos}}'**
  String projectsCount(int count);

  /// Estado vazio quando a lista recebida não tem projetos.
  ///
  /// In pt, this message translates to:
  /// **'Não há projetos cadastrados.'**
  String get projectsEmpty;

  /// Estado vazio quando a busca não encontra projetos.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum projeto corresponde à busca.'**
  String get projectsNoSearchResults;

  /// Nome acessível do cartão que abre um projeto.
  ///
  /// In pt, this message translates to:
  /// **'Abrir detalhes de {name}'**
  String projectOpenNamed(String name);

  /// Título da seção de detalhes.
  ///
  /// In pt, this message translates to:
  /// **'Detalhes do projeto'**
  String get projectDetailsTitle;

  /// Ação que retorna dos detalhes à lista de projetos.
  ///
  /// In pt, this message translates to:
  /// **'Voltar à lista de projetos'**
  String get projectBackToList;

  /// Título da seção de resumo do projeto.
  ///
  /// In pt, this message translates to:
  /// **'Visão geral'**
  String get projectOverviewHeading;

  /// Rótulo do cliente associado ao projeto.
  ///
  /// In pt, this message translates to:
  /// **'Cliente'**
  String get projectClientLabel;

  /// Estado quando não há cliente associado ao projeto.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum cliente associado'**
  String get projectNoClients;

  /// Estado quando existe uma associação, mas seu nome não está disponível.
  ///
  /// In pt, this message translates to:
  /// **'Nome do cliente indisponível'**
  String get projectClientNameUnavailable;

  /// Rótulo da descrição do projeto.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get projectDescriptionLabel;

  /// Estado quando o projeto não tem descrição armazenada.
  ///
  /// In pt, this message translates to:
  /// **'Sem descrição informada'**
  String get projectNoDescription;

  /// Título da lista de etapas demonstrativas do projeto.
  ///
  /// In pt, this message translates to:
  /// **'Etapas do projeto'**
  String get projectStagesHeading;

  /// Quantidade concluída em relação ao total de etapas.
  ///
  /// In pt, this message translates to:
  /// **'{completed} de {total} etapas concluídas'**
  String projectStagesProgress(int completed, int total);

  /// Rótulo acessível do indicador de progresso.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% concluído'**
  String projectProgressSemantics(int percent);

  /// Rótulo acessível durante a leitura de projetos.
  ///
  /// In pt, this message translates to:
  /// **'Carregando projetos'**
  String get projectsLoading;

  /// Mensagem genérica quando a leitura de projetos falha.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os projetos.'**
  String get projectsLoadError;

  /// Ação que repete a leitura de projetos após uma falha.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get projectsRetry;

  /// Estado quando alguma etapa tem um status que o app ainda não reconhece.
  ///
  /// In pt, this message translates to:
  /// **'Progresso indisponível porque há etapas com status desconhecido.'**
  String get projectProgressUnavailable;

  /// Estado quando o projeto não tem fluxo ou etapas cadastradas.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma etapa informada.'**
  String get projectStagesEmpty;

  /// Estado de projeto ainda não concluído.
  ///
  /// In pt, this message translates to:
  /// **'Em aberto'**
  String get projectStatusOpen;

  /// Estado de projeto concluído.
  ///
  /// In pt, this message translates to:
  /// **'Concluído'**
  String get projectStatusCompleted;

  /// Estado de contrato rescindido.
  ///
  /// In pt, this message translates to:
  /// **'Contrato rescindido'**
  String get projectStatusRescinded;

  /// Estado quando o código de status não é reconhecido pelo app.
  ///
  /// In pt, this message translates to:
  /// **'Status desconhecido'**
  String get projectStatusUnknown;

  /// Estado de uma etapa concluída.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get projectStageCompleted;

  /// Estado de uma etapa em andamento.
  ///
  /// In pt, this message translates to:
  /// **'Em andamento'**
  String get projectStageInProgress;

  /// Estado de uma etapa pendente.
  ///
  /// In pt, this message translates to:
  /// **'Pendente'**
  String get projectStagePending;

  /// Estado quando o código de status de uma etapa não é reconhecido.
  ///
  /// In pt, this message translates to:
  /// **'Status indisponível'**
  String get projectStageUnknown;

  /// Aviso visível na prévia local para identificar conteúdo fictício.
  ///
  /// In pt, this message translates to:
  /// **'Prévia de demonstração · conteúdo fictício'**
  String get projectDemoNotice;

  /// Título de uma URL sem rota correspondente.
  ///
  /// In pt, this message translates to:
  /// **'Página não encontrada'**
  String get routeNotFoundTitle;

  /// Explicação para uma URL ou projeto inexistente.
  ///
  /// In pt, this message translates to:
  /// **'O endereço não existe ou o projeto não está disponível.'**
  String get routeNotFoundMessage;

  /// Título quando o identificador da rota não corresponde a um projeto disponível.
  ///
  /// In pt, this message translates to:
  /// **'Projeto não encontrado'**
  String get projectNotFoundTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
