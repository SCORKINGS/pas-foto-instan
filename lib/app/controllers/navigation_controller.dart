import 'package:get/get.dart';

/// Controls top-level navigation tabs: Home, History, Profile.
class NavigationController extends GetxController {
  final RxInt currentIndex = 0.obs;

  void changeTab(int index) {
    if (index == currentIndex.value) return;
    currentIndex.value = index;
  }

  void openHome() => currentIndex.value = 0;
  void openHistory() => currentIndex.value = 1;
  void openProfile() => currentIndex.value = 2;
}
