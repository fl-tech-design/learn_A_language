import '../l10n/app_localizations.dart';
import '../models/app_models.dart';

/// Liefert den lokalisierten Titel einer [WordCategory] anhand ihres l10n-Keys.
String wordCategoryTitle(AppLocalizations l10n, WordCategory category) {
  switch (category.titleKey) {
    case 'catFirstVerbs':
      return l10n.catFirstVerbs;
    case 'catGrpAlltag':
      return l10n.catGrpAlltag;
    case 'catGrpMovement':
      return l10n.catGrpMovement;
    case 'catGrpLearning':
      return l10n.catGrpLearning;
    case 'catGrpWork':
      return l10n.catGrpWork;
    case 'catGrpEnjoy':
      return l10n.catGrpEnjoy;
    case 'catGrpSize':
      return l10n.catGrpSize;
    case 'catGrpQuality':
      return l10n.catGrpQuality;
    case 'catGrpState':
      return l10n.catGrpState;
    case 'catGrpSenses':
      return l10n.catGrpSenses;
    case 'catGrpFeelings':
      return l10n.catGrpFeelings;
    default:
      return category.id;
  }
}

/// Liefert den lokalisierten Titel einer [WordCollection].
String wordCollectionTitle(AppLocalizations l10n, WordCollection collection) {
  switch (collection.titleKey) {
    case 'catFirstVerbs':
      return l10n.catFirstVerbs;
    case 'catMoreVerbs':
      return l10n.catMoreVerbs;
    case 'catAdjectives':
      return l10n.catAdjectives;
    default:
      return collection.id;
  }
}

/// Liefert den lokalisierten Titel einer Überkategorie (Dach-Ebene).
String wordTopCategoryTitle(AppLocalizations l10n, CourseTopCategory top) {
  switch (top.titleKey) {
    case 'catVerbs':
      return l10n.catVerbs;
    case 'catAdjectives':
      return l10n.catAdjectives;
    default:
      return top.id;
  }
}

/// Kurz-Label mit den Zählern einer Kategorie, z. B. "3 neu · 2 fällig ·
/// 1 gelernt".
String categoryCountLabel(AppLocalizations l10n, CategoryCounts c) {
  return '${c.newCount} ${l10n.labNewShort} · '
      '${c.dueCount} ${l10n.labDueShort} · '
      '${c.learnedCount} ${l10n.labLearnedShort}';
}
