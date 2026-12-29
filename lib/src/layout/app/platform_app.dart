/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoApp;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import '/src/dialogs/internal/cupertino_toast_messenger.dart';
import '/src/foundation/platform_widget_base.dart';
import '/src/layout/app/platform_app_data.dart';

/// [MaterialApp] on Material, [CupertinoApp] on Cupertino.
///
/// What both take sits flat here. The rest is on [materialAppData] and [cupertinoAppData], like the
/// themes, since [ThemeData] and [CupertinoThemeData] have nothing in common.
///
/// For a router, like go_router's, use [PlatformApp.router].
///
/// Example:
/// {@example /example/lib/snippets/layout/app/platform_app_snippet.dart#platform_app}
class PlatformApp extends PlatformWidgetKeyedBase {
  /// A one-liner for the OS to show in the task switcher.
  final String? title;

  /// Builds [title] instead, when it needs localising.
  final GenerateAppTitle? onGenerateTitle;

  /// What the OS tints the app with, in the task switcher and the like.
  final Color? color;

  /// Overrides the device's own locale.
  final Locale? locale;

  /// Where the app's translations come from. Take [GlobalMaterialLocalizations.delegates] from material_ui,
  /// not the ones by that name in `flutter_localizations`, which the widgets here don't read.
  // Signature matching
  // ignore: avoid-dynamic
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Picks a locale from the device's ordered preference list.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Picks a locale from just the top preference.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// Which locales the app has translations for.
  final Iterable<Locale> supportedLocales;

  /// Debugging overlay, off by default.
  final bool showPerformanceOverlay;

  /// Debugging overlay, off by default.
  final bool checkerboardRasterCacheImages;

  /// Debugging overlay, off by default.
  final bool checkerboardOffscreenLayers;

  /// Debugging overlay, off by default.
  final bool showSemanticsDebugger;

  /// The "DEBUG" ribbon in the corner, on by default in debug builds.
  final bool debugShowCheckedModeBanner;

  /// App-wide key bindings, on top of Flutter's own. Yours win, and a [DoNothingIntent] turns one of
  /// Flutter's off.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// What those bindings do, on top of Flutter's own.
  final Map<Type, Action<Intent>>? actions;

  /// Turns on state restoration for the whole app.
  final String? restorationScopeId;

  /// App-wide scroll physics and overscroll look.
  final ScrollBehavior? scrollBehavior;

  /// Wraps every route, for chrome that outlives navigation.
  final TransitionBuilder? builder;

  /// Hears `NavigationNotification`s on their way up.
  final bool Function(NavigationNotification)? onNavigationNotification;

  /// Navigator routing only, `null` on [PlatformApp.router].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The first screen. Navigator routing only.
  final Widget? home;

  /// Navigator routing only.
  final Map<String, WidgetBuilder> routes;

  /// Navigator routing only.
  final String? initialRoute;

  /// Builds routes [routes] doesn't name. Navigator routing only.
  final RouteFactory? onGenerateRoute;

  /// Builds the whole starting stack rather than one route. Navigator routing only.
  // Signature matching
  // ignore: avoid-dynamic
  final List<Route<dynamic>> Function(String)? onGenerateInitialRoutes;

  /// Last resort when nothing else matches. Navigator routing only.
  final RouteFactory? onUnknownRoute;

  /// Navigator routing only.
  final List<NavigatorObserver> navigatorObservers;

  /// Router routing only, `null` on the default constructor.
  final RouteInformationProvider? routeInformationProvider;

  /// Turns a URL into your own route configuration. Router routing only.
  final RouteInformationParser<Object>? routeInformationParser;

  /// Turns that configuration back into a stack of pages. Router routing only.
  final RouterDelegate<Object>? routerDelegate;

  /// Bundles the other router pieces into one. Router routing only.
  final RouterConfig<Object>? routerConfig;

  /// Router routing only.
  final BackButtonDispatcher? backButtonDispatcher;

  /// Material-branch overrides: themes, and the scaffold messenger key.
  final MaterialAppData materialAppData;

  /// Cupertino-branch overrides: the theme.
  final CupertinoAppData cupertinoAppData;

  /// Which of the 2 constructors ran, and so which upstream app gets built.
  final bool _useRouter;

