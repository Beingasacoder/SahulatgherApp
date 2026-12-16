import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkerNavProvider extends ChangeNotifier {
  int index = 0;
  List<GlobalKey<NavigatorState>> keys =
      List.generate(4, (_) => GlobalKey<NavigatorState>());

  void attachKeys(List<GlobalKey<NavigatorState>> newKeys) {
    keys = newKeys;
  }

  void select(int i) {
    if (i == index) {
      // Pop to root of current tab if re-tapped
      keys[i].currentState?.popUntil((r) => r.isFirst);
    } else {
      index = i;
    }
    notifyListeners();
  }

  /// Handle Android hardware back button
  /// true = exit the app (pop root system)
  /// false = handled internally by popping active tab or navigating to tab 0
  bool handleBack() {
    final nav = keys[index].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      return false;
    }
    if (index != 0) {
      index = 0;
      notifyListeners();
      return false;
    }
    return true;
  }

  /// Open a nested screen inside a specific tab
  void openInTab(int tab, String route, {Object? args}) {
    index = tab;
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      keys[tab].currentState?.pushNamed(route, arguments: args);
    });
  }
}

final workerNavProvider = ChangeNotifierProvider<WorkerNavProvider>((ref) {
  return WorkerNavProvider();
});

/// Push a full-screen screen (without bottom navigation) using rootNavigator
void pushFull(BuildContext context, String route, {Object? args}) {
  Navigator.of(context, rootNavigator: true).pushNamed(route, arguments: args);
}
