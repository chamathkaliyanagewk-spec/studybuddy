# StudyBuddy architecture

These diagrams are written in Mermaid. GitHub shows them as pictures.
You can also paste the code into https://mermaid.live and export a PNG for your report.

## 1. Layers (MVVM)

```mermaid
flowchart TD
    V["Views (screens and widgets)<br/>lib/views, lib/widgets"]
    VM["View models (ChangeNotifier)<br/>lib/viewmodels"]
    S["Services<br/>lib/services"]
    M["Models<br/>lib/models"]
    FB[("Firebase<br/>Auth + Cloud Firestore")]

    V -- "context.watch / context.read (Provider)" --> VM
    VM -- "calls" --> S
    S -- "reads / writes" --> FB
    FB -- "snapshots (streams)" --> S
    S -- "Deck, FlashCard" --> VM
    M -. "used by" .-> VM
    M -. "used by" .-> S
    VM -- "notifyListeners()" --> V
```

## 2. Data model in Firestore

```mermaid
erDiagram
    USER ||--o{ DECK : owns
    DECK ||--o{ CARD : contains

    USER {
        string uid
        string email
        string displayName
    }
    DECK {
        string id
        string title
        string description
        timestamp createdAt
        timestamp updatedAt
    }
    CARD {
        string id
        string deckId
        string question
        string answer
        string status
        timestamp lastReviewedAt
        timestamp createdAt
        timestamp updatedAt
    }
```

Paths: `users/{uid}/decks/{deckId}` and `users/{uid}/cards/{cardId}`.
A card stores the `deckId` of its deck. Security rules are in `firestore.rules`.

## 3. Online / offline data flow

```mermaid
sequenceDiagram
    actor U as Student
    participant UI as Screen
    participant VM as CardViewModel
    participant FS as FirestoreService
    participant C as Local cache (Firestore SDK)
    participant S as Firestore server

    U->>UI: Save card (phone is OFFLINE)
    UI->>VM: createCard()
    VM->>FS: createCard()
    FS->>C: write saved locally and queued
    C-->>FS: snapshot (hasPendingWrites = true)
    FS-->>VM: card list with pendingSync = true
    VM-->>UI: card shown with cloud icon
    Note over FS: Server never answers, so after 2 s<br/>the service stops waiting and the UI continues

    U->>U: Phone gets internet again
    C->>S: queued write is sent automatically
    S-->>C: write confirmed
    C-->>FS: snapshot (hasPendingWrites = false)
    FS-->>VM: card list with pendingSync = false
    VM-->>UI: cloud icon disappears
```

## 4. Conflict handling

| Situation | What happens |
|---|---|
| Two devices edit **different fields** of one card | Both changes are kept, because the app uses `update()` with only the changed fields. |
| Two devices edit the **same field** | **Last write wins.** The write that reaches the server last overwrites the other. `updatedAt` is set by the server. |
| A card is edited on one device and deleted on another | The edit fails with `not-found`. The app shows: "That item no longer exists..." |
| Deck deleted while cards are open | The deck screen shows "Deck not found". Cards of deleted decks are ignored on the dashboard. |

## 5. Navigation

```mermaid
flowchart LR
    L[Login] <--> R[Register]
    L --> H
    subgraph H [Home tabs]
        D[Decks] --- P[Progress] --- PR[Profile]
    end
    D --> DD[Deck detail]
    D --> DF[Deck form]
    DD --> CF[Card form]
    DD --> ST[Study mode]
    DD --> DF
```
