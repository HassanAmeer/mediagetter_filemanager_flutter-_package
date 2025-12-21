<img src="https://github.com/HassanAmeer/mediagetter_filemanager_flutter_package/blob/main/screenshots/media_getter_banner.png?raw=true" width="100%">

# media_getter

- 🌍 updated by livedbs (Free Live Database, Storage)
- https://livedbs.web.app

A comprehensive Flutter plugin for accessing media and files on **Android** and **iOS** devices. It provides a simple, unified interface to retrieve images, videos, audio, documents, and other files, along with their metadata.

**Key Features:**
*   **Cross-Platform:** Works on Android and iOS.
*   **Unified API:** Simple methods to get what you need.
*   **Advanced Filtering:** Filter by date, limit results, sort order, and **keyword search**.
*   **Internal Permission Handling:** Automatically requests necessary permissions.

![demo](screenshots/demo.png)

## Features

- **Get All Images:** Fetch images with metadata.
- **Get All Videos:** Fetch videos with thumbnails/metadata.
- **Get All Audios:** Fetch audio files.
- **Get All Documents:** Fetch common document formats (PDF, DOC, XLS, PPT, TXT).
- **custom Files:** Fetch files by specific extensions.
- **Get DCIM/Camera Roll:** Access captured photos and videos.
- **Get Downloads:** Access the Downloads folder (Android) or Documents (iOS).
- **Search:** Search all media types by filename keyword.
- **Delete Files:** Delete files from storage (where supported).
- **Toasts:** Show native toast notifications (Android only).

## Platform Support

| Feature | Android | iOS |
| :--- | :---: | :---: |
| **All Media Getters** | ✅ | ✅ |
| **Keyword Search** | ✅ | ✅ |
| **File Deletion** | ✅ | ✅ |
| **Toasts** | ✅ | ❌ |

## Setup

### Android

Add the necessary permissions to your `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.example.your_app">

    <!-- Permissions for Android 12 and below -->
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />

    <!-- Permissions for Android 13+ -->
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
    <uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />
    <uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />

    <!-- Optional: For access to all files (requires special review on Play Store) -->
    <!-- <uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE" /> -->
</manifest>
```

### iOS

Add the following keys to your `ios/Runner/Info.plist`:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>This app requires access to the photo library to fetch and display photos and videos.</string>
```

## Usage

Import the package:

```dart
import 'package:media_getter/media_getter.dart';
```

Initialize the instance:

```dart
final mediaGetter = MediaGetter();
```

### 1. Get Images

```dart
// Get last 10 images containing "vacation" in the name
final images = await mediaGetter.getAllImages(
  limit: 10,
  keyword: "vacation",
  orderByDesc: true,
  fromDate: DateTime.now().subtract(const Duration(days: 30)),
);

for (var img in images) {
  print("Image: ${img.name}, Path: ${img.uri}");
}
```

### 2. Get Videos

```dart
final videos = await mediaGetter.getAllVideos();
```

### 3. Get Audio

```dart
final audios = await mediaGetter.getAllAudios();
```

### 4. Get Documents & Files

```dart
// Get PDF and Text files
final files = await mediaGetter.getAllFiles(
  fileExtensions: ['pdf', 'txt'],
  limit: 20
);

// OR use the convenience method for common docs
final docs = await mediaGetter.getAllDocuments();
```

### 5. Get DCIM (Camera Roll)

```dart
final dcimItems = await mediaGetter.getDCIM();
```

### 6. Get Downloads

```dart
final downloads = await mediaGetter.getDownloadFolderItems();
```

### 7. Other Actions

```dart
// Delete a file
bool deleted = await mediaGetter.deleteFile(filePath: "/path/to/file");

// Show Toast (Android only)
await mediaGetter.showToast("Files loaded!", length: ToastLength.short);
```

## Our Other Packages

<img src="screenshots/media_getter_banner.png">

- **[LiveDB](https://pub.dev/packages/livedb)**: A powerful local database with reactive streams.
- **[Media Link Generator](https://pub.dev/packages/media_link_generator)**: Generate direct download links for cloud storage.
- **[Contacts Getter](https://pub.dev/packages/contacts_getter)**: Access and manage device contacts.
- **[Timer Widget](https://pub.dev/packages/timer_widget)**: All-in-one timer/loading widget.
