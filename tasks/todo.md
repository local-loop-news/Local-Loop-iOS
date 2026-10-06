# RevenueCat migration (ships as 1.2.0)

Branch: `revenuecat-migration` (off `main` at v1.1.0). 1.1.0 (StoreKit 2) is already submitted.

Decisions: donations stay consumable; anonymous RC users; offerings-based loading;
custom UI kept (no RevenueCatUI); API keys committed (public SDK keys), split by `#if DEBUG`.

- [x] Phase 0: Dashboard setup (user): app, .p8 key, products, `supporter` entitlement, `default` offering, Test Store
- [x] Phase 1: `RevenueCatConfig`, configure before `AppState` in `Local_LoopApp.init()`
- [x] Phase 2: Rework `SupportStore` (offerings, purchase(package:), restore, customerInfoStream)
- [x] Phase 3: `SupportSheetView` Product -> Package; subscription-specific restore copy
- [x] Phase 4: `SupportPurchasing` protocol + mock, previews, unit tests
- [x] Phase 5: Cleanup (`LocalLoop.storekit` removed, RevenueCatUI unlinked, dead `import RevenueCat` dropped from `SupportStore`; App Privacy answers still outstanding - user)
- [ ] Release: `./scripts/bump minor` -> 1.2.0 (4), archive, TestFlight sandbox test

## Review
Phase 1: Debug + Release simulator builds succeed.

Phase 2: SupportStore on RevenueCat; Debug + Release builds succeed; no StoreKit references remain in Swift sources. SupportSheetView got the mechanical Product->Package swap (needed to compile).

Phase 3: added Package.productID accessor; restore UI reworded to "Restore Subscription" (donations are consumables and are not restorable). Debug + Release build.

Phase 4: SupportPurchasing protocol (app-level SupportProduct/outcome types) + RevenueCatSupportPurchasing + MockSupportPurchasing; SupportStore and SupportSheetView no longer import RevenueCat; AppState.preview() used by previews (fixes SettingsView preview); 16 SupportStoreTests pass; Debug + Release build.

Phase 4 follow-up: fixed `$supportStore` binding misuse in `SupportSheetView` (was reading `donationProducts`/`subscriptionProducts` through `@Bindable`, causing "setter is inaccessible" + `Binding<String>` Equatable errors); replaced the bottom `safeAreaInset` status banner with `.alert(item:)`; success copy now branches donation vs subscription via `successAlert(for:)`; dropped `RevenueCatUI` and the dead `import RevenueCat`; deleted `LocalLoop.storekit`. Test Store initially returned no offerings until products were registered and attached to the `default` offering.

Phase 5: RevenueCatUI unlinked from the target (`RevenueCatUI*` schemes remain because they belong to the `purchases-ios-spm` package itself); `LocalLoop.storekit` deleted; `import RevenueCat` removed from `SupportStore`. Debug simulator build succeeds. App Privacy answers in App Store Connect are still outstanding.
