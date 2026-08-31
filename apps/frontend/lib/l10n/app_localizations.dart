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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @navDaily.
  ///
  /// In pt, this message translates to:
  /// **'Visão Diária'**
  String get navDaily;

  /// No description provided for @navProjects.
  ///
  /// In pt, this message translates to:
  /// **'Projetos'**
  String get navProjects;

  /// No description provided for @navHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get navHistory;

  /// No description provided for @navDrawings.
  ///
  /// In pt, this message translates to:
  /// **'Desenhos'**
  String get navDrawings;

  /// No description provided for @navSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get navSettings;

  /// No description provided for @goToProjects.
  ///
  /// In pt, this message translates to:
  /// **'Ir para Projetos'**
  String get goToProjects;

  /// No description provided for @search.
  ///
  /// In pt, this message translates to:
  /// **'Buscar'**
  String get search;

  /// No description provided for @menu.
  ///
  /// In pt, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @confirmDelete.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar exclusão'**
  String get confirmDelete;

  /// No description provided for @deleteProject.
  ///
  /// In pt, this message translates to:
  /// **'Excluir projeto'**
  String get deleteProject;

  /// No description provided for @breadcrumbOverview.
  ///
  /// In pt, this message translates to:
  /// **'Visão Geral'**
  String get breadcrumbOverview;

  /// No description provided for @backToProjects.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para Projetos'**
  String get backToProjects;

  /// No description provided for @loadBoardError.
  ///
  /// In pt, this message translates to:
  /// **'Erro ao carregar board: {error}'**
  String loadBoardError(String error);

  /// No description provided for @newTaskTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nova tarefa'**
  String get newTaskTitle;

  /// No description provided for @taskTitleHint.
  ///
  /// In pt, this message translates to:
  /// **'Título da tarefa'**
  String get taskTitleHint;

  /// No description provided for @importMarkdownTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Importar .md'**
  String get importMarkdownTooltip;

  /// No description provided for @importingMarkdown.
  ///
  /// In pt, this message translates to:
  /// **'Importando arquivo...'**
  String get importingMarkdown;

  /// No description provided for @untitledTask.
  ///
  /// In pt, this message translates to:
  /// **'Sem título'**
  String get untitledTask;

  /// No description provided for @checklistSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Checklist'**
  String get checklistSectionTitle;

  /// No description provided for @create.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get create;

  /// No description provided for @renameColumnTitle.
  ///
  /// In pt, this message translates to:
  /// **'Renomear coluna'**
  String get renameColumnTitle;

  /// No description provided for @columnNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome da coluna'**
  String get columnNameHint;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @deleteColumnTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir coluna'**
  String get deleteColumnTitle;

  /// No description provided for @deleteColumnWithTasks.
  ///
  /// In pt, this message translates to:
  /// **'A coluna \"{name}\" tem {count} {count, plural, one{tarefa} other{tarefas}}. Excluir a coluna apaga essas tarefas junto — essa ação não pode ser desfeita.'**
  String deleteColumnWithTasks(String name, int count);

  /// No description provided for @deleteColumnConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Tem certeza que quer excluir a coluna \"{name}\"? Essa ação não pode ser desfeita.'**
  String deleteColumnConfirm(String name);

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Excluir'**
  String get delete;

  /// No description provided for @addTask.
  ///
  /// In pt, this message translates to:
  /// **'+ Adicionar tarefa'**
  String get addTask;

  /// No description provided for @rename.
  ///
  /// In pt, this message translates to:
  /// **'Renomear'**
  String get rename;

  /// No description provided for @goodMorning.
  ///
  /// In pt, this message translates to:
  /// **'Bom dia!'**
  String get goodMorning;

  /// No description provided for @today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get today;

  /// No description provided for @tasksLabel.
  ///
  /// In pt, this message translates to:
  /// **'tarefas'**
  String get tasksLabel;

  /// No description provided for @completedLabel.
  ///
  /// In pt, this message translates to:
  /// **'concluídas'**
  String get completedLabel;

  /// No description provided for @pendingLabel.
  ///
  /// In pt, this message translates to:
  /// **'pendentes'**
  String get pendingLabel;

  /// No description provided for @myProjects.
  ///
  /// In pt, this message translates to:
  /// **'Meus Projetos'**
  String get myProjects;

  /// No description provided for @newProject.
  ///
  /// In pt, this message translates to:
  /// **'Novo projeto'**
  String get newProject;

  /// No description provided for @boardNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome do board'**
  String get boardNameHint;

  /// No description provided for @percentComplete.
  ///
  /// In pt, this message translates to:
  /// **'{percent}% completo'**
  String percentComplete(int percent);

  /// No description provided for @newSubProject.
  ///
  /// In pt, this message translates to:
  /// **'Novo subprojeto'**
  String get newSubProject;

  /// No description provided for @addSubProjectTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar subprojeto'**
  String get addSubProjectTooltip;

  /// No description provided for @subProjectNameHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome do subprojeto'**
  String get subProjectNameHint;

  /// No description provided for @deleteProjectTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Excluir projeto'**
  String get deleteProjectTooltip;

  /// No description provided for @deleteProjectConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Excluir projeto?'**
  String get deleteProjectConfirmTitle;

  /// No description provided for @deleteProjectConfirmBody.
  ///
  /// In pt, this message translates to:
  /// **'Isso vai apagar \"{name}\" e todas as colunas e tarefas dele. Essa ação não pode ser desfeita.'**
  String deleteProjectConfirmBody(String name);

  /// No description provided for @errorLabel.
  ///
  /// In pt, this message translates to:
  /// **'Erro: {error}'**
  String errorLabel(String error);

  /// No description provided for @todayHeader.
  ///
  /// In pt, this message translates to:
  /// **'Hoje — {date}'**
  String todayHeader(String date);

  /// No description provided for @taskCountLabel.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, one{{count} tarefa} other{{count} tarefas}}'**
  String taskCountLabel(int count);

  /// No description provided for @overdueLabel.
  ///
  /// In pt, this message translates to:
  /// **'Atrasada'**
  String get overdueLabel;

  /// No description provided for @recentActivity.
  ///
  /// In pt, this message translates to:
  /// **'Atividade recente'**
  String get recentActivity;

  /// No description provided for @comingSoon.
  ///
  /// In pt, this message translates to:
  /// **'Em breve.'**
  String get comingSoon;

  /// No description provided for @dueDateLabel.
  ///
  /// In pt, this message translates to:
  /// **'Data de Vencimento'**
  String get dueDateLabel;

  /// No description provided for @labelsSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Labels'**
  String get labelsSectionTitle;

  /// No description provided for @descriptionSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Descrição'**
  String get descriptionSectionTitle;

  /// No description provided for @descriptionPlaceholder.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar descrição mais detalhada...'**
  String get descriptionPlaceholder;

  /// No description provided for @descriptionHint.
  ///
  /// In pt, this message translates to:
  /// **'Dica: pressione Enter para novo parágrafo, Shift+Enter para quebra de linha.'**
  String get descriptionHint;

  /// No description provided for @expandDescription.
  ///
  /// In pt, this message translates to:
  /// **'Expandir descrição'**
  String get expandDescription;

  /// No description provided for @collapseDescription.
  ///
  /// In pt, this message translates to:
  /// **'Recolher descrição'**
  String get collapseDescription;

  /// No description provided for @editTable.
  ///
  /// In pt, this message translates to:
  /// **'Editar tabela'**
  String get editTable;

  /// No description provided for @editTableHint.
  ///
  /// In pt, this message translates to:
  /// **'Uma linha por linha da tabela, células separadas por \"|\" — a primeira linha é o cabeçalho.'**
  String get editTableHint;

  /// No description provided for @editCodeBlock.
  ///
  /// In pt, this message translates to:
  /// **'Editar bloco de código'**
  String get editCodeBlock;

  /// No description provided for @codeLanguageLabel.
  ///
  /// In pt, this message translates to:
  /// **'Linguagem'**
  String get codeLanguageLabel;

  /// No description provided for @commentsSectionTitle.
  ///
  /// In pt, this message translates to:
  /// **'Comentários e atividade'**
  String get commentsSectionTitle;

  /// No description provided for @commentHint.
  ///
  /// In pt, this message translates to:
  /// **'Escrever um comentário...'**
  String get commentHint;

  /// No description provided for @editedLabel.
  ///
  /// In pt, this message translates to:
  /// **'(editado)'**
  String get editedLabel;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @checklistsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Checklists'**
  String get checklistsTitle;

  /// No description provided for @addChecklist.
  ///
  /// In pt, this message translates to:
  /// **'+ Adicionar checklist'**
  String get addChecklist;

  /// No description provided for @addChecklistDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar checklist'**
  String get addChecklistDialogTitle;

  /// No description provided for @titleHint.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get titleHint;

  /// No description provided for @addItemDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar item'**
  String get addItemDialogTitle;

  /// No description provided for @itemHint.
  ///
  /// In pt, this message translates to:
  /// **'Item'**
  String get itemHint;

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get add;

  /// No description provided for @addAnItem.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar um item'**
  String get addAnItem;

  /// No description provided for @addCover.
  ///
  /// In pt, this message translates to:
  /// **'+ Adicionar capa'**
  String get addCover;

  /// No description provided for @changeSubProjectImageTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Trocar imagem'**
  String get changeSubProjectImageTooltip;

  /// No description provided for @removeSubProjectImageTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Remover imagem'**
  String get removeSubProjectImageTooltip;

  /// No description provided for @searchLabelsHint.
  ///
  /// In pt, this message translates to:
  /// **'Buscar labels'**
  String get searchLabelsHint;

  /// No description provided for @createNewLabel.
  ///
  /// In pt, this message translates to:
  /// **'Criar uma nova label'**
  String get createNewLabel;

  /// No description provided for @titleFieldLabel.
  ///
  /// In pt, this message translates to:
  /// **'Título'**
  String get titleFieldLabel;

  /// No description provided for @selectColor.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar uma cor'**
  String get selectColor;

  /// No description provided for @customColor.
  ///
  /// In pt, this message translates to:
  /// **'Cor personalizada'**
  String get customColor;

  /// No description provided for @useColor.
  ///
  /// In pt, this message translates to:
  /// **'Usar esta cor'**
  String get useColor;

  /// No description provided for @addColumnDialogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar coluna'**
  String get addColumnDialogTitle;

  /// No description provided for @addColumnSlotLabel.
  ///
  /// In pt, this message translates to:
  /// **'+ Adicionar coluna'**
  String get addColumnSlotLabel;

  /// No description provided for @dropToDelete.
  ///
  /// In pt, this message translates to:
  /// **'Solte para excluir'**
  String get dropToDelete;

  /// No description provided for @dragHereToDelete.
  ///
  /// In pt, this message translates to:
  /// **'Arraste aqui para excluir'**
  String get dragHereToDelete;

  /// No description provided for @drawingsWebOnly.
  ///
  /// In pt, this message translates to:
  /// **'Desenhos só funciona na versão Web.'**
  String get drawingsWebOnly;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @languageSection.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languageSection;

  /// No description provided for @themeSection.
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get themeSection;

  /// No description provided for @languagePtBr.
  ///
  /// In pt, this message translates to:
  /// **'Português (Brasil)'**
  String get languagePtBr;

  /// No description provided for @languageEnUs.
  ///
  /// In pt, this message translates to:
  /// **'English (US)'**
  String get languageEnUs;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get themeSystem;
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
