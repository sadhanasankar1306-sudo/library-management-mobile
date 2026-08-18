# Library Management Flutter App - API Connected

This version connects the Flutter app to the Library Management REST API.

## 1. Install dependencies

```bash
flutter pub get
```

## 2. Local Android emulator

The default API URL is:

`http://10.0.2.2:10000`

This points from the Android emulator to port 10000 on your computer.

If your backend runs on another port, change `apiBaseUrl` in `lib/main.dart`.

## 3. After Render deployment

Replace:

`http://10.0.2.2:10000`

with your Render service URL, for example:

`https://your-library-api.onrender.com`

Do not add a trailing slash.

## Current API integration

- GET books
- Search books locally after loading API data
- POST borrowing request
- GET user's borrowed books
- Loading and connection error handling
