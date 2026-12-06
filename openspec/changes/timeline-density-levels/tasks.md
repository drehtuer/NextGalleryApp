# Tasks

## 1. Grouping granularity (TODO 5.2)

- [ ] 1.1 Grouping granularity enum (`Day`, `Month`, `Year`) for pinch-to-change density (optional, behind setting). Tests.
  * Note: Not done: optional, and it would need its own layout per level and a setting.
- [ ] 1.2 `TimelineIndex` per level: rows, headers and rail labels for Month and Year, from the existing day counts. Tests per level.
- [ ] 1.3 Setting in `UserSettings` and `SettingsRepository`, off by default, with its switch in the settings screen. Tests.
- [ ] 1.4 `TimelineViewModel` and `TimelineUiState`: the granularity and the events that change it; Day while the setting is off. Tests per event.
- [ ] 1.5 `TimelineScreen`: layout per level and the pinch gesture; the position stays on the same date when the level changes. Compose UI tests: pinch changes the level, the date rail shows the labels of the level.
- [ ] 1.6 Design the layout and wording of the Month and Year levels and add them to DESIGN.adoc.
- [ ] 1.7 Update docs – ARCHITECTURE.adoc (timeline index per level), DESIGN.adoc and README match code.
