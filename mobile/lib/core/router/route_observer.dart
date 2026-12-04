import 'package:material_ui/material_ui.dart';

/// 书架 / 文件夹页共用的路由观察者。
///
/// 用途只有一个：任何页面压到它们上面（回收站、我的仓库、设置、卡片集详情……）时，
/// 立刻退出编辑态。页面自己逐个给跳转按钮加「先退出编辑态」容易漏，用这个一次覆盖。
///
/// 注册在 `core/router/app_router.dart` 的 `observers` 里。
final RouteObserver<ModalRoute<void>> shelfRouteObserver = RouteObserver<ModalRoute<void>>();
