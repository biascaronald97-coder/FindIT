# FindIT
<<<<<<< HEAD

FindIT is a campus lost-and-found app built with Flutter.

## Features

- Dashboard with lost/found report counts and recently reported items.
- Lost and found reports with a category, description, campus location, date,
  and optional gallery photo.
- Search and category/type filters for browsing reports.
- Item detail pages and locally saved claim requests with a pending status.
- A student name and contact profile stored on the device.

Reports, claims, profile details, and selected photos are stored locally on the
current device. This project has no configured Firebase project, sign-in
service, or shared backend, so reports are not visible to other students or
synchronized between devices. The profile is not an authenticated account.

## Run and build

```shell
flutter pub get
flutter run
flutter analyze
flutter build apk --release
```

The release APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.
=======
A lost and found app
>>>>>>> 157b6a393da053bb33d26cfce213f8f397cf9038
