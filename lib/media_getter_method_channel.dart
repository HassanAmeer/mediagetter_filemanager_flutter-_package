import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'media_getter_platform_interface.dart';
import 'models/file_model.dart';
import 'models/image_model.dart';
import 'models/video_model.dart';
import 'models/audio_model.dart';

/// Implementation of [MediaGetterPlatform] using method channels to communicate with native Android.
class MethodChannelMediaGetter extends MediaGetterPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('media_getter');

  /// Gets the platform version (e.g., Android version).
  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }

  /// Fetches all images from the device with optional filters.
  @override
  Future<List<ImageModel>> getAllImages({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    final Map<String, dynamic> arguments = {
      'fromDate': fromDate?.millisecondsSinceEpoch,
      'limit': limit,
      'orderByDesc': orderByDesc,
      'sortBySize': sortBySize,
      'sortByName': sortByName,
      'keyword': keyword,
    };

    final result = await methodChannel.invokeMethod<List>(
      'getAllImages',
      arguments,
    );
    if (result == null) return [];
    return result.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      return ImageModel.fromMap(map);
    }).toList();
  }

  /// Fetches all videos from the device with optional filters.
  @override
  Future<List<VideoModel>> getAllVideos({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    final Map<String, dynamic> arguments = {
      'fromDate': fromDate?.millisecondsSinceEpoch,
      'limit': limit,
      'orderByDesc': orderByDesc,
      'sortBySize': sortBySize,
      'sortByName': sortByName,
      'keyword': keyword,
    };

    final result = await methodChannel.invokeMethod<List<dynamic>>(
      'getAllVideos',
      arguments,
    );
    return result
            ?.map((e) => VideoModel.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        [];
  }

  /// Fetches all audios from the device with optional filters.
  @override
  Future<List<AudioModel>> getAllAudios({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    final Map<String, dynamic> arguments = {
      'fromDate': fromDate?.millisecondsSinceEpoch,
      'limit': limit,
      'orderByDesc': orderByDesc,
      'sortBySize': sortBySize,
      'sortByName': sortByName,
      'keyword': keyword,
    };

    final result = await methodChannel.invokeMethod<List<dynamic>>(
      'getAllAudios',
      arguments,
    );
    return result
            ?.map((e) => AudioModel.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        [];
  }

  /// Fetches all files with specified extensions from the device.
  @override
  Future<List<FileModel>> getAllFiles({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    List<String> fileExtensions = const ['pdf', 'txt', 'zip'],
    String? keyword,
  }) async {
    if (fileExtensions.isEmpty) {
      throw ArgumentError('fileExtensions cannot be empty');
    }

    final Map<String, dynamic> arguments = {
      'fromDate': fromDate?.millisecondsSinceEpoch,
      'limit': limit,
      'orderByDesc': orderByDesc,
      'sortBySize': sortBySize,
      'sortByName': sortByName,
      'fileExtensions': fileExtensions,
      'keyword': keyword,
    };

    final result = await methodChannel.invokeMethod<List<dynamic>>(
      'getAllFiles',
      arguments,
    );
    return result
            ?.map((e) => FileModel.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        [];
  }

  /// Fetches documents (defined extensions) from the device.
  @override
  Future<List<FileModel>> getAllDocuments({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    final result = await getAllFiles(
      fromDate: fromDate,
      limit: limit,
      orderByDesc: orderByDesc,
      sortBySize: sortBySize,
      sortByName: sortByName,
      keyword: keyword,
      fileExtensions: [
        'pdf',
        'doc',
        'docx',
        'xls',
        'xlsx',
        'ppt',
        'pptx',
        'txt',
      ],
    );
    return result;
  }

  /// Fetches files from the Download folder with optional filters.
  @override
  Future<List<FileModel>> getDownloadFolderItems({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    final Map<String, dynamic> arguments = {
      'fromDate': fromDate?.millisecondsSinceEpoch,
      'limit': limit,
      'orderByDesc': orderByDesc,
      'sortBySize': sortBySize,
      'sortByName': sortByName,
      'keyword': keyword,
    };

    final result = await methodChannel.invokeMethod<List<dynamic>>(
      'getDownloadFolderItems',
      arguments,
    );
    return result
            ?.map((e) => FileModel.fromMap(Map<String, dynamic>.from(e)))
            .toList() ??
        [];
  }

  /// Fetches media from DCIM folder.
  @override
  Future<List<dynamic>> getDCIM({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) async {
    final Map<String, dynamic> arguments = {
      'fromDate': fromDate?.millisecondsSinceEpoch,
      'limit': limit,
      'orderByDesc': orderByDesc,
      'sortBySize': sortBySize,
      'sortByName': sortByName,
      'keyword': keyword,
    };

    final result = await methodChannel.invokeMethod<List>('getDCIM', arguments);

    if (result == null) return [];
    return result.map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      if (map['mimeType'].toString().startsWith('video/')) {
        return VideoModel.fromMap(map);
      } else {
        return ImageModel.fromMap(map);
      }
    }).toList();
  }

  /// Shows a native Android toast with the specified message and duration.
  @override
  Future<void> showToast(
    String message, {
    ToastLength length = ToastLength.short,
  }) async {
    final Map<String, dynamic> arguments = {
      'message': message,
      'length': length == ToastLength.short ? 'short' : 'long',
    };

    await methodChannel.invokeMethod('showToast', arguments);
  }

  /// Deletes a file using its path via the native platform.
  @override
  Future<bool> deleteFile({required String filePath}) async {
    try {
      final result = await methodChannel.invokeMethod<bool>('deleteFile', {
        'path': filePath,
      });
      return result ?? false;
    } catch (e) {
      debugPrint("👉🏻 deleteFile error: $e");
      return false;
    }
  }
}
