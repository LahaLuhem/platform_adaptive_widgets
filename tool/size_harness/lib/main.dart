// CI builds this for Android and iOS, and tool/check_size_regression.dart fails a build that keeps too much of
// the other look, or any of its icons. So everything public that picks a look belongs here.

import 'package:material_ui/material_ui.dart';
import 'package:minted_chronology/minted_chronology.dart' show DateConstants;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

void main() => runApp(const _App());

class _App extends StatelessWidget {
  const _App();

  @override
  // Not `MaterialApp`, whose Material would sit in an iOS build and hide what a widget brings there.
  Widget build(BuildContext context) => PlatformApp(home: PlatformScaffold(body: _Surfaces()));
}

class _Surfaces extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView(
    children: [
      // The widgets pick their look in PlatformWidgetBase.
      PlatformButton(onPressed: () {}, emphasis: .medium, child: const Text('platform button')),
      PlatformButton.iconOnly(
        onPressed: () {},
        emphasis: .low,
        icon: Icon(PlatformIcons.share),
        label: 'share',
      ),
      // A glyph, and below, `undo`, whose Cupertino arm is a copy rather than the catalog's icon.
      Icon(PlatformGlyphs.chevronForward),
      // Its name on iOS is Material's word.
      const PlatformCloseButton(),
      const PlatformProgressBar(value: 0.3, semanticsLabel: 'progress bar'),
      const PlatformLoadingIndicator(semanticsLabel: 'loading'),
      const PlatformLoadingIndicator(semanticsLabel: 'loading photo', isOverContent: true),
      PlatformMenuPicker<int>(
        items: Iterable<int>.generate(kCupertinoMenuPickerLargeItemCountThreshold + 1).toSet(),
        onSelected: (_) {},
      ),
      PlatformSingleSelectList<int>(
        options: const {1, 2},
        selected: 1,
        label: (option) => '$option',
        onChanged: (_) {},
        header: 'single select',
      ),
      PlatformMultiSelectList<int>(
        options: const {1, 2},
        selected: const {1},
        label: (option) => '$option',
        onChanged: (_) {},
        header: 'multi select',
      ),
      // Menu hand-overs: functions in a default that build upstream widgets, one in a Material record.
      const PlatformTextField(label: 'text field'),
      PlatformSearchBar(onChanged: (_) {}),
      // The delete reaches the confirm's own top-level switch.
      PlatformActionsMenu(
        builder: (_, onPressed) =>
            PlatformButton(onPressed: onPressed, emphasis: .low, child: const Text('actions menu')),
        actions: {
          PlatformMenuAction.normal(label: 'share', onPressed: () {}),
          PlatformMenuAction.delete(label: 'delete', confirmMessage: 'sure?', onPressed: () {}),
        },
      ),

      PlatformActionTile.delete(
        label: 'delete',
        confirmMessage: 'sure?',
        icon: Icon(PlatformIcons.delete),
        onPressed: () {},
      ),

      // From here on, each picks its look in a switch of its own. This one's guard reaches the confirm's
      // too, and its debounced button the spinner's.
      PlatformButton(
        onPressed: () => openPlatformSheet<void>(
          context: context,
          appBarBuilder: (_) => PlatformAppBar(
            title: const Text('title'),
            primaryAction: PlatformBarAction(label: 'save', onPressed: () {}),
          ),
          unsavedChanges: PlatformUnsavedChanges(
            hasChanges: () => true,
            message: 'discard?',
            discardLabel: 'discard',
          ),
          builder: (_) => PlatformBottomActions(
            primaryAction: .debounced(label: 'continue', onPressed: () async {}),
            secondaryAction: PlatformBottomAction(label: 'not now', onPressed: () {}),
            child: const Text('sheet'),
          ),
        ),
        emphasis: .low,
        child: const Text('sheet'),
      ),

      PlatformButton(
        onPressed: () => openPlatformRawDialog<void>(
          context: context,
          // Not platform widgets: one in a closure stays in the other platform's build and hides a leak
          // of the same widgets.
          materialBuilder: (_) => const Text('m'),
          cupertinoBuilder: (_) => const Text('c'),
        ),
        emphasis: .low,
        child: const Text('raw dialog'),
      ),

      // smooth_sheets on Cupertino.
      PlatformButton(
        onPressed: () => openPlatformRawModalBottomSheet<void>(
          context: context,
          builder: (_) => const Text('r'),
        ),
        emphasis: .low,
        child: const Text('raw sheet'),
      ),

      // Its bar builds both kinds of action.
      PlatformButton(
        onPressed: () => openPlatformFullscreenDialog<void>(
          context: context,
          appBarBuilder: (_) => PlatformAppBar(
            title: const Text('title'),
            actions: [
              PlatformBarAction(label: 'undo', icon: Icon(PlatformIcons.undo), onPressed: () {}),
            ],
            primaryAction: PlatformBarAction(label: 'save', onPressed: () {}),
          ),
          builder: (_) => const Text('page'),
        ),
        emphasis: .low,
        child: const Text('fullscreen dialog'),
      ),

      // Through the alert's switch.
      PlatformButton(
        onPressed: () => showPlatformConfirm(
          context: context,
          title: 'title',
          message: 'message',
          confirmLabel: 'confirm',
          actionKind: .discard,
        ),
        emphasis: .low,
        child: const Text('confirm'),
      ),

      PlatformButton(
        onPressed: () => showPlatformToast(
          context: context,
          message: 'hi',
          action: PlatformToastAction(label: 'undo', onPressed: () {}),
        ),
        emphasis: .low,
        child: const Text('toast'),
      ),

      PlatformButton(
        onPressed: () => showPlatformDatePicker(
          context: context,
          firstDate: DateConstants.min,
          lastDate: DateConstants.max,
          initialDate: Date.now(),
        ),
        emphasis: .low,
        child: const Text('date'),
      ),

      PlatformButton(
        onPressed: () => showPlatformTimePicker(
          context: context,
          initialTime: const TimeOfDay(hour: 12, minute: 0),
        ),
        emphasis: .low,
        child: const Text('time'),
      ),

      // The const choice would keep the icon on iOS if the 2 shared a class.
      PlatformButton(
        onPressed: () => showPlatformChoices(
          context: context,
          choices: {
            PlatformChoice.icon(
              value: 1,
              label: 'save',
              actionKind: .normal,
              materialIcon: const Icon(Icons.save),
            ),
            const PlatformChoice(value: 2, label: 'delete', actionKind: .delete),
          },
        ),
        emphasis: .low,
        child: const Text('choices'),
      ),

      // As an app does it.
      switch (designLanguage) {
        .material => const Text('material'),
        .cupertino => const Text('cupertino'),
      },
    ],
  );
}
