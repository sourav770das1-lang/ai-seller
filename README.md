# AI Seller — Android Starter

This is a Flutter starter app for an AI-assisted Amazon Seller listing workflow.

## Included
- Android-friendly dashboard UI
- Natural-language bulk command input
- Demo parser for commands such as:
  `Create listings for 10 Money Plant products and 5 Aloe Vera products`
- Listing draft preview and approval state
- Demo-only status dashboard

## Important
This starter does **not** connect to Amazon and does not publish listings.
Before real publishing, implement a secure backend and Amazon SP-API authorization.
Never store Amazon passwords, LWA client secrets, refresh tokens, or AI API keys in the mobile app.

## Create the Flutter project
Install Flutter and Android Studio, then run:

```bash
flutter create ai_seller
```

Replace the generated `lib/main.dart` with the `lib/main.dart` in this package.

Run:

```bash
cd ai_seller
flutter run
```

No extra Flutter packages are required for this prototype.

## Next production steps
1. Add a backend (FastAPI or Node.js).
2. Add secure user authentication.
3. Store credentials/tokens only on the backend using a secrets manager.
4. Implement Amazon SP-API OAuth/LWA authorization according to Amazon's current requirements.
5. Validate each product against the correct Amazon marketplace, category, product type, required attributes, compliance rules, and existing catalog matches.
6. Require seller review before submitting listing data.
7. Add audit logs, retries, idempotency, and clear error reporting.
