import 'package:media_getter/models/file_model.dart';
import 'package:media_getter/models/video_model.dart';
import 'package:media_getter/models/audio_model.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'media_getter_method_channel.dart';
import 'models/image_model.dart';

// Enum for toast length
enum ToastLength { short, long }

abstract class MediaGetterPlatform extends PlatformInterface {
  /// Constructs a MediaGetterPlatform.
  MediaGetterPlatform() : super(token: _token);

  static final Object _token = Object();

  static MediaGetterPlatform _instance = MethodChannelMediaGetter();

  /// The default instance of [MediaGetterPlatform] to use.
  ///
  /// Defaults to [MethodChannelMediaGetter].
  static MediaGetterPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [MediaGetterPlatform] when
  /// they register themselves.
  static set instance(MediaGetterPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  Future<List<ImageModel>> getAllImages({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) {
    throw UnimplementedError('getAllImages() has not been implemented.');
  }

  Future<List<VideoModel>> getAllVideos({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) {
    throw UnimplementedError('getAllVideos() has not been implemented.');
  }

  Future<List<AudioModel>> getAllAudios({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) {
    throw UnimplementedError('getAllAudios() has not been implemented.');
  }

  Future<List<FileModel>> getAllFiles({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    List<String> fileExtensions = const ['pdf', 'txt', 'zip'],
    String? keyword,
  }) {
    throw UnimplementedError('getAllFiles() has not been implemented.');
  }

  Future<List<FileModel>> getAllDocuments({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) {
    throw UnimplementedError('getAllDocuments() has not been implemented.');
  }

  Future<List<FileModel>> getDownloadFolderItems({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) {
    throw UnimplementedError(
      'getDownloadFolderItems() has not been implemented.',
    );
  }

  /// Fetches media specific to the DCIM folder (Camera roll/captured content)
  Future<List<dynamic>> getDCIM({
    DateTime? fromDate,
    int? limit,
    bool orderByDesc = true,
    bool sortBySize = false,
    bool sortByName = false,
    String? keyword,
  }) {
    throw UnimplementedError('getDCIM() has not been implemented.');
  }

  Future<void> showToast(
    String message, {
    ToastLength length = ToastLength.short,
  }) {
    throw UnimplementedError('showToast has not been implemented.');
  }

  /// Deletes a file using its path via the native platform.
  Future<bool> deleteFile({required String filePath});
}
