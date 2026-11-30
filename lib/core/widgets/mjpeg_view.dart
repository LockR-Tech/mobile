/// Xem luồng MJPEG (`multipart/x-mixed-replace`) của camera drone (F1-G16).
///
/// - Android / iOS: đọc luồng HTTP, tách từng ảnh JPEG theo dấu đầu FFD8 / cuối FFD9, vẽ ảnh mới nhất.
/// - Web: dùng thẻ `<img>` của trình duyệt (Flutter web không đọc dần được một phản hồi không bao giờ kết thúc).
library;

export 'mjpeg_view_io.dart' if (dart.library.js_interop) 'mjpeg_view_web.dart';