  /// Creates an app on navigator routing.
  const new({
    this.title,
    this.onGenerateTitle,
    this.color,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = kDefaultSupportedLocales,
    this.showPerformanceOverlay = kDefaultShowPerformanceOverlay,
    this.checkerboardRasterCacheImages = kDefaultCheckerboardRasterCacheImages,
    this.checkerboardOffscreenLayers = kDefaultCheckerboardOffscreenLayers,
    this.showSemanticsDebugger = kDefaultShowSemanticsDebugger,
    this.debugShowCheckedModeBanner = kDefaultDebugShowCheckedModeBanner,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior,
    this.builder,
    this.onNavigationNotification,
    this.navigatorKey,
    this.home,
    this.routes = const {},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.navigatorObservers = const [],
    this.materialAppData = const MaterialAppData(),
    this.cupertinoAppData = const CupertinoAppData(),
    super.widgetKey,
    super.key,
  }) : _useRouter = false,
       routeInformationProvider = null,
       routeInformationParser = null,
       routerDelegate = null,
       routerConfig = null,
       backButtonDispatcher = null;

  /// Creates an app on the declarative router API.
  const new router({
    this.title,
    this.onGenerateTitle,
    this.color,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = kDefaultSupportedLocales,
    this.showPerformanceOverlay = kDefaultShowPerformanceOverlay,
    this.checkerboardRasterCacheImages = kDefaultCheckerboardRasterCacheImages,
    this.checkerboardOffscreenLayers = kDefaultCheckerboardOffscreenLayers,
    this.showSemanticsDebugger = kDefaultShowSemanticsDebugger,
    this.debugShowCheckedModeBanner = kDefaultDebugShowCheckedModeBanner,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior,
    this.builder,
    this.onNavigationNotification,
    this.routeInformationProvider,
    this.routeInformationParser,
    this.routerDelegate,
    this.routerConfig,
    this.backButtonDispatcher,
    this.materialAppData = const MaterialAppData(),
    this.cupertinoAppData = const CupertinoAppData(),
    super.widgetKey,
    super.key,
  }) : _useRouter = true,
       navigatorKey = null,
       home = null,
       routes = const {},
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       navigatorObservers = const [];

  @override
  @protected
  @visibleForOverriding
  MaterialApp buildMaterial(BuildContext context) => _useRouter
      ? .router(
          key: widgetKey,
          routeInformationProvider: routeInformationProvider,
          routeInformationParser: routeInformationParser,
          routerDelegate: routerDelegate,
          routerConfig: routerConfig,
          backButtonDispatcher: backButtonDispatcher,
          onNavigationNotification: onNavigationNotification,
          builder: builder,
          title: title,
          onGenerateTitle: onGenerateTitle,
          color: color,
          locale: locale,
          localizationsDelegates: localizationsDelegates,
          localeListResolutionCallback: localeListResolutionCallback,
          localeResolutionCallback: localeResolutionCallback,
          supportedLocales: supportedLocales,
          showPerformanceOverlay: showPerformanceOverlay,
          checkerboardRasterCacheImages: checkerboardRasterCacheImages,
          checkerboardOffscreenLayers: checkerboardOffscreenLayers,
          showSemanticsDebugger: showSemanticsDebugger,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
          shortcuts: _allShortcuts,
          actions: _allActions,
          restorationScopeId: restorationScopeId,
          scrollBehavior: scrollBehavior,
          scaffoldMessengerKey: materialAppData.scaffoldMessengerKey,
          theme: materialAppData.theme,
          darkTheme: materialAppData.darkTheme,
          highContrastTheme: materialAppData.highContrastTheme,
          highContrastDarkTheme: materialAppData.highContrastDarkTheme,
          themeMode: materialAppData.themeMode,
          themeAnimationDuration: materialAppData.themeAnimationDuration,
          themeAnimationCurve: materialAppData.themeAnimationCurve,
          debugShowMaterialGrid: materialAppData.debugShowMaterialGrid,
          themeAnimationStyle: materialAppData.themeAnimationStyle,
        )
      : MaterialApp(
          key: widgetKey,
          navigatorKey: navigatorKey,
          home: home,
          routes: routes,
          initialRoute: initialRoute,
          onGenerateRoute: onGenerateRoute,
          onGenerateInitialRoutes: onGenerateInitialRoutes,
          onUnknownRoute: onUnknownRoute,
          navigatorObservers: navigatorObservers,
          onNavigationNotification: onNavigationNotification,
          builder: builder,
          title: title ?? const MaterialApp().title,
          onGenerateTitle: onGenerateTitle,
          color: color,
          locale: locale,
          localizationsDelegates: localizationsDelegates,
          localeListResolutionCallback: localeListResolutionCallback,
          localeResolutionCallback: localeResolutionCallback,
          supportedLocales: supportedLocales,
          showPerformanceOverlay: showPerformanceOverlay,
          checkerboardRasterCacheImages: checkerboardRasterCacheImages,
          checkerboardOffscreenLayers: checkerboardOffscreenLayers,
          showSemanticsDebugger: showSemanticsDebugger,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
          shortcuts: _allShortcuts,
          actions: _allActions,
          restorationScopeId: restorationScopeId,
          scrollBehavior: scrollBehavior,
          scaffoldMessengerKey: materialAppData.scaffoldMessengerKey,
          theme: materialAppData.theme,
          darkTheme: materialAppData.darkTheme,
          highContrastTheme: materialAppData.highContrastTheme,
          highContrastDarkTheme: materialAppData.highContrastDarkTheme,
          themeMode: materialAppData.themeMode,
          themeAnimationDuration: materialAppData.themeAnimationDuration,
          themeAnimationCurve: materialAppData.themeAnimationCurve,
          debugShowMaterialGrid: materialAppData.debugShowMaterialGrid,
          themeAnimationStyle: materialAppData.themeAnimationStyle,
        );

