# TODO

## Planned Fix: app reinstall should start from zero (no old files)
- [ ] Inspect current storage logic (GetStorage key: `files`).
- [ ] Update `HomeController.loadFiles()` to: 
  - [ ] remove entries whose `path` does not exist on filesystem
  - [ ] persist cleaned storage back to GetStorage (`box.write('files', ...)`)
  - [ ] ensure demo files only show when there are no real files.
- [ ] Update `clearAll()` and/or `clearDemoData()` consistency if needed.
- [ ] Run `flutter analyze` and `flutter test` (if available).

