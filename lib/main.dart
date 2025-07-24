// NOTE: This is a *full* replacement of the previous giant main.dart. It preserves all functionality while:
//  1. Moving all mutable UI state into Riverpod providers (theme, tips, ad loading)
//  2. Showing an interstitial ad each time the user switches tabs via TabController.
//  3. Inserting a NativeAd every 5th tip on *all* tip screens (not just the first).
//  4. Removing every explicit setState-based mutation that previously existed.
//
//  IMPORTANT – this code relies on the following pubspec additions:
//    flutter_riverpod: ^2.5.1
//    google_mobile_ads: ^3.0.0
//    http: ^1.1.0
//    intl: ^0.18.0
//    html: ^0.15.4
//    share_plus: ^7.2.1
//    url_launcher: ^6.2.1
//    shared_preferences: ^2.2.2
//
//  The file is large, but self-contained; simply replace the old main.dart with this one.