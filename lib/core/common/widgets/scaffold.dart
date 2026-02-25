import 'package:flutter/rendering.dart';
import 'package:vfoods/core/common/widgets/top_appbar_widgets/user_appbar.dart';
import 'package:vfoods/core/helpers/exports.dart';

// ignore: must_be_immutable
class AppScaffold extends StatelessWidget {
  AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.drawer,
    this.backgroundColor,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.leftSideWidget,
    this.isShowAppBar = true,
    this.isUserApp = false,
    this.resizeToAvoidBottomInset = true,
    this.showBackButton,
  });
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? leftSideWidget;
  final Widget? drawer;
  final Color? backgroundColor;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool isShowAppBar;
  final bool resizeToAvoidBottomInset;
  final bool? showBackButton;
  bool isUserApp = false;

  @override
  Widget build(BuildContext context) {
    isUserApp = Get.find<DashboardController>().prmData != null;
    final currentRoute = Get.currentRoute.split('?').first;

    final isMainRoute = AppConstants.mainRoutes.contains(currentRoute);

    return PopScope(
      canPop: isUserApp,
      onPopInvoked: (didPop) {
        if (didPop) return;

        if (Navigator.canPop(context)) {
          Navigator.pop(context);
          return;
        }

        SystemNavigator.pop();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate responsive breakpoints based on actual screen width
          final isMobile = constraints.maxWidth < 700;
          final isDesktop = constraints.maxWidth >= 700;

          return Scaffold(
            resizeToAvoidBottomInset: resizeToAvoidBottomInset,
            appBar: appBar ??
                (isMobile && isShowAppBar
                    ? AppBar(
                        backgroundColor: AppColors.white,
                        surfaceTintColor: Colors.transparent,
                        elevation: 2,
                        shadowColor: Colors.black.withOpacity(0.1),
                        iconTheme:
                            const IconThemeData(color: AppColors.primary),
                        automaticallyImplyLeading: isUserApp,
                        leading: (!isUserApp)
                            ? Builder(
                                builder: (context) => IconButton(
                                  icon: const Icon(Icons.menu),
                                  onPressed: () =>
                                      Scaffold.of(context).openDrawer(),
                                ),
                              )
                            : null,
                        title: isUserApp
                            ? const UserHeaderWidget()
                            : AdminHeaderWidget(
                                isMobile: true,
                                showBackButton: showBackButton ?? !isMainRoute,
                              ),
                      )
                    : null),
            drawer: !isUserApp
                ? (drawer ??
                    const SizedBox(
                      width: 230,
                      child: Drawer(
                        child: LeftMenuDrawer(),
                      ),
                    ))
                : null,
            backgroundColor: backgroundColor,
            body: NotificationListener<ScrollNotification>(
              onNotification: (scrollNotification) {
                // Only hide keyboard when user drags to scroll,
                // NOT when keyboard opens and causes a layout/scroll shift.
                if (scrollNotification is ScrollStartNotification &&
                    scrollNotification.dragDetails != null) {
                  Helpers.hideKeyboard();
                }
                return false;
              },
              child: SafeArea(
                child: Builder(
                  builder: (ctx) => Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerDown: (event) {
                      // Hit-test the render tree at the tap position to check
                      // whether the user is tapping inside a TextField/TextFormField.
                      // This runs BEFORE focus is transferred, so it's reliable on
                      // all platforms (Android, iOS, Web, Desktop).
                      final renderBox = ctx.findRenderObject() as RenderBox?;
                      if (renderBox == null) return;

                      final result = BoxHitTestResult();
                      final localPos = renderBox.globalToLocal(event.position);
                      renderBox.hitTest(result, position: localPos);

                      final hitsTextField =
                          result.path.any((e) => e.target is RenderEditable);

                      if (!hitsTextField) {
                        FocusManager.instance.primaryFocus?.unfocus();
                      }
                    },
                    child: Row(
                      children: [
                        (isDesktop && !isUserApp)
                            ? leftSideWidget ?? const LeftMenuDrawer()
                            : const SizedBox.shrink(),
                        Expanded(child: body),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            floatingActionButton: floatingActionButton,
            bottomNavigationBar: bottomNavigationBar,
          );
        },
      ),
    );
  }
}
