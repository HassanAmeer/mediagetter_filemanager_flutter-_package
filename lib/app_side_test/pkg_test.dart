// import 'package:flutter/material.dart';
// import 'package:media_getter/media_getter.dart';

// void main() {
//   runApp(const MaterialApp(home: TestPkg()));
// }

// class TestPkg extends StatefulWidget {
//   const TestPkg({super.key});

//   @override
//   State<TestPkg> createState() => _TestPkgState();
// }

// class _TestPkgState extends State<TestPkg> {
//   final _mediaGetterPlugin = MediaGetter();
//   String _status = "Ready";
//   final TextEditingController _keywordController = TextEditingController();
//   bool _sortBySize = false;
//   bool _sortByName = false;

//   @override
//   void initState() {
//     super.initState();
//     // Permissions are now handled internally by the plugin
//   }

//   Future<void> _getAllImages() async {
//     setState(() => _status = "Fetching Images...");
//     try {
//       final images = await _mediaGetterPlugin.getAllImages(
//         limit: 10,
//         keyword: _keywordController.text,
//         sortBySize: _sortBySize,
//         sortByName: _sortByName,
//       );
//       setState(
//         () => _status =
//             "Images: ${images.length}\n${images.map((e) => "${e.name} (${e.size})").join('\n')}",
//       );
//     } catch (e) {
//       setState(() => _status = "Error: $e");
//     }
//   }

//   Future<void> _getAllVideos() async {
//     setState(() => _status = "Fetching Videos...");
//     try {
//       final videos = await _mediaGetterPlugin.getAllVideos(
//         limit: 10,
//         keyword: _keywordController.text,
//         sortBySize: _sortBySize,
//         sortByName: _sortByName,
//       );
//       setState(
//         () => _status =
//             "Videos: ${videos.length}\n${videos.map((e) => "${e.name} (${e.size})").join('\n')}",
//       );
//     } catch (e) {
//       setState(() => _status = "Error: $e");
//     }
//   }

//   Future<void> _getAllAudios() async {
//     setState(() => _status = "Fetching Audios...");
//     try {
//       final audios = await _mediaGetterPlugin.getAllAudios(
//         limit: 10,
//         keyword: _keywordController.text,
//         sortBySize: _sortBySize,
//         sortByName: _sortByName,
//       );
//       setState(
//         () => _status =
//             "Audios: ${audios.length}\n${audios.map((e) => "${e.name} (${e.size})").join('\n')}",
//       );
//     } catch (e) {
//       setState(() => _status = "Error: $e");
//     }
//   }

//   Future<void> _getAllFiles() async {
//     setState(() => _status = "Fetching Files...");
//     try {
//       final files = await _mediaGetterPlugin.getAllFiles(
//         fileExtensions: ['pdf', 'txt', 'zip', 'doc'],
//         limit: 10,
//         keyword: _keywordController.text,
//         sortBySize: _sortBySize,
//         sortByName: _sortByName,
//       );
//       setState(
//         () => _status =
//             "Files: ${files.length}\n${files.map((e) => "${e.name} (${e.size})").join('\n')}",
//       );
//     } catch (e) {
//       setState(() => _status = "Error: $e");
//     }
//   }

//   Future<void> _getAllDocuments() async {
//     setState(() => _status = "Fetching Documents...");
//     try {
//       final docs = await _mediaGetterPlugin.getAllDocuments(
//         limit: 10,
//         keyword: _keywordController.text,
//         sortBySize: _sortBySize,
//         sortByName: _sortByName,
//       );
//       setState(
//         () => _status =
//             "Documents: ${docs.length}\n${docs.map((e) => "${e.name} (${e.size})").join('\n')}",
//       );
//     } catch (e) {
//       setState(() => _status = "Error: $e");
//     }
//   }

//   Future<void> _getDownloads() async {
//     setState(() => _status = "Fetching Downloads...");
//     try {
//       final downloads = await _mediaGetterPlugin.getDownloadFolderItems(
//         limit: 10,
//         keyword: _keywordController.text,
//         sortBySize: _sortBySize,
//         sortByName: _sortByName,
//       );
//       setState(
//         () => _status =
//             "Downloads: ${downloads.length}\n${downloads.map((e) => "${e.name} (${e.size})").join('\n')}",
//       );
//     } catch (e) {
//       setState(() => _status = "Error: $e");
//     }
//   }

//   Future<void> _getDCIM() async {
//     setState(() => _status = "Fetching DCIM...");
//     try {
//       final items = await _mediaGetterPlugin.getDCIM(
//         limit: 10,
//         keyword: _keywordController.text,
//         sortBySize: _sortBySize,
//         sortByName: _sortByName,
//       );
//       setState(
//         () => _status =
//             "DCIM Items: ${items.length}\n${items.map((e) => e is Map ? e['name'] : e.toString()).join('\n')}",
//       );
//     } catch (e) {
//       setState(() => _status = "Error: $e");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Media Getter Test')),
//       body: Column(
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: SwitchListTile(
//                   title: const Text("Size Sort"),
//                   value: _sortBySize,
//                   onChanged: (val) {
//                     setState(() {
//                       _sortBySize = val;
//                       if (val) _sortByName = false;
//                     });
//                   },
//                 ),
//               ),
//               Expanded(
//                 child: SwitchListTile(
//                   title: const Text("Name Sort"),
//                   value: _sortByName,
//                   onChanged: (val) {
//                     setState(() {
//                       _sortByName = val;
//                       if (val) _sortBySize = false;
//                     });
//                   },
//                 ),
//               ),
//             ],
//           ),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: TextField(
//               controller: _keywordController,
//               decoration: const InputDecoration(
//                 labelText: 'Keyword Filter (Optional)',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Container(
//               height: 100,
//               width: double.infinity,
//               padding: const EdgeInsets.all(8.0),
//               color: Colors.grey[200],
//               child: SingleChildScrollView(
//                 child: Text(_status, style: const TextStyle(fontSize: 12)),
//               ),
//             ),
//           ),
//           Expanded(
//             child: ListView(
//               children: [
//                 ElevatedButton(
//                   onPressed: _getAllImages,
//                   child: const Text('Get Images'),
//                 ),
//                 ElevatedButton(
//                   onPressed: _getAllVideos,
//                   child: const Text('Get Videos'),
//                 ),
//                 ElevatedButton(
//                   onPressed: _getAllAudios,
//                   child: const Text('Get Audios'),
//                 ),
//                 ElevatedButton(
//                   onPressed: _getAllFiles,
//                   child: const Text('Get Files (pdf, txt, zip)'),
//                 ),
//                 ElevatedButton(
//                   onPressed: _getAllDocuments,
//                   child: const Text('Get Documents'),
//                 ),
//                 ElevatedButton(
//                   onPressed: _getDownloads,
//                   child: const Text('Get Downloads'),
//                 ),
//                 ElevatedButton(
//                   onPressed: _getDCIM,
//                   child: const Text('Get DCIM'),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     _mediaGetterPlugin.showToast(
//                       "Test Toast",
//                       length: ToastLength.short,
//                     );
//                   },
//                   child: const Text('Show Toast'),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
