# Local Loop iOS MVP UI Build Plan

## Locked Decisions

- Use native SwiftUI `TabView`.
- Use standard SwiftUI MVVM.
- Saved tab is hidden for MVP.
- Create a Saved placeholder view in code for future use.

## MVP App Shell

- Create `AppRootView` as the main app entry UI.
- Use native `TabView` with exactly 3 visible tabs:
  - Feed
  - Sources
  - Settings
- Keep each tab wrapped in its own `NavigationStack`.

## MVVM Structure

- Use `@Observable` view models.
- Views own view models with `@State`.
- Networking remains in `Networking/` and is consumed by view models only.
- Map network DTOs to UI-friendly models in feature view models when needed.

## Planned File Structure

- `Local Loop/Features/App/AppRootView.swift`
- `Local Loop/Features/Shared/AppTab.swift`
- `Local Loop/Features/Feed/FeedView.swift`
- `Local Loop/Features/Feed/FeedViewModel.swift`
- `Local Loop/Features/Sources/SourcesView.swift`
- `Local Loop/Features/Sources/SourcesViewModel.swift`
- `Local Loop/Features/Article/ArticleView.swift`
- `Local Loop/Features/Settings/SettingsView.swift`
- `Local Loop/Features/Settings/SettingsViewModel.swift`
- `Local Loop/Features/Saved/SavedPlaceholderView.swift` (not shown in MVP tabs)

## Screen Plan (from Pencil)

### 1) Feed

- Build header area + category chips.
- Use existing card components for featured + list articles.
- Wire to backend feed via view model.
- Include loading, empty, error, and pull-to-refresh states.
- Navigate to `ArticleView` on article tap.

### 2) Sources

- Fetch and display source list grouped by source kind.
- Use `SourceRow` component with toggle controls.
- Persist per-source enabled state using `@AppStorage`.

### 3) Article

- Build simple detail view from selected feed item.
- Keep native back/share behavior.

### 4) Settings

- Use existing settings row components.
- Persist basic settings with `@AppStorage`:
  - text size
  - open links behavior
  - refresh interval
  - show images

### 5) Saved (Hidden in MVP)

- Create `SavedPlaceholderView`.
- Do not include a Saved tab item in `TabView` for MVP.

## Execution Order

1. Build app shell with 3 visible tabs (Saved hidden).
2. Implement Feed tab with live backend wiring.
3. Implement Sources tab with grouped sections and persisted toggles.
4. Add article navigation and detail view.
5. Implement Settings view and persistence.
6. Add hidden Saved placeholder file for future activation.

## MVP Acceptance Criteria

- Native tab bar shows only Feed, Sources, Settings.
- Feed fetches and renders backend data.
- Article tap navigates to detail view.
- Sources list loads and toggles persist.
- Settings options persist basic values.
- Saved placeholder exists in code but is not visible in the tab bar.
