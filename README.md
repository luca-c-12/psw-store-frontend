# PSW Store – Frontend

Web client of **PSW Store**, a demo e-commerce with a product catalogue and **timed auctions**. Built with Flutter Web and Material 3.

University project for **Piattaforme Software per Applicazioni su Web** (*Software Platforms for Web Applications*)<br>
**A.Y.&nbsp;2025/2026** · Computer Engineering · **University of Calabria** (Italy)

> **Backend (Spring Boot, PostgreSQL, Keycloak):** [psw-store-backend](https://github.com/luca-c-12/psw-store-backend)

![Catalogue](docs/catalogue.png)

| Auction | Admin area |
|---|---|
| ![Auction](docs/auction.png) | ![Admin area](docs/admin.png) |

<p>
  <img src="docs/mobile-catalogue.png" width="240" alt="Catalogue on a phone">
  <img src="docs/mobile-cart.png" width="240" alt="Cart on a phone">
  <img src="docs/mobile-auction.png" width="240" alt="Auction on a phone">
</p>

Nothing is really sold. The interface is in Italian. Product images come from [DummyJSON](https://dummyjson.com).

## Contents

[Features](#features) · [Tech stack](#tech-stack) · [Getting started](#getting-started) · [Architecture](#architecture) · [Directory tree](#directory-tree) · [How it works](#how-it-works) · [Tests](#tests) · [Known limitations](#known-limitations)

## Features

| Tab | Visible to | Content |
|---|---|---|
| **Catalogo** | Everyone | Search by name, brand and category, product pages, reviews |
| **Aste** | Everyone | Running and scheduled auctions, bid history, bidding (customers only) |
| **Carrello** | Guests, customers | Cart and checkout. The guest cart is merged at login |
| **Accedi** | Guests | Login and registration on Keycloak |
| **Profilo** | Customers | Balance, address, orders, reviews, bids, account deactivation |
| **Admin** | Administrators | Products, auctions, orders, users |

After a page reload the user is still logged in, on the same tab, page and search filters. The layout adapts to phones.

## Tech stack

| Area | Technology |
|---|---|
| Framework | Flutter 3.35 or later (Dart 3.9), web target |
| UI | Material 3 |
| HTTP | `http` |
| Authentication | Keycloak, OpenID Connect authorization code flow with PKCE (`crypto` for SHA-256) |
| Browser storage | `shared_preferences` (localStorage), `sessionStorage` through `dart:js_interop` |
| Other packages | `flutter_localizations`, `url_launcher` |

## Getting started

**Requirements:** Flutter 3.35 or later, Chrome, and the [backend](https://github.com/luca-c-12/psw-store-backend) running (it also starts Keycloak and the database).

```bash
git clone https://github.com/luca-c-12/psw-store-frontend.git
cd psw-store-frontend
flutter pub get
flutter run -d chrome --web-port 4200
```

**Port 4200 is required:** backend (CORS) and Keycloak (redirect URI) accept no other origin.

| Role | Email | Password |
|---|---|---|
| Customer | `cliente@demo.it` | `demo1234` |
| Administrator | `admin@demo.it` | `demo1234` |

Before ordering or bidding, the customer must top up the balance and enter an address in *Profilo*.

- `flutter run -d chrome` uses a temporary profile, so stored data is lost when it closes. To keep it, use `-d web-server` and open http://localhost:4200 in your browser.
- `flutter build web` creates the release build in `build/web`.
- Server addresses, realm and client id are in `lib/model/support/Constants.dart`.

## Architecture

```mermaid
flowchart TB
    subgraph UI["UI"]
        P["pages"] --> W["widgets"]
    end
    subgraph M["model"]
        MO["Model<br/>singleton, ChangeNotifier"] --> RM["RestManager"]
        MO --> O["objects"]
    end
    P -- "calls" --> MO
    MO -. "notifies" .-> P
    RM -- "REST + JWT :8080" --> BE["Spring Boot backend"]
    RM -- "tokens :8180" --> K["Keycloak"]
```

- **`Model`** holds the shared state (login, cart, profile) and is the pages' only access to the servers. As a `ChangeNotifier`, it notifies them of changes (*Observer* pattern).
- **`RestManager`** handles every HTTP request: it adds the token, turns error responses into an `ErroreApi` with the server's message, and reports a `401` so the session can be closed.
- **`AzioniPagina`** is a mixin whose `esegui` method wraps each asynchronous action with progress indicator and error message.
- **`objects`** contains the classes built from the JSON responses.

## Directory tree

```text
psw-store-frontend/
├── docs/                            Screenshots used in this README
├── lib/
│   ├── main.dart                    Entry point: reads Keycloak's reply, then starts the app
│   ├── UI/
│   │   ├── App.dart                 Theme and localisation
│   │   ├── Percorsi.dart            Routes that can be reopened after a reload
│   │   ├── aspects/                 Text styles
│   │   ├── pages/
│   │   │   ├── Layout.dart          App bar and tabs
│   │   │   ├── Catalogo.dart        Catalogue
│   │   │   ├── DettaglioProdotto.dart   Product page and reviews
│   │   │   ├── Aste.dart            Auction list
│   │   │   ├── DettaglioAsta.dart   Auction page and bids
│   │   │   ├── CarrelloPagina.dart  Cart and checkout
│   │   │   ├── LogIn.dart           Login and registration buttons
│   │   │   ├── Profilo.dart         Profile
│   │   │   ├── Storico.dart         Orders, reviews and bids of the customer
│   │   │   └── Admin.dart           Admin area
│   │   └── widgets/                 Reusable widgets, buttons and dialogs
│   └── model/
│       ├── Model.dart               Shared state and API calls
│       ├── managers/RestManager.dart    HTTP layer
│       ├── objects/                 Data classes
│       └── support/                 Constants, formatting, browser access, saved position
├── test/                            Unit tests
├── web/                             HTML page, icons, manifest
├── analysis_options.yaml            Linter rules
└── pubspec.yaml                     Dependencies
```

## How it works

### Login with PKCE

The user types the password on Keycloak's page, so the app never sees it.

```mermaid
sequenceDiagram
    actor U as User
    participant A as App
    participant K as Keycloak
    participant B as Backend
    U->>A: Accedi
    A->>A: generate state and code_verifier
    A->>K: redirect with state and SHA-256 of the verifier
    U->>K: email and password
    K->>A: redirect back with a one-time code and state
    A->>A: check state
    A->>K: code and code_verifier
    K->>A: access token and refresh token
    A->>B: requests with the access token
```

A web app cannot keep a client secret, because its code is public. PKCE uses a random verifier for each login instead: a stolen code is useless without it. `state` ensures that the reply belongs to a login started by this app.

### Session and page reload

- Tokens are kept **in memory only**, and the access token is renewed shortly before it expires. The browser stores just a flag saying that a session was active.
- After a reload, if the flag is set, the app asks Keycloak for new tokens with `prompt=none`, which relies on Keycloak's session cookie and shows no login page. If that session has ended, the user continues as a guest.
- `Posizione` saves tab, open pages and filters in `sessionStorage`, separately for each browser tab.

### Cart, checkout and account

- **Guest cart:** stored in `localStorage` and sent to `/carrello/merge` at login. Quantities are added to the customer's cart, up to the available stock, and the local copy is removed.
- **Checkout:** the app sends the cart exactly as displayed, prices included. If something has changed, the backend refuses the order and the cart is reloaded for the customer to check.
- **Deactivated account:** at login the user is asked whether to reactivate it.

## Tests

`flutter test` covers price formatting and the parsing of typed amounts. `flutter analyze` reports no issues.

## Known limitations

- There are no widget or integration tests yet.
- Bids are not pushed in real time: the auction page has a refresh button.
- Server addresses are constants in the code and use plain HTTP, for local development only.
- Only the web target is supported.
