// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get navDaily => 'Visão Diária';

  @override
  String get navProjects => 'Projetos';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navDrawings => 'Desenhos';

  @override
  String get navSettings => 'Configurações';

  @override
  String get goToProjects => 'Ir para Projetos';

  @override
  String get search => 'Buscar';

  @override
  String get menu => 'Menu';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirmDelete => 'Confirmar exclusão';

  @override
  String get deleteProject => 'Excluir projeto';

  @override
  String get breadcrumbOverview => 'Visão Geral';

  @override
  String get backToProjects => 'Voltar para Projetos';

  @override
  String loadBoardError(String error) {
    return 'Erro ao carregar board: $error';
  }

  @override
  String get newTaskTitle => 'Nova tarefa';

  @override
  String get taskTitleHint => 'Título da tarefa';

  @override
  String get importMarkdownTooltip => 'Importar .md';

  @override
  String get importingMarkdown => 'Importando arquivo...';

  @override
  String get untitledTask => 'Sem título';

  @override
  String get checklistSectionTitle => 'Checklist';

  @override
  String get create => 'Criar';

  @override
  String get renameColumnTitle => 'Renomear coluna';

  @override
  String get columnNameHint => 'Nome da coluna';

  @override
  String get save => 'Salvar';

  @override
  String get deleteColumnTitle => 'Excluir coluna';

  @override
  String deleteColumnWithTasks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tarefas',
      one: 'tarefa',
    );
    return 'A coluna \"$name\" tem $count $_temp0. Excluir a coluna apaga essas tarefas junto — essa ação não pode ser desfeita.';
  }

  @override
  String deleteColumnConfirm(String name) {
    return 'Tem certeza que quer excluir a coluna \"$name\"? Essa ação não pode ser desfeita.';
  }

  @override
  String get delete => 'Excluir';

  @override
  String get addTask => '+ Adicionar tarefa';

  @override
  String get rename => 'Renomear';

  @override
  String get goodMorning => 'Bom dia!';

  @override
  String get today => 'Hoje';

  @override
  String get tasksLabel => 'tarefas';

  @override
  String get completedLabel => 'concluídas';

  @override
  String get pendingLabel => 'pendentes';

  @override
  String get myProjects => 'Meus Projetos';

  @override
  String get newProject => 'Novo projeto';

  @override
  String get boardNameHint => 'Nome do board';

  @override
  String percentComplete(int percent) {
    return '$percent% completo';
  }

  @override
  String get newSubProject => 'Novo subprojeto';

  @override
  String get addSubProjectTooltip => 'Adicionar subprojeto';

  @override
  String get subProjectNameHint => 'Nome do subprojeto';

  @override
  String get deleteProjectTooltip => 'Excluir projeto';

  @override
  String get deleteProjectConfirmTitle => 'Excluir projeto?';

  @override
  String deleteProjectConfirmBody(String name) {
    return 'Isso vai apagar \"$name\" e todas as colunas e tarefas dele. Essa ação não pode ser desfeita.';
  }

  @override
  String errorLabel(String error) {
    return 'Erro: $error';
  }

  @override
  String todayHeader(String date) {
    return 'Hoje — $date';
  }

  @override
  String taskCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas',
      one: '$count tarefa',
    );
    return '$_temp0';
  }

  @override
  String get overdueLabel => 'Atrasada';

  @override
  String get recentActivity => 'Atividade recente';

  @override
  String get comingSoon => 'Em breve.';

  @override
  String get dueDateLabel => 'Data de Vencimento';

  @override
  String get labelsSectionTitle => 'Labels';

  @override
  String get descriptionSectionTitle => 'Descrição';

  @override
  String get descriptionPlaceholder => 'Adicionar descrição mais detalhada...';

  @override
  String get descriptionHint =>
      'Dica: pressione Enter para novo parágrafo, Shift+Enter para quebra de linha.';

  @override
  String get expandDescription => 'Expandir descrição';

  @override
  String get collapseDescription => 'Recolher descrição';

  @override
  String get editTable => 'Editar tabela';

  @override
  String get editTableHint =>
      'Uma linha por linha da tabela, células separadas por \"|\" — a primeira linha é o cabeçalho.';

  @override
  String get editCodeBlock => 'Editar bloco de código';

  @override
  String get codeLanguageLabel => 'Linguagem';

  @override
  String get commentsSectionTitle => 'Comentários e atividade';

  @override
  String get commentHint => 'Escrever um comentário...';

  @override
  String get editedLabel => '(editado)';

  @override
  String get edit => 'Editar';

  @override
  String get checklistsTitle => 'Checklists';

  @override
  String get addChecklist => '+ Adicionar checklist';

  @override
  String get addChecklistDialogTitle => 'Adicionar checklist';

  @override
  String get titleHint => 'Título';

  @override
  String get addItemDialogTitle => 'Adicionar item';

  @override
  String get itemHint => 'Item';

  @override
  String get add => 'Adicionar';

  @override
  String get addAnItem => 'Adicionar um item';

  @override
  String get addCover => '+ Adicionar capa';

  @override
  String get changeSubProjectImageTooltip => 'Trocar imagem';

  @override
  String get removeSubProjectImageTooltip => 'Remover imagem';

  @override
  String get searchLabelsHint => 'Buscar labels';

  @override
  String get createNewLabel => 'Criar uma nova label';

  @override
  String get titleFieldLabel => 'Título';

  @override
  String get selectColor => 'Selecionar uma cor';

  @override
  String get customColor => 'Cor personalizada';

  @override
  String get useColor => 'Usar esta cor';

  @override
  String get addColumnDialogTitle => 'Adicionar coluna';

  @override
  String get addColumnSlotLabel => '+ Adicionar coluna';

  @override
  String get dropToDelete => 'Solte para excluir';

  @override
  String get dragHereToDelete => 'Arraste aqui para excluir';

  @override
  String get drawingsWebOnly => 'Desenhos só funciona na versão Web.';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get languageSection => 'Idioma';

  @override
  String get themeSection => 'Tema';

  @override
  String get languagePtBr => 'Português (Brasil)';

  @override
  String get languageEnUs => 'English (US)';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeSystem => 'Sistema';
}
