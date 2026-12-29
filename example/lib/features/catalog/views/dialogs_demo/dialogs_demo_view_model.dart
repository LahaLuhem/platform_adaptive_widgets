import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons, TimeOfDay;
import 'package:minted_chronology/minted_chronology.dart' show DateConstants;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:pmvvm/pmvvm.dart';

import '/features/catalog/data/enums/alert_actions.dart';
import '/features/catalog/widgets/grocery_list.dart';
import '/features/catalog/widgets/required_text_form.dart';

/// Triggers for the dialog, sheet and picker showcase, plus the args their knobs set. The toast, choices,
/// date and time buttons keep the last result they got, so it can be shown on them.
final class DialogsDemoViewModel() extends ViewModel {
  var _alertTitle = 'Discard changes?';
  var _alertMessage = 'Your edits will be lost.';
  var _alertActions = AlertActions.confirm;
  var _confirmLabel = 'Discard';
  var _confirmActionKind = PlatformActionKind.discard;
  var _shouldDismissDialogOnBarrierTap = true;
  var _shouldOfferUndo = true;
  var _isUndone = false;
  String? _draftOutcome;
  Date? _selectedDate;
  TimeOfDay? _selectedTime;

  String get alertTitle => _alertTitle;

  String get alertMessage => _alertMessage;

  AlertActions get alertActions => _alertActions;

  String get confirmLabel => _confirmLabel;

  PlatformActionKind get confirmActionKind => _confirmActionKind;

  bool get shouldDismissDialogOnBarrierTap => _shouldDismissDialogOnBarrierTap;

  bool get shouldOfferUndo => _shouldOfferUndo;

  bool get isUndone => _isUndone;

  String? get draftOutcome => _draftOutcome;

  Date? get selectedDate => _selectedDate;

  TimeOfDay? get selectedTime => _selectedTime;

  void onAlertTitleChanged(String value) {
    _alertTitle = value;
    notifyListeners();
  }

  void onAlertMessageChanged(String value) {
    _alertMessage = value;
    notifyListeners();
  }

  void onAlertActionsChanged(AlertActions value) {
    _alertActions = value;
    notifyListeners();
  }

  void onConfirmLabelChanged(String value) {
    _confirmLabel = value;
    notifyListeners();
  }

  void onConfirmActionKindChanged(PlatformActionKind value) {
    _confirmActionKind = value;
    notifyListeners();
  }

  void onBarrierDismissibleToggled({required bool value}) {
    _shouldDismissDialogOnBarrierTap = value;
    notifyListeners();
  }

  void onUndoToggled({required bool value}) {
    _shouldOfferUndo = value;
    notifyListeners();
  }

  Future<void> onShowSheetPressed() async {
    final nameRequiredText = RequiredText();
    final saved = await openPlatformSheet<String>(
      context: context,
      appBarBuilder: (context) => PlatformAppBar(
        title: const Text('New list'),
        primaryAction: PlatformBarAction(
          label: 'Save',
          requiredInput: nameRequiredText.requiredInput,
          onPressed: () => Navigator.maybeOf(context)?.pop(nameRequiredText.text),
        ),
      ),
      unsavedChanges: PlatformUnsavedChanges(
        hasChanges: () => nameRequiredText.isIn,
        message: 'Discard this list?',
        discardLabel: 'Discard List',
      ),
      useSafeArea: true,
      builder: (_) => RequiredTextForm(
        requiredText: nameRequiredText,
        label: 'Name',
        errorText: 'Name the list',
      ),
    );
    // Safe right away: the sheet's widgets are gone by now.
    nameRequiredText.dispose();
    // Every way out but Save returns null, so only Save gets a toast.
    if (saved == null || !context.mounted) return;
    await showPlatformToast(context: context, message: 'Saved: $saved');
  }

  Future<void> onShowGroceryListPressed({required bool shouldEnable}) async {
    final isDeleted = await openPlatformSheet<bool>(
      context: context,
      appBarBuilder: (_) => const PlatformAppBar(title: Text('Groceries')),
      useSafeArea: true,
      builder: (_) => GroceryList(shouldEnableDelete: shouldEnable),
    );
    if (isDeleted == null || !context.mounted) return;
    await onDeleteListPressed();
  }

  Future<void> onShowSharingPressed() async {
    final emailRequiredText = RequiredText();
    final email = await openPlatformSheet<String>(
      context: context,
      appBarBuilder: (_) => const PlatformAppBar(title: Text('Share list')),
      useSafeArea: true,
      builder: (context) => PlatformBottomActions(
        primaryAction: .debounced(
          label: 'Continue',
          requiredInput: emailRequiredText.requiredInput,
          onPressed: () async {
            // A fake slow lookup, so the spinner shows.
            await Future<void>.delayed(const Duration(seconds: 2));
            if (context.mounted) Navigator.maybeOf(context)?.pop(emailRequiredText.text);
          },
        ),
        secondaryAction: PlatformBottomAction(
          label: 'Not Now',
          onPressed: () => Navigator.maybeOf(context)?.pop(),
        ),
        child: RequiredTextForm(
          requiredText: emailRequiredText,
          label: 'Email',
          errorText: 'Enter an email',
          keyboardType: .emailAddress,
        ),
      ),
    );
    emailRequiredText.dispose();
    if (email == null || !context.mounted) return;
    await showPlatformToast(context: context, message: 'Next step for $email');
  }

