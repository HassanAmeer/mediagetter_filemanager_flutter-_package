// You have generated a new plugin project without specifying the `--platforms`
// flag. A plugin project with no platform support was generated. To add a
// platform, run `flutter create -t plugin --platforms <platforms> .` under the
// same directory. You can also find a detailed instruction on how to add
// platforms in the `pubspec.yaml` at
// https://flutter.dev/to/pubspec-plugin-platforms.

import 'package:media_getter/models/audio_model.dart';
import 'package:media_getter/models/file_model.dart';
import 'package:media_getter/models/image_model.dart';
import 'package:media_getter/models/video_model.dart';
import 'package:permission_handler/permission_handler.dart';
import 'media_getter_platform_interface.dart';

export 'media_getter_platform_interface.dart' show ToastLength;

class MediaGetter {
  Future<String?> getPlatformVersion() {
    return MediaGetterPlatform.instance.getPlatformVersion();
  }

  // Helper to request strict permissions or at least check them.
  // Although the user mentioned "user only set the permissioins tags",
  // typical flutter plugins often provide helpers or expect the app to handle it.
  // However, I will check permissions implicitly or explicitly if they are critical.
  // Since the user said "permission handler package should be inside a package",
  // I will expose a method to check permissions or handle it internally.

  /// Check and request necessary storage permissions
  Future<bool> _checkStoragePermission() async {
    // For simple implementation, we request storage/media permissions.
    // In a real robust app, this logic is complex due to Android versions (13+ vs 10-12).
    // Here we try to request comprehensive permissions.

    // Check if we are on a platform that requires it?
    // permission_handler handles platform check internally.

    // We try to request basic storage first if not granted.
    var status = await Permission.storage.status;
    if (!status.isGranted) {
      status = await Permission.storage.request();
    }

    // For Android 13+ separate permissions:
    if (await Permission.photos.status.isDenied)
      await Permission.photos.request();
    if (await Permission.videos.status.isDenied)
      await Permission.videos.request();
    if (await Permission.audio.status.isDenied)
      await Permission.audio.request();

    return true; // We proceed regardless, and let the native side fail if permissions are missing.
  }

  // 1
  Future<List<ImageModel>> getAllImages({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    await _checkStoragePermission();
    return MediaGetterPlatform.instance.getAllImages(
      fromDate: fromDate,
      limit: limit,
      orderByDesc: orderByDesc,
      sortBySize: sortBySize,
      sortByName: sortByName,
      keyword: keyword,
    );
  }

  // 2
  Future<List<VideoModel>> getAllVideos({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    await _checkStoragePermission();
    return MediaGetterPlatform.instance.getAllVideos(
      fromDate: fromDate,
      limit: limit,
      orderByDesc: orderByDesc,
      sortBySize: sortBySize,
      sortByName: sortByName,
      keyword: keyword,
    );
  }

  // 3. Audio (New)
  Future<List<AudioModel>> getAllAudios({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    await _checkStoragePermission();
    return MediaGetterPlatform.instance.getAllAudios(
      fromDate: fromDate,
      limit: limit,
      orderByDesc: orderByDesc,
      sortBySize: sortBySize,
      sortByName: sortByName,
      keyword: keyword,
    );
  }

  // 4. Files
  Future<List<FileModel>> getAllFiles({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    List<String> fileExtensions = const ['pdf', 'txt', 'zip'],
    String? keyword,
  }) async {
    await _checkStoragePermission();
    return MediaGetterPlatform.instance.getAllFiles(
      fromDate: fromDate,
      limit: limit,
      orderByDesc: orderByDesc,
      sortBySize: sortBySize,
      sortByName: sortByName,
      fileExtensions: fileExtensions,
      keyword: keyword,
    );
  }

  // 5. Documents (New)
  Future<List<FileModel>> getAllDocuments({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    await _checkStoragePermission();
    return MediaGetterPlatform.instance.getAllDocuments(
      fromDate: fromDate,
      limit: limit,
      orderByDesc: orderByDesc,
      sortBySize: sortBySize,
      sortByName: sortByName,
      keyword: keyword,
    );
  }

  // 6. Downloads
  Future<List<FileModel>> getDownloadFolderItems({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    await _checkStoragePermission();
    return MediaGetterPlatform.instance.getDownloadFolderItems(
      fromDate: fromDate,
      limit: limit,
      orderByDesc: orderByDesc,
      sortBySize: sortBySize,
      sortByName: sortByName,
      keyword: keyword,
    );
  }

  // 7. DCIM (New)
  Future<List<dynamic>> getDCIM({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    await _checkStoragePermission();
    return MediaGetterPlatform.instance.getDCIM(
      fromDate: fromDate,
      limit: limit,
      orderByDesc: orderByDesc,
      sortBySize: sortBySize,
      sortByName: sortByName,
      keyword: keyword,
    );
  }

  // 8. Toast
  Future showToast(String message, {ToastLength length = ToastLength.short}) {
    return MediaGetterPlatform.instance.showToast(message, length: length);
  }

  // 9. Delete
  Future<bool> deleteFile({required String filePath}) {
    return MediaGetterPlatform.instance.deleteFile(filePath: filePath);
  }
}
