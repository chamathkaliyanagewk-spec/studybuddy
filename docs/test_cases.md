# Test cases

Run each test on your emulator or phone, then fill in the **Actual result**,
**Status** and **Screenshot** columns yourself. Do not copy "Expected" into
"Actual" without running the test - you may be asked about it in the viva.

| ID | Feature | Steps | Expected result | Actual result | Status | Screenshot |
|----|---------|-------|-----------------|---------------|--------|------------|
| TC01 | Register | Open Register, fill all fields with a new email, tap Register | Account is created and the Decks tab opens | | | |
| TC02 | Register validation | Enter "abc" as email and a 3-character password | Red messages: valid email / at least 6 characters | | | |
| TC03 | Login | Log out, then log in with the same account | Decks tab opens | | | |
| TC04 | Login error | Log in with a wrong password | "Incorrect email or password." is shown | | | |
| TC05 | Create deck | Tap New deck, enter a title, tap Create deck | Deck appears at the top of the list | | | |
| TC06 | Deck validation | Tap Create deck with an empty title | "Title is required" | | | |
| TC07 | Edit deck | Deck menu > Edit, change the title, save | New title shown in the list | | | |
| TC08 | Search deck | Type part of a deck title in the search box | Only matching decks are listed | | | |
| TC09 | Add card | Open a deck, tap Add card, fill both fields, save | Card appears in the deck, status "New" | | | |
| TC10 | Edit card | Tap a card, change the answer, save | Updated answer shown | | | |
| TC11 | Delete card | Card menu > Delete > confirm | Card disappears | | | |
| TC12 | Study mode | Tap Study this deck, flip a card, tap Got it | Next card shown, status saved as Known | | | |
| TC13 | Dashboard | Open the Progress tab after studying | Mastery % and per-deck bars match the card statuses | | | |
| TC14 | Offline create | Turn on airplane mode, add a card | Offline banner shown, card appears with a cloud icon | | | |
| TC15 | Offline sync | Turn airplane mode off, wait a few seconds | Banner disappears, cloud icon disappears, card visible in Firebase console | | | |
| TC16 | Offline restart | In airplane mode, close and reopen the app | Decks and cards are still visible | | | |
| TC17 | Delete deck | Deck menu > Delete > confirm | Deck and its cards are removed | | | |
| TC18 | Log out | Profile > Log out > confirm | Login screen is shown | | | |

## Automated tests

Run `flutter test`. These cover models, validators, statistics, the study
session logic and the flip-card widget.
