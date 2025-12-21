package com.devbeast.media_getter

import android.content.ContentResolver
import android.content.ContentUris
import android.content.Context
import android.database.Cursor
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.webkit.MimeTypeMap
import android.widget.Toast
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File

class MediaGetterPlugin : FlutterPlugin, MethodCallHandler {
  private lateinit var channel: MethodChannel
  private lateinit var context: Context

  override fun onAttachedToEngine(
      @NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding
  ) {
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "media_getter")
    channel.setMethodCallHandler(this)
    context = flutterPluginBinding.applicationContext
  }

  override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
  }

  override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
    when (call.method) {
      "getPlatformVersion" -> {
        result.success("Android ${android.os.Build.VERSION.RELEASE}")
      }
      "getAllImages" -> getAllImagesFromDevice(call, result)
      "getAllVideos" -> getAllVideosFromDevice(call, result)
      "getAllAudios" -> getAllAudiosFromDevice(call, result)
      "getAllFiles" -> getAllFilesFromDevice(call, result)
      "getAllDocuments" -> getAllFilesFromDevice(call, result) // Same logic as files
      "getDownloadFolderItems" -> getDownloadFolderItems(call, result)
      "getDCIM" -> getDCIMItems(call, result)
      "showToast" -> showToast(call, result)
      "deleteFile" -> deleteFile(call, result)
      else -> result.notImplemented()
    }
  }

  private fun getAllImagesFromDevice(call: MethodCall, result: Result) {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
      val args = call.arguments as? Map<String, Any>
      val fromDate = args?.get("fromDate") as? Long
      val limit = args?.get("limit") as? Int
      val orderByDesc = args?.get("orderByDesc") as? Boolean ?: true
      val sortBySize = args?.get("sortBySize") as? Boolean ?: false
      val sortByName = args?.get("sortByName") as? Boolean ?: false
      val keyword = args?.get("keyword") as? String

      CoroutineScope(Dispatchers.IO).launch {
        try {
          val imageList = mutableListOf<Map<String, Any?>>()
          val projection = arrayOf(
            MediaStore.Images.Media._ID,
            MediaStore.Images.Media.DISPLAY_NAME,
            MediaStore.Images.Media.DATA,
            MediaStore.Images.Media.SIZE,
            MediaStore.Images.Media.DATE_ADDED,
            MediaStore.Images.Media.DATE_MODIFIED,
            MediaStore.Images.Media.WIDTH,
            MediaStore.Images.Media.HEIGHT,
            MediaStore.Images.Media.MIME_TYPE
          )

          val sortOrderBase = when {
             sortByName -> MediaStore.Images.Media.DISPLAY_NAME
             sortBySize -> MediaStore.Images.Media.SIZE
             else -> MediaStore.Images.Media.DATE_ADDED
          }
          val sortOrder = if (orderByDesc) "$sortOrderBase DESC" else "$sortOrderBase ASC"

          var selection: String? = null
          var selectionArgs: Array<String>? = null
          val selectionParts = mutableListOf<String>()
          val selectionArgsParts = mutableListOf<String>()

          if (fromDate != null) {
            selectionParts.add("${MediaStore.Images.Media.DATE_ADDED} >= ?")
            selectionArgsParts.add((fromDate / 1000).toString())
          }

          if (!keyword.isNullOrEmpty()) {
            selectionParts.add("${MediaStore.Images.Media.DISPLAY_NAME} LIKE ?")
            selectionArgsParts.add("%$keyword%")
          }

          if (selectionParts.isNotEmpty()) {
            selection = selectionParts.joinToString(" AND ")
            selectionArgs = selectionArgsParts.toTypedArray()
          }

          val queryUri = MediaStore.Images.Media.EXTERNAL_CONTENT_URI
          val cursor = context.contentResolver.query(
            queryUri,
            projection,
            selection,
            selectionArgs,
            sortOrder
          )

          cursor?.use {
            val idColumn = it.getColumnIndexOrThrow(MediaStore.Images.Media._ID)
            val nameColumn = it.getColumnIndexOrThrow(MediaStore.Images.Media.DISPLAY_NAME)
            val pathColumn = it.getColumnIndexOrThrow(MediaStore.Images.Media.DATA)
            val sizeColumn = it.getColumnIndexOrThrow(MediaStore.Images.Media.SIZE)
            val dateAddedColumn = it.getColumnIndexOrThrow(MediaStore.Images.Media.DATE_ADDED)
            val dateModifiedColumn = it.getColumnIndexOrThrow(MediaStore.Images.Media.DATE_MODIFIED)
            val widthColumn = it.getColumnIndexOrThrow(MediaStore.Images.Media.WIDTH)
            val heightColumn = it.getColumnIndexOrThrow(MediaStore.Images.Media.HEIGHT)
            val mimeTypeColumn = it.getColumnIndexOrThrow(MediaStore.Images.Media.MIME_TYPE)

            var count = 0
            while (it.moveToNext()) {
              if (limit != null && count >= limit) break

              val id = it.getLong(idColumn)
              val name = it.getString(nameColumn)
              val path = it.getString(pathColumn)
              val size = it.getLong(sizeColumn)
              val dateAdded = it.getLong(dateAddedColumn) * 1000
              val dateModified = it.getLong(dateModifiedColumn) * 1000
              val width = it.getInt(widthColumn)
              val height = it.getInt(heightColumn)
              val mimeType = it.getString(mimeTypeColumn)
              val uri = ContentUris.withAppendedId(queryUri, id)
              val fileExtension = MimeTypeMap.getFileExtensionFromUrl(path)

              imageList.add(
                mapOf(
                  "id" to id,
                  "name" to name,
                  "path" to path,
                  "uri" to uri.toString(),
                  "size" to size,
                  "dateAdded" to dateAdded,
                  "dateModified" to dateModified,
                  "width" to width,
                  "height" to height,
                  "mimeType" to mimeType,
                  "fileExtension" to fileExtension
                )
              )
              count++
            }
          }

          withContext(Dispatchers.Main) {
            result.success(imageList)
          }

        } catch (e: Exception) {
          withContext(Dispatchers.Main) {
            result.error("ERROR_FETCHING_IMAGES", e.message, null)
          }
        }
      }
    } else {
      result.error("UNSUPPORTED_VERSION", "Android Q or higher required", null)
    }
  }

  private fun getAllVideosFromDevice(call: MethodCall, result: Result) {
    val args = call.arguments as? Map<String, Any>
    val fromDate = args?.get("fromDate") as? Long
    val limit = args?.get("limit") as? Int
    val orderByDesc = args?.get("orderByDesc") as? Boolean ?: true
    val sortBySize = args?.get("sortBySize") as? Boolean ?: false
    val sortByName = args?.get("sortByName") as? Boolean ?: false
    val keyword = args?.get("keyword") as? String

    CoroutineScope(Dispatchers.IO).launch {
      try {
        val videoList = mutableListOf<Map<String, Any?>>()
        val projection = arrayOf(
          MediaStore.Video.Media._ID,
          MediaStore.Video.Media.DISPLAY_NAME,
          MediaStore.Video.Media.DATA,
          MediaStore.Video.Media.SIZE,
          MediaStore.Video.Media.DATE_ADDED,
          MediaStore.Video.Media.DATE_MODIFIED,
          MediaStore.Video.Media.DURATION,
          MediaStore.Video.Media.WIDTH,
          MediaStore.Video.Media.HEIGHT,
          MediaStore.Video.Media.MIME_TYPE
        )

        val sortOrderBase = when {
             sortByName -> MediaStore.Video.Media.DISPLAY_NAME
             sortBySize -> MediaStore.Video.Media.SIZE
             else -> MediaStore.Video.Media.DATE_ADDED
        }
        val sortOrder = if (orderByDesc) "$sortOrderBase DESC" else "$sortOrderBase ASC"

        var selection: String? = null
        var selectionArgs: Array<String>? = null
        val selectionParts = mutableListOf<String>()
        val selectionArgsParts = mutableListOf<String>()

        if (fromDate != null) {
          selectionParts.add("${MediaStore.Video.Media.DATE_ADDED} >= ?")
          selectionArgsParts.add((fromDate / 1000).toString())
        }

        if (!keyword.isNullOrEmpty()) {
           selectionParts.add("${MediaStore.Video.Media.DISPLAY_NAME} LIKE ?")
           selectionArgsParts.add("%$keyword%")
        }

        if (selectionParts.isNotEmpty()) {
          selection = selectionParts.joinToString(" AND ")
          selectionArgs = selectionArgsParts.toTypedArray()
        }

        val queryUri = MediaStore.Video.Media.EXTERNAL_CONTENT_URI
        val cursor = context.contentResolver.query(
          queryUri,
          projection,
          selection,
          selectionArgs,
          sortOrder
        )

        cursor?.use {
          val idColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media._ID)
          val nameColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media.DISPLAY_NAME)
          val pathColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media.DATA)
          val sizeColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media.SIZE)
          val dateAddedColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media.DATE_ADDED)
          val dateModifiedColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media.DATE_MODIFIED)
          val durationColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media.DURATION)
          val widthColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media.WIDTH)
          val heightColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media.HEIGHT)
          val mimeTypeColumn = it.getColumnIndexOrThrow(MediaStore.Video.Media.MIME_TYPE)

          var count = 0
          while (it.moveToNext()) {
            if (limit != null && count >= limit) break
            val id = it.getLong(idColumn)
            val name = it.getString(nameColumn)
            val path = it.getString(pathColumn)
            val size = it.getLong(sizeColumn)
            val dateAdded = it.getLong(dateAddedColumn) * 1000
            val dateModified = it.getLong(dateModifiedColumn) * 1000
            val duration = it.getLong(durationColumn)
            val width = it.getInt(widthColumn)
            val height = it.getInt(heightColumn)
            val mimeType = it.getString(mimeTypeColumn)
            val uri = ContentUris.withAppendedId(queryUri, id)
            val fileExtension = MimeTypeMap.getFileExtensionFromUrl(path)

            videoList.add(
              mapOf(
                "id" to id,
                "name" to name,
                "path" to path,
                "uri" to uri.toString(),
                "size" to size,
                "dateAdded" to dateAdded,
                "dateModified" to dateModified,
                "duration" to duration,
                "width" to width,
                "height" to height,
                "mimeType" to mimeType,
                "fileExtension" to fileExtension
              )
            )
            count++
          }
        }
        withContext(Dispatchers.Main) {
          result.success(videoList)
        }
      } catch (e: Exception) {
        withContext(Dispatchers.Main) {
          result.error("ERROR_FETCHING_VIDEOS", e.message, null)
        }
      }
    }
  }

  private fun getAllAudiosFromDevice(call: MethodCall, result: Result) {
    val args = call.arguments as? Map<String, Any>
    val fromDate = args?.get("fromDate") as? Long
    val limit = args?.get("limit") as? Int
    val orderByDesc = args?.get("orderByDesc") as? Boolean ?: true
    val sortBySize = args?.get("sortBySize") as? Boolean ?: false
    val sortByName = args?.get("sortByName") as? Boolean ?: false
    val keyword = args?.get("keyword") as? String

    CoroutineScope(Dispatchers.IO).launch {
      try {
        val audioList = mutableListOf<Map<String, Any?>>()
        val projection = arrayOf(
          MediaStore.Audio.Media._ID,
          MediaStore.Audio.Media.DISPLAY_NAME,
          MediaStore.Audio.Media.DATA,
          MediaStore.Audio.Media.SIZE,
          MediaStore.Audio.Media.DATE_ADDED,
          MediaStore.Audio.Media.DATE_MODIFIED,
          MediaStore.Audio.Media.DURATION,
          MediaStore.Audio.Media.MIME_TYPE,
          MediaStore.Audio.Media.ALBUM,
          MediaStore.Audio.Media.ARTIST
        )

        val sortOrderBase = when {
             sortByName -> MediaStore.Audio.Media.DISPLAY_NAME
             sortBySize -> MediaStore.Audio.Media.SIZE
             else -> MediaStore.Audio.Media.DATE_ADDED
        }
        val sortOrder = if (orderByDesc) "$sortOrderBase DESC" else "$sortOrderBase ASC"

        var selection: String = "${MediaStore.Audio.Media.IS_MUSIC} != 0"
        var selectionArgs: Array<String>? = null
        val selectionParts = mutableListOf<String>()
        selectionParts.add(selection)
        
        val selectionArgsParts = mutableListOf<String>()

        if (fromDate != null) {
          selectionParts.add("${MediaStore.Audio.Media.DATE_ADDED} >= ?")
          selectionArgsParts.add((fromDate / 1000).toString())
        }

        if (!keyword.isNullOrEmpty()) {
           selectionParts.add("${MediaStore.Audio.Media.DISPLAY_NAME} LIKE ?")
           selectionArgsParts.add("%$keyword%")
        }

        selection = selectionParts.joinToString(" AND ")
        if (selectionArgsParts.isNotEmpty()) {
            selectionArgs = selectionArgsParts.toTypedArray()
        }

        val queryUri = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        val cursor = context.contentResolver.query(
          queryUri,
          projection,
          selection,
          selectionArgs,
          sortOrder
        )

        cursor?.use {
          val idColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
          val nameColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.DISPLAY_NAME)
          val pathColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.DATA)
          val sizeColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.SIZE)
          val dateAddedColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_ADDED)
          val dateModifiedColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_MODIFIED)
          val durationColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)
          val mimeTypeColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.MIME_TYPE)
          val albumColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM)
          val artistColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)

          var count = 0
          while (it.moveToNext()) {
            if (limit != null && count >= limit) break
            val id = it.getLong(idColumn)
            val name = it.getString(nameColumn)
            val path = it.getString(pathColumn)
            val size = it.getLong(sizeColumn)
            val dateAdded = it.getLong(dateAddedColumn) * 1000
            val dateModified = it.getLong(dateModifiedColumn) * 1000
            val duration = it.getLong(durationColumn)
            val mimeType = it.getString(mimeTypeColumn)
            val album = it.getString(albumColumn)
            val artist = it.getString(artistColumn)
            val uri = ContentUris.withAppendedId(queryUri, id)
            val fileExtension = MimeTypeMap.getFileExtensionFromUrl(path)

            audioList.add(
              mapOf(
                "id" to id,
                "name" to name,
                "path" to path,
                "uri" to uri.toString(),
                "size" to size,
                "dateAdded" to dateAdded,
                "dateModified" to dateModified,
                "duration" to duration,
                "mimeType" to mimeType,
                "fileExtension" to fileExtension,
                "album" to album,
                "artist" to artist
              )
            )
            count++
          }
        }
        withContext(Dispatchers.Main) {
          result.success(audioList)
        }
      } catch (e: Exception) {
        withContext(Dispatchers.Main) {
          result.error("ERROR_FETCHING_AUDIOS", e.message, null)
        }
      }
    }
  }

  private fun getAllFilesFromDevice(call: MethodCall, result: Result) {
    val args = call.arguments as? Map<String, Any>
    val fileExtensions = args?.get("fileExtensions") as? List<String>
    val fromDate = args?.get("fromDate") as? Long
    val limit = args?.get("limit") as? Int
    val orderByDesc = args?.get("orderByDesc") as? Boolean ?: true
    val sortBySize = args?.get("sortBySize") as? Boolean ?: false
    val sortByName = args?.get("sortByName") as? Boolean ?: false
    val keyword = args?.get("keyword") as? String

    // For debugging, if fileExtensions is null (getAllDocuments wrapper might need strict checking)
    // But getAllDocuments call above delegates here, and we need default exts if null?
    // The dart side ensures defaults for getAllFiles but maybe not if misused.
    // Let's safe check.
    val safeExtensions = fileExtensions ?: listOf("pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "txt")

    CoroutineScope(Dispatchers.IO).launch {
      try {
        val fileList = mutableListOf<Map<String, Any?>>()
        val projection = arrayOf(
          MediaStore.Files.FileColumns._ID,
          MediaStore.Files.FileColumns.DISPLAY_NAME,
          MediaStore.Files.FileColumns.DATA,
          MediaStore.Files.FileColumns.SIZE,
          MediaStore.Files.FileColumns.DATE_ADDED,
          MediaStore.Files.FileColumns.DATE_MODIFIED,
          MediaStore.Files.FileColumns.MIME_TYPE
        )
        
        val sortOrderBase = when {
             sortByName -> MediaStore.Files.FileColumns.DISPLAY_NAME
             sortBySize -> MediaStore.Files.FileColumns.SIZE
             else -> MediaStore.Files.FileColumns.DATE_ADDED
        }
        val sortOrder = if (orderByDesc) "$sortOrderBase DESC" else "$sortOrderBase ASC"

        val selectionParts = mutableListOf<String>()
        val selectionArgsParts = mutableListOf<String>()
        
        val extensionSelection = safeExtensions.joinToString(" OR ") {
            "${MediaStore.Files.FileColumns.DATA} LIKE ?"
        }
        selectionParts.add("($extensionSelection)")
        safeExtensions.forEach { selectionArgsParts.add("%.${it}") }

        if (fromDate != null) {
          selectionParts.add("${MediaStore.Files.FileColumns.DATE_ADDED} >= ?")
          selectionArgsParts.add((fromDate / 1000).toString())
        }
        
        if (!keyword.isNullOrEmpty()) {
           selectionParts.add("${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE ?")
           selectionArgsParts.add("%$keyword%")
        }

        val selection = selectionParts.joinToString(" AND ")
        val selectionArgs = selectionArgsParts.toTypedArray()

        val queryUri = MediaStore.Files.getContentUri("external")
        val cursor = context.contentResolver.query(
          queryUri,
          projection,
          selection,
          selectionArgs,
          sortOrder
        )

        cursor?.use {
          val idColumn = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns._ID)
          val nameColumn = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.DISPLAY_NAME)
          val pathColumn = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.DATA)
          val sizeColumn = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.SIZE)
          val dateAddedColumn = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.DATE_ADDED)
          val dateModifiedColumn = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.DATE_MODIFIED)
          val mimeTypeColumn = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.MIME_TYPE)

          var count = 0
          while (it.moveToNext()) {
            if (limit != null && count >= limit) break
            val id = it.getLong(idColumn)
            val name = it.getString(nameColumn)
            val path = it.getString(pathColumn)
            val size = it.getLong(sizeColumn)
            val dateAdded = it.getLong(dateAddedColumn) * 1000
            val dateModified = it.getLong(dateModifiedColumn) * 1000
            val mimeType = it.getString(mimeTypeColumn)
            val uri = ContentUris.withAppendedId(queryUri, id)
            val fileExtension = MimeTypeMap.getFileExtensionFromUrl(path)

            fileList.add(
              mapOf(
                "id" to id,
                "name" to name,
                "path" to path,
                "uri" to uri.toString(),
                "size" to size,
                "dateAdded" to dateAdded,
                "dateModified" to dateModified,
                "mimeType" to mimeType,
                "fileExtension" to fileExtension
              )
            )
            count++
          }
        }
        withContext(Dispatchers.Main) {
          result.success(fileList)
        }
      } catch (e: Exception) {
        withContext(Dispatchers.Main) {
          result.error("ERROR_FETCHING_FILES", e.message, null)
        }
      }
    }
  }

  private fun getDownloadFolderItems(call: MethodCall, result: Result) {
    val args = call.arguments as? Map<String, Any>
    val fromDate = args?.get("fromDate") as? Long
    val limit = args?.get("limit") as? Int
    val orderByDesc = args?.get("orderByDesc") as? Boolean ?: true
    val sortBySize = args?.get("sortBySize") as? Boolean ?: false
    val sortByName = args?.get("sortByName") as? Boolean ?: false
    val keyword = args?.get("keyword") as? String

    CoroutineScope(Dispatchers.IO).launch {
      try {
        val files = mutableListOf<Map<String, Any?>>()
        val uri: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) MediaStore.Downloads.EXTERNAL_CONTENT_URI else MediaStore.Files.getContentUri("external")
        val projection = arrayOf(
          MediaStore.Downloads._ID, MediaStore.Downloads.DISPLAY_NAME, MediaStore.Downloads.DATA,
          MediaStore.Downloads.SIZE, MediaStore.Downloads.DATE_ADDED, MediaStore.Downloads.DATE_MODIFIED, MediaStore.Downloads.MIME_TYPE
        )
        var selection: String? = null
        val selectionArgsList = mutableListOf<String>()
        
        if (fromDate != null) {
            selection = "${MediaStore.Downloads.DATE_ADDED} >= ?"
            selectionArgsList.add((fromDate/1000).toString())
        }
        
        if (keyword != null && keyword.isNotEmpty()) {
            val kSel = "${MediaStore.Downloads.DISPLAY_NAME} LIKE ?"
            selection = if (selection.isNullOrEmpty()) kSel else "$selection AND $kSel"
            selectionArgsList.add("%$keyword%")
        }

        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
           val downloadPath = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS).absolutePath
           val pathSelection = "${MediaStore.Files.FileColumns.DATA} LIKE ?"
           selection = if (selection.isNullOrEmpty()) pathSelection else "$selection AND $pathSelection"
           selectionArgsList.add("$downloadPath%")
        }
        
        val sortOrderBase = when {
           sortByName -> MediaStore.Downloads.DISPLAY_NAME
           sortBySize -> MediaStore.Downloads.SIZE
           else -> MediaStore.Downloads.DATE_ADDED
        }
        val sortOrder = if (orderByDesc) "$sortOrderBase DESC" else "$sortOrderBase ASC"
        
        val selectionArgs = if (selectionArgsList.isNotEmpty()) selectionArgsList.toTypedArray() else null
        
         context.contentResolver.query(uri, projection, selection, selectionArgs, sortOrder)?.use {
            val idCol = it.getColumnIndexOrThrow(MediaStore.Downloads._ID)
            val nameCol = it.getColumnIndexOrThrow(MediaStore.Downloads.DISPLAY_NAME)
            val dataCol = try { it.getColumnIndexOrThrow(MediaStore.Downloads.DATA) } catch (e:Exception){-1}
            val sizeCol = it.getColumnIndexOrThrow(MediaStore.Downloads.SIZE)
            val dateCol = it.getColumnIndexOrThrow(MediaStore.Downloads.DATE_ADDED)
            val modCol = it.getColumnIndexOrThrow(MediaStore.Downloads.DATE_MODIFIED)
            val mimeCol = it.getColumnIndexOrThrow(MediaStore.Downloads.MIME_TYPE)
            
            var count = 0
            while(it.moveToNext()) {
                if (limit != null && count >= limit) break
                val id = it.getLong(idCol)
                val name = it.getString(nameCol) ?: "Unknown"
                val uriStr = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) 
                    Uri.withAppendedPath(MediaStore.Downloads.EXTERNAL_CONTENT_URI, id.toString()).toString()
                else 
                    Uri.withAppendedPath(MediaStore.Files.getContentUri("external"), id.toString()).toString()

                files.add(mapOf(
                    "id" to id, "name" to name, "path" to if(dataCol!=-1) it.getString(dataCol) else null,
                    "uri" to uriStr, "size" to it.getLong(sizeCol), "dateAdded" to it.getLong(dateCol)*1000,
                    "dateModified" to it.getLong(modCol)*1000, "mimeType" to (it.getString(mimeCol) ?: "application/octet-stream"),
                    "fileExtension" to name.substringAfterLast(".", "").lowercase()
                ))
                count++
            }
         }
         
         // Fallback for non-indexed (R+)
         if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R && Environment.isExternalStorageManager()) {
             val downloadDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
             if (downloadDir.exists() && downloadDir.isDirectory) {
                 val filesList = downloadDir.listFiles()
                 
                 // Manual Sort
                 val sorted = if (sortByName) {
                     if (orderByDesc) filesList?.sortedByDescending { it.name } else filesList?.sortedBy { it.name }
                 } else if (sortBySize) {
                     if (orderByDesc) filesList?.sortedByDescending { it.length() } else filesList?.sortedBy { it.length() }
                 } else { // Date
                     if (orderByDesc) filesList?.sortedByDescending { it.lastModified() } else filesList?.sortedBy { it.lastModified() }
                 }

                 sorted?.forEach { file ->
                     if (file.isFile && (fromDate == null || file.lastModified() >= fromDate)) {
                         if (keyword == null || file.name.contains(keyword, ignoreCase = true)) {
                             if (!files.any { it["path"] == file.absolutePath }) {
                                files.add(mapOf(
                                    "id" to file.hashCode().toLong(), "name" to file.name,
                                    "path" to file.absolutePath, "uri" to "file://${file.absolutePath}",
                                    "size" to file.length(), "dateAdded" to file.lastModified(),
                                    "dateModified" to file.lastModified(), "mimeType" to (MimeTypeMap.getSingleton().getMimeTypeFromExtension(file.extension.lowercase()) ?: "application/octet-stream"),
                                    "fileExtension" to file.extension.lowercase()
                                ))
                             }
                         }
                     }
                 }
             }
         }
         withContext(Dispatchers.Main) { result.success(files) }
      } catch (e: Exception) {
        withContext(Dispatchers.Main) {
          android.util.Log.e("MediaGetterPlugin", "Failed to get download folder items: ${e.message}", e)
          result.error("ERROR", "Failed to get download folder items: ${e.message}", null)
        }
      }
    }
  }

  private fun getDCIMItems(call: MethodCall, result: Result) {
    val args = call.arguments as? Map<String, Any>
    val fromDate = args?.get("fromDate") as? Long
    val limit = args?.get("limit") as? Int
    val orderByDesc = args?.get("orderByDesc") as? Boolean ?: true
    val sortBySize = args?.get("sortBySize") as? Boolean ?: false
    val sortByName = args?.get("sortByName") as? Boolean ?: false
    val keyword = args?.get("keyword") as? String

    CoroutineScope(Dispatchers.IO).launch {
      try {
          val uri = MediaStore.Files.getContentUri("external")
           val projection = arrayOf(
            MediaStore.Files.FileColumns._ID, MediaStore.Files.FileColumns.DISPLAY_NAME, MediaStore.Files.FileColumns.DATA,
            MediaStore.Files.FileColumns.SIZE, MediaStore.Files.FileColumns.DATE_ADDED, MediaStore.Files.FileColumns.DATE_MODIFIED,
            MediaStore.Files.FileColumns.MIME_TYPE, MediaStore.Files.FileColumns.MEDIA_TYPE, MediaStore.Files.FileColumns.DURATION
          )
          var selection = "(${MediaStore.Files.FileColumns.MEDIA_TYPE}=${MediaStore.Files.FileColumns.MEDIA_TYPE_IMAGE} OR ${MediaStore.Files.FileColumns.MEDIA_TYPE}=${MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO}) AND ${MediaStore.Files.FileColumns.DATA} LIKE ?"
          val argsList = mutableListOf<String>("%/DCIM/%")
          
          if (fromDate != null) {
              selection += " AND ${MediaStore.Files.FileColumns.DATE_ADDED} >= ?"
              argsList.add((fromDate/1000).toString())
          }
          if (keyword != null && keyword.isNotEmpty()) {
              selection += " AND ${MediaStore.Files.FileColumns.DISPLAY_NAME} LIKE ?"
              argsList.add("%$keyword%")
          }

          val sortOrderBase = when {
             sortByName -> MediaStore.Files.FileColumns.DISPLAY_NAME
             sortBySize -> MediaStore.Files.FileColumns.SIZE
             else -> MediaStore.Files.FileColumns.DATE_ADDED
          }
          val sortOrder = if (orderByDesc) "$sortOrderBase DESC" else "$sortOrderBase ASC"

           val dcimList = mutableListOf<Map<String, Any?>>()

           context.contentResolver.query(uri, projection, selection, argsList.toTypedArray(), sortOrder)?.use {
              val idCol = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns._ID)
              val nameCol = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.DISPLAY_NAME)
              val dataCol = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.DATA)
              val sizeCol = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.SIZE)
              val dateCol = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.DATE_ADDED)
              val modCol = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.DATE_MODIFIED)
              val mimeCol = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.MIME_TYPE)
              val mediaTypeCol = it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.MEDIA_TYPE)
              val durCol = try { it.getColumnIndexOrThrow(MediaStore.Files.FileColumns.DURATION) } catch(e:Exception){-1}

               var count = 0
               while(it.moveToNext()) {
                   if (limit != null && count >= limit) break
                    val id = it.getLong(idCol)
                    val name = it.getString(nameCol) ?: "Unknown"
                    val path = it.getString(dataCol)
                    val uri = ContentUris.withAppendedId(MediaStore.Files.getContentUri("external"), id)
                    val mimeType = it.getString(mimeCol)
                    val duration = if (durCol != -1) it.getLong(durCol) else 0L

                    dcimList.add(mapOf(
                        "id" to id, "name" to name, "path" to path, "uri" to uri.toString(),
                        "size" to it.getLong(sizeCol), "dateAdded" to it.getLong(dateCol)*1000,
                        "dateModified" to it.getLong(modCol)*1000, "mimeType" to mimeType,
                        "duration" to duration,
                        "fileExtension" to MimeTypeMap.getFileExtensionFromUrl(path)
                    ))
                    count++
               }
           }
           withContext(Dispatchers.Main) { result.success(dcimList) }
      } catch (e: Exception) {
          withContext(Dispatchers.Main) {
              android.util.Log.e("MediaGetterPlugin", "Failed to get DCIM items: ${e.message}", e)
              result.error("ERROR", "Failed to get DCIM items: ${e.message}", null)
          }
      }
    }
  }

  private fun showToast(call: MethodCall, result: Result) {
    val message = call.argument<String>("message") ?: ""
    val length = call.argument<String>("length") ?: "short"
    val duration = if (length == "long") Toast.LENGTH_LONG else Toast.LENGTH_SHORT

    Toast.makeText(context, message, duration).show()
    result.success(null)
  }

  private fun deleteFile(call: MethodCall, result: Result) {
    val path = call.argument<String>("path")
    if (path == null) {
      result.error("INVALID_PATH", "File path cannot be null", null)
      return
    }
    CoroutineScope(Dispatchers.IO).launch {
      try {
        val file = File(path)
        val success = if (file.exists()) file.delete() else false
        withContext(Dispatchers.Main) { result.success(success) }
      } catch (e: Exception) {
        withContext(Dispatchers.Main) {
          android.util.Log.e("MediaGetterPlugin", "Failed to delete file: ${e.message}", e)
          result.error("ERROR", "Failed to delete file: ${e.message}", null)
        }
      }
    }
  }
}