// Nạp Maps JavaScript API cho bản web. Trên Android/iOS không cần làm gì.
export 'maps_loader_stub.dart'
    if (dart.library.js_interop) 'maps_loader_web.dart';
