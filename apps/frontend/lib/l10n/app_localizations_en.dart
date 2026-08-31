// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navDaily => 'Daily View';

  @override
  String get navProjects => 'Projects';

  @override
  String get navHistory => 'History';

  @override
  String get navDrawings => 'Drawings';

  @override
  String get navSettings => 'Settings';

  @override
  String get goToProjects => 'Go to Projects';

  @override
  String get search => 'Search';

  @override
  String get menu => 'Menu';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirmDelete => 'Confirm delete';

  @override
  String get deleteProject => 'Delete project';

  @override
  String get breadcrumbOverview => 'Overview';

  @override
  String get backToProjects => 'Back to Projects';

  @override
  String loadBoardError(String error) {
    return 'Error loading board: $error';
  }

  @override
  String get newTaskTitle => 'New task';

  @override
  String get taskTitleHint => 'Task title';

  @override
  String get importMarkdownTooltip => 'Import .md';

  @override
  String get importingMarkdown => 'Importing file...';

  @override
  String get untitledTask => 'Untitled';

  @override
  String get checklistSectionTitle => 'Checklist';

  @override
  String get create => 'Create';

  @override
  String get renameColumnTitle => 'Rename column';

  @override
  String get columnNameHint => 'Column name';

  @override
  String get save => 'Save';

  @override
  String get deleteColumnTitle => 'Delete column';

  @override
  String deleteColumnWithTasks(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tasks',
      one: 'task',
    );
    return 'The \"$name\" column has $count $_temp0. Deleting the column also deletes those tasks — this can\'t be undone.';
  }

  @override
  String deleteColumnConfirm(String name) {
    return 'Are you sure you want to delete the \"$name\" column? This can\'t be undone.';
  }

  @override
  String get delete => 'Delete';

  @override
  String get addTask => '+ Add task';

  @override
  String get rename => 'Rename';

  @override
  String get goodMorning => 'Good morning!';

  @override
  String get today => 'Today';

  @override
  String get tasksLabel => 'tasks';

  @override
  String get completedLabel => 'completed';

  @override
  String get pendingLabel => 'pending';

  @override
  String get myProjects => 'My Projects';

  @override
  String get newProject => 'New project';

  @override
  String get boardNameHint => 'Board name';

  @override
  String percentComplete(int percent) {
    return '$percent% complete';
  }

  @override
  String get newSubProject => 'New sub-project';

  @override
  String get addSubProjectTooltip => 'Add sub-project';

  @override
  String get subProjectNameHint => 'Sub-project name';

  @override
  String get deleteProjectTooltip => 'Delete project';

  @override
  String get deleteProjectConfirmTitle => 'Delete project?';

  @override
  String deleteProjectConfirmBody(String name) {
    return 'This will delete \"$name\" and all its columns and tasks. This can\'t be undone.';
  }

  @override
  String errorLabel(String error) {
    return 'Error: $error';
  }

  @override
  String todayHeader(String date) {
    return 'Today — $date';
  }

  @override
  String taskCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '$count task',
    );
    return '$_temp0';
  }

  @override
  String get overdueLabel => 'Overdue';

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get comingSoon => 'Coming soon.';

  @override
  String get dueDateLabel => 'Due Date';

  @override
  String get labelsSectionTitle => 'Labels';

  @override
  String get descriptionSectionTitle => 'Description';

  @override
  String get descriptionPlaceholder => 'Add a more detailed description...';

  @override
  String get descriptionHint =>
      'Tip: press Enter for a new paragraph, Shift+Enter for a line break.';

  @override
  String get expandDescription => 'Expand description';

  @override
  String get collapseDescription => 'Collapse description';

  @override
  String get editTable => 'Edit table';

  @override
  String get editTableHint =>
      'One table row per line, cells separated by \"|\" — the first line is the header.';

  @override
  String get editCodeBlock => 'Edit code block';

  @override
  String get codeLanguageLabel => 'Language';

  @override
  String get commentsSectionTitle => 'Comments and activity';

  @override
  String get commentHint => 'Write a comment...';

  @override
  String get editedLabel => '(edited)';

  @override
  String get edit => 'Edit';

  @override
  String get checklistsTitle => 'Checklists';

  @override
  String get addChecklist => '+ Add checklist';

  @override
  String get addChecklistDialogTitle => 'Add checklist';

  @override
  String get titleHint => 'Title';

  @override
  String get addItemDialogTitle => 'Add item';

  @override
  String get itemHint => 'Item';

  @override
  String get add => 'Add';

  @override
  String get addAnItem => 'Add an item';

  @override
  String get addCover => '+ Add cover';

  @override
  String get changeSubProjectImageTooltip => 'Change image';

  @override
  String get removeSubProjectImageTooltip => 'Remove image';

  @override
  String get searchLabelsHint => 'Search labels';

  @override
  String get createNewLabel => 'Create a new label';

  @override
  String get titleFieldLabel => 'Title';

  @override
  String get selectColor => 'Select a color';

  @override
  String get customColor => 'Custom color';

  @override
  String get useColor => 'Use this color';

  @override
  String get addColumnDialogTitle => 'Add column';

  @override
  String get addColumnSlotLabel => '+ Add column';

  @override
  String get dropToDelete => 'Drop to delete';

  @override
  String get dragHereToDelete => 'Drag here to delete';

  @override
  String get drawingsWebOnly => 'Drawings only work on the Web version.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageSection => 'Language';

  @override
  String get themeSection => 'Theme';

  @override
  String get languagePtBr => 'Português (Brasil)';

  @override
  String get languageEnUs => 'English (US)';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';
}
