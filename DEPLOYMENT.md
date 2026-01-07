# Deployment Guide for vfoods

This project supports multiple environments (Dev, QA, and Production) using Flutter compile-time variables (`--dart-define`) and Firebase Hosting targets.

## Environment Configuration

The API URL is managed dynamically in `lib/core/helpers/constants.dart`:
- **Default (Dev)**: `https://dev-api.jarro.in`
- **QA**: `https://qa-api.jarro.in`
- **Production**: `https://api.jarro.in`

---

## Deployment Commands

### 1. Development (Default)
Deploys to the default `vfoods88` site.
```bash
# Build
flutter build web

# Deploy
firebase deploy --only hosting:dev
```

### 2. QA
Deploys to the `jarro-qa` site.
```bash
# Build with QA API
flutter build web --dart-define=BASE_URL=https://qa-api.jarro.in

# Deploy to QA site
firebase deploy --only hosting:qa
```

### 3. Production
Deploys to the `jarro-prod` site.
```bash
# Build with Production API
flutter build web --dart-define=BASE_URL=https://api.jarro.in

# Deploy to Production site
firebase deploy --only hosting:prod
```

---

## Configuration Files

- **[constants.dart](file:///Users/vineetsharma/jarro/vfoods/lib/core/helpers/constants.dart)**: Handles dynamic `baseUrl`.
- **[firebase.json](file:///Users/vineetsharma/jarro/vfoods/firebase.json)**: Defines hosting targets (`dev`, `qa`, `prod`).
- **[.firebaserc](file:///Users/vineetsharma/jarro/vfoods/.firebaserc)**: Maps targets to specific Firebase Hosting sites.

---

## Troubleshooting

### Firebase Site Not Found
If you get an error that a site like `jarro-qa` is not found, ensure it exists in your Firebase Console:
1. Go to **Hosting**.
2. Click **View all sites**.
3. Use **Add another site** to create the missing site with the exact name used in `.firebaserc`.
