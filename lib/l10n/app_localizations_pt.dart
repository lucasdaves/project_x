// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'ProjectX';

  @override
  String get actionSave => 'Salvar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionBack => 'Voltar';

  @override
  String get themeModeSystem => 'Seguir configuração do dispositivo';

  @override
  String get themeModeLight => 'Claro';

  @override
  String get themeModeDark => 'Escuro';

  @override
  String get languagePortuguese => 'Português (Brasil)';

  @override
  String get languageEnglish => 'Inglês';

  @override
  String get statusSuccess => 'Concluído';

  @override
  String get statusWarning => 'Atenção';

  @override
  String get statusError => 'Erro';

  @override
  String get statusInformation => 'Informação';

  @override
  String get navigationMenuOpen => 'Abrir navegação';

  @override
  String get navigationCollapse => 'Recolher navegação';

  @override
  String get navigationExpand => 'Expandir navegação';

  @override
  String get projectsTitle => 'Projetos';

  @override
  String get projectsSubtitle =>
      'Acompanhe as etapas e a situação de cada projeto.';

  @override
  String get projectsSearch => 'Buscar projetos';

  @override
  String projectsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projetos',
      one: '$count projeto',
      zero: 'Nenhum projeto',
    );
    return '$_temp0';
  }

  @override
  String get projectsEmpty => 'Não há projetos cadastrados.';

  @override
  String get projectsNoSearchResults => 'Nenhum projeto corresponde à busca.';

  @override
  String projectOpenNamed(String name) {
    return 'Abrir detalhes de $name';
  }

  @override
  String get projectDetailsTitle => 'Detalhes do projeto';

  @override
  String get projectBackToList => 'Voltar à lista de projetos';

  @override
  String get projectOverviewHeading => 'Visão geral';

  @override
  String get projectClientLabel => 'Cliente';

  @override
  String get projectNoClients => 'Nenhum cliente associado';

  @override
  String get projectClientNameUnavailable => 'Nome do cliente indisponível';

  @override
  String get projectDescriptionLabel => 'Descrição';

  @override
  String get projectNoDescription => 'Sem descrição informada';

  @override
  String get projectStagesHeading => 'Etapas do projeto';

  @override
  String projectStagesProgress(int completed, int total) {
    return '$completed de $total etapas concluídas';
  }

  @override
  String projectProgressSemantics(int percent) {
    return '$percent% concluído';
  }

  @override
  String get projectsLoading => 'Carregando projetos';

  @override
  String get projectsLoadError => 'Não foi possível carregar os projetos.';

  @override
  String get projectsRetry => 'Tentar novamente';

  @override
  String get projectProgressUnavailable =>
      'Progresso indisponível porque há etapas com status desconhecido.';

  @override
  String get projectStagesEmpty => 'Nenhuma etapa informada.';

  @override
  String get projectStatusOpen => 'Em aberto';

  @override
  String get projectStatusCompleted => 'Concluído';

  @override
  String get projectStatusRescinded => 'Contrato rescindido';

  @override
  String get projectStatusUnknown => 'Status desconhecido';

  @override
  String get projectStageCompleted => 'Concluída';

  @override
  String get projectStageInProgress => 'Em andamento';

  @override
  String get projectStagePending => 'Pendente';

  @override
  String get projectStageUnknown => 'Status indisponível';

  @override
  String get projectDemoNotice => 'Prévia de demonstração · conteúdo fictício';

  @override
  String get routeNotFoundTitle => 'Página não encontrada';

  @override
  String get routeNotFoundMessage =>
      'O endereço não existe ou o projeto não está disponível.';

  @override
  String get projectNotFoundTitle => 'Projeto não encontrado';
}