  Future<void> onShowRawDialogPressed() => openPlatformRawDialog(
    context: context,
    barrierDismissible: _shouldDismissDialogOnBarrierTap,
    builder: (_) => const Center(
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        spacing: 16,
        children: [
          // iOS's only way out once barrierDismissible is off.
          PlatformCloseButton(),
          Text('A raw dialog. The package adds no card here.'),
        ],
      ),
    ),
  );

  Future<void> onShowFullscreenDialogPressed() async {
    final titleRequiredText = RequiredText();
    final saved = await openPlatformFullscreenDialog<String>(
      context: context,
      appBarBuilder: (context) => PlatformAppBar(
        title: const Text('New event'),
        primaryAction: PlatformBarAction.debounced(
          label: 'Save',
          transitionBuilder: AnimatedSwitcher.defaultTransitionBuilder,
          requiredInput: titleRequiredText.requiredInput,
          onPressed: () async {
            // A fake slow save, so the spinner shows.
            await Future<void>.delayed(const Duration(seconds: 2));
            if (context.mounted) Navigator.maybeOf(context)?.pop(titleRequiredText.text);
          },
        ),
      ),
      useSafeArea: true,
      builder: (_) => RequiredTextForm(
        requiredText: titleRequiredText,
        label: 'Title',
        errorText: 'Give the event a title',
      ),
    );
    // Safe right away: the dialog's widgets are gone by now.
    titleRequiredText.dispose();
    // The bar's close button returns null, so only Save gets a toast.
    if (saved == null || !context.mounted) return;
    await showPlatformToast(context: context, message: 'Saved: $saved');
  }

  Future<void> onShowAlertDialogPressed() => switch (_alertActions) {
    .acknowledge => showPlatformAcknowledge(
      context: context,
      title: _alertTitle,
      message: _alertMessage.isEmpty ? null : _alertMessage,
    ),
    .confirm => showPlatformConfirm(
      context: context,
      title: _alertTitle,
      message: _alertMessage,
      confirmLabel: _confirmLabel,
      actionKind: _confirmActionKind,
    ),
  };

  Future<void> onShowToastPressed() {
    _isUndone = false;
    notifyListeners();

    return showPlatformToast(
      context: context,
      message: 'Draft deleted',
      action: _shouldOfferUndo
          ? PlatformToastAction(
              label: 'Undo',
              onPressed: () {
                _isUndone = true;
                notifyListeners();
              },
            )
          : null,
    );
  }

  Future<void> onShowRawBottomSheetPressed() => openPlatformRawModalBottomSheet(
    context: context,
    builder: (_) => const SafeArea(
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Padding(padding: .all(8), child: PlatformCloseButton()),
          Padding(
            padding: .all(24),
            child: Text('A raw bottom sheet. The package adds no surface on Cupertino.'),
          ),
        ],
      ),
    ),
  );

  Future<void> onShowChoicesPressed() async {
    _draftOutcome = await showPlatformChoices(
      context: context,
      title: 'Unsent draft',
      choices: {
        PlatformChoice.icon(
          value: 'saved',
          label: 'Save Draft',
          actionKind: .normal,
          materialIcon: const Icon(Icons.drafts_outlined),
        ),
        PlatformChoice.icon(
          value: 'deleted',
          label: 'Delete Draft',
          actionKind: .delete,
          materialIcon: const Icon(Icons.delete_outline),
        ),
        // No icon, to show its label still lines up with the others.
        const PlatformChoice(value: 'kept', label: 'Keep Editing', actionKind: .normal),
      },
    );
    notifyListeners();
  }

  Future<void> onShareListPressed() => showPlatformToast(context: context, message: 'List shared');

  Future<void> onPrintPressed() => showPlatformToast(context: context, message: 'List printed');

  Future<void> onDeleteListPressed() =>
      showPlatformToast(context: context, message: 'List deleted');

  Future<void> onShowDatePickerPressed() async {
    final picked = await showPlatformDatePicker(
      context: context,
      firstDate: DateConstants.min,
      lastDate: Date.now().tryAddDays(365)!,
    );
    if (picked == null) return;

    _selectedDate = picked;
    notifyListeners();
  }

  Future<void> onShowTimePickerPressed() async {
    final picked = await showPlatformTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked == null) return;

    _selectedTime = picked;
    notifyListeners();
  }
}
