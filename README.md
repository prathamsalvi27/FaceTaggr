# FaceTagger 🏷️

A SwiftUI iOS app that scans your photo library, detects faces using Apple's Vision framework, and lets you tag people by name. Same person gets auto-tagged across photos using face embeddings and clustering. Fully on-device — no data leaves your phone.

---

## Features

- 📸 Scans your entire photo library and finds photos with faces
- 🔍 Detects faces using `VNDetectFaceRectanglesRequest` from Vision framework
- 🟨 Shows bounding boxes around every detected face
- 🏷️ Tap any bounding box to tag a person with a name
- 🔗 Same person gets auto-tagged across other photos using face embedding + clustering
- 📄 Paginated scanning — loads photos in batches as you scroll
- 🔒 Fully on-device — no internet, no cloud, no data leaves your phone

---

## Tech Stack

| What | How |
|---|---|
| Language | Swift |
| UI | SwiftUI |
| Architecture | MVVM |
| Face Detection | Vision (`VNDetectFaceRectanglesRequest`) |
| Face Embeddings | Vision (`VNGenerateImageFeaturePrintRequest`) |
| Photo Library | PhotoKit (`PHAsset`, `PHImageManager`) |
| Storage | UserDefaults |
| Concurrency | Swift Concurrency (`async/await`, `Task.detached`) |

---

## How Face Tagging Works

```
Scan photo library (paginated)
        ↓
Detect faces → VNDetectFaceRectanglesRequest
        ↓
Crop face region (Y-axis flipped for correct coordinates)
        ↓
Generate embedding → VNGenerateImageFeaturePrintRequest
        ↓
Compare with stored embeddings → computeDistance()
        ↓
Match found → assign existing tag
No match → create new cluster, wait for user to tag
```

---

## Architecture

```
FaceTaggrApp
├── Views
│   ├── PhotoGridView         — paginated photo grid
│   ├── PhotoDetailView       — full image with face bounding boxes
│   ├── FaceBoundingView      — individual face box + tag label
│   ├── PhotoThumbnailView    — grid cell with face count badge
│   └── TagInputView          — bottom sheet to enter name
│
├── ViewModels
│   ├── PhotoGridViewModel    — manages scanning state and photo list
│   └── PhotoDetailViewModel  — manages image loading, embeddings, tags
│
└── Services
    ├── PhotoLibraryService   — PHAsset fetching and image loading
    ├── PhotoScanService      — paginated scanning with delegate pattern
    ├── FaceDetectionService  — Vision face detection
    ├── FaceEmbeddingService  — feature print generation and comparison
    ├── FaceClusterService    — clusters matching faces, manages tags
    └── FaceTagStorageService — bridge between ViewModel and ClusterService
```

---

## Requirements

- iOS 17.0+
- Xcode 15+
- Swift 5.9+
- Real device recommended for best face detection accuracy (Neural Engine)

---

## Installation

1. Clone the repo
```bash
git clone https://github.com/prathamsalvi27/FaceTagger.git
```
2. Open `FaceTagger.xcodeproj` in Xcode
3. Select your team in **Signing & Capabilities**
4. Run on a real device for best results

---

## Limitations

- Face recognition uses `VNGenerateImageFeaturePrintRequest` — a general image similarity API, not a dedicated face recognition model. Accuracy may vary with lighting, angle, and image quality.
- For production-grade face recognition, a CoreML model like MobileFaceNet would give significantly better results.
- Embeddings are stored in UserDefaults — fine for assignment/demo scale, not recommended for thousands of photos in production.

---

## Author

Prathamesh — [github.com/prathamsalvi27](https://github.com/prathamsalvi27)# FaceTaggr
