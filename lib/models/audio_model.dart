/// Model class representing an audio file retrieved from the device.
class AudioModel {
  /// Unique identifier for the audio.
  final int id;

  /// Name of the audio file.
  final String name;

  /// File system path to the audio.
  final String? path;

  /// Content URI for the audio.
  final String uri;

  /// Size of the audio in bytes.
  final int size;

  /// Date the audio was added (milliseconds since epoch).
  final int dateAdded;

  /// Date the audio was last modified (milliseconds since epoch).
  final int dateModified;

  /// Duration of the audio in milliseconds.
  final int duration;

  /// MIME type of the audio.
  final String mimeType;

  /// File extension.
  final String? fileExtension;

  /// Album name (optional).
  final String? album;

  /// Artist name (optional).
  final String? artist;

  AudioModel({
    int? id,
    String? name,
    this.path,
    String? uri,
    int? size,
    int? dateAdded,
    int? dateModified,
    int? duration,
    String? mimeType,
    this.fileExtension,
    this.album,
    this.artist,
  }) : id = id ?? 0,
       name = name ?? 'Unknown',
       uri = uri ?? '',
       size = size ?? 0,
       dateAdded = dateAdded ?? 0,
       dateModified = dateModified ?? 0,
       duration = duration ?? 0,
       mimeType = mimeType ?? 'audio/*';

  factory AudioModel.fromMap(Map<String, dynamic> map) {
    return AudioModel(
      id: map['id'] as int? ?? 0,
      name: map['name'] as String? ?? 'Unknown',
      path: map['path'] as String?,
      uri: map['uri'] as String? ?? '',
      size: map['size'] as int? ?? 0,
      dateAdded: map['dateAdded'] as int? ?? 0,
      dateModified: map['dateModified'] as int? ?? 0,
      duration: map['duration'] as int? ?? 0,
      mimeType: map['mimeType'] as String? ?? 'audio/*',
      fileExtension: map['fileExtension'] as String?,
      album: map['album'] as String?,
      artist: map['artist'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'uri': uri,
      'size': size,
      'dateAdded': dateAdded,
      'dateModified': dateModified,
      'duration': duration,
      'mimeType': mimeType,
      'fileExtension': fileExtension,
      'album': album,
      'artist': artist,
    };
  }
}
