import Flutter
import UIKit
import Photos

public class SwiftMediaGetterPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "media_getter", binaryMessenger: registrar.messenger())
    let instance = SwiftMediaGetterPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    case "getAllImages":
      getAllMedia(type: .image, call: call, result: result)
    case "getAllVideos":
      getAllMedia(type: .video, call: call, result: result)
    case "getAllAudios":
      getAllMedia(type: .audio, call: call, result: result)
    case "getAllFiles":
      getAllFiles(call: call, result: result)
    case "getAllDocuments":
       // Define document extensions
       var args = call.arguments as? [String: Any] ?? [:]
       args["fileExtensions"] = ["pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "txt"]
       // Create a new call object or just invoke internal function with args?
       // Easier to just call internal function passing generic args if refactored, 
       // but here I can just modify args in a wrapper or pass explicit args to getAllFiles helper.
       // Refactoring getAllFiles to take args dict is easier.
       getAllFilesInternal(args: args, result: result)
    case "getDownloadFolderItems":
       // For iOS, treating Documents directory as "Downloads" equivalent
       getAllFiles(call: call, result: result)
    case "getDCIM":
        // Fetch both images and videos
        getAllMedia(type: nil, call: call, result: result)
    case "deleteFile":
      deleteFile(call: call, result: result)
    case "showToast":
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // type = nil means fetch all (images + videos + maybe audio? usually DCIM is images/video)
  private func getAllMedia(type: PHAssetMediaType?, call: FlutterMethodCall, result: @escaping FlutterResult) {
      let args = call.arguments as? [String: Any]
      let fromDate = args?["fromDate"] as? Int64
      let limit = args?["limit"] as? Int
      let orderByDesc = args?["orderByDesc"] as? Bool ?? true
      let keyword = args?["keyword"] as? String
      
      let status = PHPhotoLibrary.authorizationStatus()
      
      let runFetch = {
          self.fetchMedia(type: type, fromDate: fromDate, limit: limit, orderByDesc: orderByDesc, keyword: keyword, result: result)
      }

      if status == .notDetermined {
          PHPhotoLibrary.requestAuthorization { newStatus in
              var authorized = newStatus == .authorized
              if #available(iOS 14, *) {
                  if newStatus == .limited {
                      authorized = true
                  }
              }
              
              if authorized {
                  runFetch()
              } else {
                  result(FlutterError(code: "PERMISSION_DENIED", message: "Permission denied", details: nil))
              }
          }
      } else {
          var authorized = status == .authorized
          if #available(iOS 14, *) {
              if status == .limited {
                  authorized = true
              }
          }
          
          if authorized {
              runFetch()
          } else {
              result(FlutterError(code: "PERMISSION_DENIED", message: "Permission denied", details: nil))
          }
      }
  }

  private func fetchMedia(type: PHAssetMediaType?, fromDate: Int64?, limit: Int?, orderByDesc: Bool, keyword: String?, result: @escaping FlutterResult) {
      let fetchOptions = PHFetchOptions()
      fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: !orderByDesc)]
      
      var predicates: [NSPredicate] = []
      if let fromDate = fromDate {
          let date = Date(timeIntervalSince1970: TimeInterval(fromDate / 1000))
          predicates.append(NSPredicate(format: "creationDate >= %@", date as NSDate))
      }
      
      // Keyword filtering on PHAsset is tricky with Predicate only. 
      // We will filter in loop for robust keyword matching on filename.
      
      if !predicates.isEmpty {
          fetchOptions.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
      }
      
      let assets: PHFetchResult<PHAsset>
      if let type = type {
          assets = PHAsset.fetchAssets(with: type, options: fetchOptions)
      } else {
          // Fetch default assets (Images/Videos) if type is nil (DCIM)
          assets = PHAsset.fetchAssets(with: fetchOptions)
      }
      
      var mediaList: [[String: Any?]] = []
      
      // We cannot easily limit via fetchAssets if we perform manual filtering (keyword) afterwards.
      // So we iterate and stop when limit is reached.
      
      assets.enumerateObjects { (asset, index, stop) in
          // Check limit
          if let limit = limit, mediaList.count >= limit {
              stop.pointee = true
              return
          }
          
          let resources = PHAssetResource.assetResources(for: asset)
          let name = resources.first?.originalFilename ?? "Unknown"
          
          // Check Keyword
          if let keyword = keyword, !keyword.isEmpty {
              if !name.localizedCaseInsensitiveContains(keyword) {
                  return
              }
          }
          
          // If fetching DCIM (type=nil), usually we want Images and Videos. 
          // PHAsset.fetchAssets(with: fetchOptions) returns all types including Audio/Unknown.
          // Filter if needed.
          if type == nil {
             if asset.mediaType != .image && asset.mediaType != .video { return }
          }
          
          let id = asset.localIdentifier.hash
          let dateAdded = Int64((asset.creationDate?.timeIntervalSince1970 ?? 0) * 1000)
          let dateModified = Int64((asset.modificationDate?.timeIntervalSince1970 ?? 0) * 1000)
          let width = asset.pixelWidth
          let height = asset.pixelHeight
          
          var mimeType = "application/octet-stream"
          if asset.mediaType == .image { mimeType = "image/jpeg" }
          else if asset.mediaType == .video { mimeType = "video/mp4" }
          else if asset.mediaType == .audio { mimeType = "audio/mpeg" }
          
          let duration = Int64(asset.duration * 1000)
          let fileExtension = URL(fileURLWithPath: name).pathExtension.lowercased()
          
          var map: [String: Any?] = [
              "id": id,
              "name": name,
              "path": nil,
              "uri": "ph://" + asset.localIdentifier,
              "size": 0,
              "dateAdded": dateAdded,
              "dateModified": dateModified,
              "width": width,
              "height": height,
              "mimeType": mimeType,
              "fileExtension": fileExtension.isEmpty ? nil : fileExtension
          ]
          
          if asset.mediaType == .video || asset.mediaType == .audio {
              map["duration"] = duration
          }
          // Add album/artist defaults for audio if possible, but PHAsset doesn't easily expose this metadata without AVAsset.
          if asset.mediaType == .audio {
              map["album"] = "Unknown"
              map["artist"] = "Unknown"
          }
          
          mediaList.append(map)
      }
      
      result(mediaList)
  }
  
  private func getAllFiles(call: FlutterMethodCall, result: @escaping FlutterResult) {
      let args = call.arguments as? [String: Any] ?? [:]
      getAllFilesInternal(args: args, result: result)
  }

  private func getAllFilesInternal(args: [String: Any], result: @escaping FlutterResult) {
        let fromDate = args["fromDate"] as? Int64
        let limit = args["limit"] as? Int
        let orderByDesc = args["orderByDesc"] as? Bool ?? true
        let sortBySize = args["sortBySize"] as? Bool ?? false
        let sortByName = args["sortByName"] as? Bool ?? false
        let fileExtensions = args["fileExtensions"] as? [String]
        let keyword = args["keyword"] as? String
        
        guard let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            result([])
            return
        }
        
        do {
            let resourceKeys : [URLResourceKey] = [.creationDateKey, .contentModificationDateKey, .fileSizeKey, .nameKey, .isDirectoryKey]
            let fileURLs = try FileManager.default.contentsOfDirectory(at: documentsPath, includingPropertiesForKeys: resourceKeys)
            
            var files: [[String: Any?]] = []
            
            for url in fileURLs {
                let resourceValues = try url.resourceValues(forKeys: Set(resourceKeys))
                if resourceValues.isDirectory == true { continue }
                
                let dateAdded = Int64((resourceValues.creationDate?.timeIntervalSince1970 ?? 0) * 1000)
                if let from = fromDate, dateAdded < from { continue }
                
                let ext = url.pathExtension.lowercased()
                if let extensions = fileExtensions, !extensions.isEmpty, !extensions.contains(ext) {
                   continue 
                }
                
                let name = resourceValues.name ?? url.lastPathComponent
                
                if let keyword = keyword, !keyword.isEmpty {
                    if !name.localizedCaseInsensitiveContains(keyword) {
                        continue
                    }
                }
                
                let size = Int64(resourceValues.fileSize ?? 0)
                let dateModified = Int64((resourceValues.contentModificationDate?.timeIntervalSince1970 ?? 0) * 1000)
                let mimeType = "application/octet-stream" 
                
                let map: [String: Any?] = [
                    "id": url.path.hash,
                    "name": name,
                    "path": url.path,
                    "uri": url.absoluteString,
                    "size": size,
                    "dateAdded": dateAdded,
                    "dateModified": dateModified,
                    "mimeType": mimeType,
                    "fileExtension": ext.isEmpty ? nil : ext,
                    "mediaType": 0
                ]
                
                files.append(map)
            }
            
            files.sort { (a, b) -> Bool in
                if sortByName {
                    let n1 = a["name"] as? String ?? ""
                    let n2 = b["name"] as? String ?? ""
                    return orderByDesc ? n1 > n2 : n1 < n2
                } else if sortBySize {
                    let s1 = a["size"] as? Int64 ?? 0
                    let s2 = b["size"] as? Int64 ?? 0
                    return orderByDesc ? s1 > s2 : s1 < s2
                } else {
                    let d1 = a["dateAdded"] as? Int64 ?? 0
                    let d2 = b["dateAdded"] as? Int64 ?? 0
                    return orderByDesc ? d1 > d2 : d1 < d2
                }
            }
            
            if let lim = limit {
                if files.count > lim {
                    files = Array(files.prefix(lim))
                }
            }
            
            result(files)
            
        } catch {
            result(FlutterError(code: "ERROR", message: error.localizedDescription, details: nil))
        }
    }

    private func deleteFile(call: FlutterMethodCall, result: @escaping FlutterResult) {
         guard let args = call.arguments as? [String: Any], let path = args["path"] as? String else {
             result(FlutterError(code: "INVALID_ARGUMENT", message: "Path is required", details: nil))
             return
         }
        
         if path.starts(with: "ph://") {
             let id = String(path.dropFirst(5))
             let assets = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil)
             if assets.count > 0 {
                  PHPhotoLibrary.shared().performChanges({
                      PHAssetChangeRequest.deleteAssets(assets)
                  }, completionHandler: { success, error in
                      DispatchQueue.main.async {
                          if success {
                              result(true)
                          } else {
                              result(false)
                          }
                      }
                  })
             } else {
                 result(false)
             }
         } else {
             do {
                 if FileManager.default.fileExists(atPath: path) {
                     try FileManager.default.removeItem(atPath: path)
                     result(true)
                 } else {
                     result(false)
                 }
             } catch {
                 result(false)
             }
         }
    }
}
