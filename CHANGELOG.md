
## 0.0.4

*   **New Feature**: Added `sortBySize` and `sortByName` parameters to all getter methods.
*   **Android**: Implemented native sorting in MediaStore queries for high performance.
*   **iOS**: Implemented in-memory sorting for files and media assets.
*   **SEO**: Improved package metadata and documentation for better discoverability.
*   **Refactor**: Cleaned up internal permission handling logic.

* Added iOS support (Feature parity with Android).
* Added `getAllAudios()` to fetch audio files.
* Added `getAllDocuments()` to fetch document files (pdf, doc, xls, ppt, txt).
* Added `getDCIM()` to fetch camera roll media.
* Added `keyword` search support for all getter methods.
* Integrated internal permission handling (manual request no longer required).
* Refactored `permission_handler` as a direct dependency.

## 0.0.3
* added screenshot demo

## 0.0.2
* just trying to change the name mediagetter to media_getter

## 0.0.1
* can get images videos files also from download folder files