  @override
  @protected
  @visibleForOverriding
  CupertinoApp buildCupertino(BuildContext context) => _useRouter
      ? .router(
          key: widgetKey,
          routeInformationProvider: routeInformationProvider,
          routeInformationParser: routeInformationParser,
          routerDelegate: routerDelegate,
          routerConfig: routerConfig,
          backButtonDispatcher: backButtonDispatcher,
          onNavigationNotification: onNavigationNotification,
          builder: _buildWithToasts,
          title: title,
          onGenerateTitle: onGenerateTitle,
          color: color,
          locale: locale,
          localizationsDelegates: localizationsDelegates,
          localeListResolutionCallback: localeListResolutionCallback,
          localeResolutionCallback: localeResolutionCallback,
          supportedLocales: supportedLocales,
          showPerformanceOverlay: showPerformanceOverlay,
          checkerboardRasterCacheImages: checkerboardRasterCacheImages,
          checkerboardOffscreenLayers: checkerboardOffscreenLayers,
          showSemanticsDebugger: showSemanticsDebugger,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
          shortcuts: _allShortcuts,
          actions: _allActions,
          restorationScopeId: restorationScopeId,
          scrollBehavior: scrollBehavior,
          theme: cupertinoAppData.theme,
        )
      : CupertinoApp(
          key: widgetKey,
          navigatorKey: navigatorKey,
          home: home,
          routes: routes,
          initialRoute: initialRoute,
          onGenerateRoute: onGenerateRoute,
          onGenerateInitialRoutes: onGenerateInitialRoutes,
          onUnknownRoute: onUnknownRoute,
          navigatorObservers: navigatorObservers,
          onNavigationNotification: onNavigationNotification,
          builder: _buildWithToasts,
          title: title,
          onGenerateTitle: onGenerateTitle,
          color: color,
          locale: locale,
          localizationsDelegates: localizationsDelegates,
          localeListResolutionCallback: localeListResolutionCallback,
          localeResolutionCallback: localeResolutionCallback,
          supportedLocales: supportedLocales,
          showPerformanceOverlay: showPerformanceOverlay,
          checkerboardRasterCacheImages: checkerboardRasterCacheImages,
          checkerboardOffscreenLayers: checkerboardOffscreenLayers,
          showSemanticsDebugger: showSemanticsDebugger,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
          shortcuts: _allShortcuts,
          actions: _allActions,
          restorationScopeId: restorationScopeId,
          scrollBehavior: scrollBehavior,
          theme: cupertinoAppData.theme,
        );

  Widget _buildWithToasts(BuildContext _, Widget? child) =>
      CupertinoToastMessenger(appBuilder: builder, child: child);

  // Passed on alone, an app's own would replace Flutter's, and Tab would stop working. Spread first to
  // be tried first, and last to win a key Flutter spells the same.
  Map<ShortcutActivator, Intent>? get _allShortcuts {
    final shortcuts = this.shortcuts;

    return shortcuts == null ? null : {...shortcuts, ...WidgetsApp.defaultShortcuts, ...shortcuts};
  }

  Map<Type, Action<Intent>>? get _allActions {
    final actions = this.actions;

    return actions == null ? null : {...WidgetsApp.defaultActions, ...actions};
  }
}
