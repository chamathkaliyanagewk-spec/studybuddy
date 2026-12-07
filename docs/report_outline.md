# Report outline (matches the CW2 brief)

Use Times New Roman: headings 16 pt, sub-headings 14 pt, body 11 pt.
Write the report in your own words. If you used any AI help, add the
"Acknowledgement of Generative AI (GAI) Contribution" section at the end.

| Section | What to put in it | Where to find it in this project |
|---|---|---|
| 1. Introduction / project idea | Problem, target users, why flashcards, features list | README.md |
| 2. Application structure and data flow | Layer diagram, navigation diagram, data flow | docs/architecture.md (diagrams 1 and 5) |
| 3. Backend and data model | Firebase Auth + Firestore, collections, security rules | docs/architecture.md (diagram 2), firestore.rules |
| 4. CRUD operations | Short code snippets for create, read, update, delete | lib/services/firestore_service.dart |
| 5. Offline and online behaviour | Offline flow, sync, conflict handling, error handling | docs/architecture.md (diagrams 3 and 4), lib/services, lib/widgets/offline_banner.dart |
| 6. State management | Why Provider, how a screen listens to a view model | lib/app.dart, lib/viewmodels |
| 7. Custom widget | What FlashCardWidget does and why it is reusable | lib/widgets/flash_card_widget.dart |
| 8. UI/UX | Screenshots of every screen, colours, accessibility, error messages | your own screenshots |
| 9. Testing | Test table with results and screenshots, `flutter test` output | docs/test_cases.md |
| 10. Libraries used | firebase_core, firebase_auth, cloud_firestore, provider, connectivity_plus | pubspec.yaml |
| 11. Git history | Screenshot of `git log --oneline` and GitHub commits | your repository |
| 12. Issues and fixes | Real problems you met while building and how you fixed them | your own notes |
| 13. Conclusion, references (Harvard) | Summary, limits, future work | |
| Appendix A-E | Demo video, APK, repository, slides links | Google Drive / GitHub |
