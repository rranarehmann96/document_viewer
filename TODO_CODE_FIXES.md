# TODO_CODE_FIXES.md

## Step 1: Unify DocumentModel
- [ ] Update HomeController to import the single model: lib/app/modules/models/document_model.dart
- [ ] Update HomeView to import/use the single model
- [ ] Update FileCard to import/use the single model
- [ ] Search for any other imports pointing to lib/app/modules/home/models/document_model.dart and fix them

## Step 2: Fix ConvertController imports
- [ ] Correct relative imports for HomeController and DocumentModel

## Step 3: Fix analysis_options.yaml
- [ ] Remove missing include: package:flutter_lints/flutter.yaml (or add dependency)

## Step 4: Re-run checks
- [ ] flutter pub get
- [ ] flutter analyze (ensure 0 errors)
- [ ] flutter test (optional)

