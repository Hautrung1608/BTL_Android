# Quản lý chi tiêu cá nhân (Flutter)

Ứng dụng Android ghi lại các khoản thu/chi, theo dõi ngân sách tháng và xem thống kê. Dữ liệu lưu offline bằng SQLite.

## Chức năng

| Màn hình | Nội dung |
|---|---|
| **Tổng quan** | Số dư tháng, tổng thu, tổng chi, thanh tiến độ ngân sách (xanh / cam / đỏ), 5 giao dịch gần nhất |
| **Giao dịch** | Danh sách theo tháng, gom theo ngày; tìm kiếm; lọc Thu/Chi; vuốt sang trái để xóa (có Hoàn tác); chạm để sửa |
| **Thêm / Sửa** | Chọn loại, số tiền (tự thêm dấu chấm hàng nghìn), danh mục có icon, tiêu đề, ngày, ghi chú |
| **Thống kê** | Biểu đồ tròn theo danh mục (kèm %), biểu đồ cột theo ngày trong tháng |
| **Cài đặt** | Đặt ngân sách tháng, thêm dữ liệu mẫu để demo, xóa toàn bộ dữ liệu |

Giao diện Material 3, tiếng Việt, định dạng tiền VNĐ, hỗ trợ chế độ sáng/tối.

## Cấu trúc thư mục

```
lib/
├── main.dart                         # Khởi tạo app, theme, ngôn ngữ vi_VN
├── models/
│   ├── category.dart                 # Enum TxType + danh mục cố định
│   └── app_transaction.dart          # Model giao dịch, toMap/fromMap
├── db/database_helper.dart           # SQLite (sqflite): CRUD
├── providers/transaction_provider.dart  # State (Provider): lọc tháng, tổng hợp, ngân sách
├── utils/formatters.dart             # Định dạng tiền/ngày, bộ nhập số tiền
├── widgets/
│   ├── common.dart                   # MonthSelector, TransactionTile, EmptyState, hộp thoại xác nhận
│   └── charts.dart                   # Biểu đồ tròn + cột (CustomPainter, không cần thư viện)
└── screens/
    ├── home_screen.dart              # Thanh điều hướng dưới
    ├── dashboard_screen.dart
    ├── transactions_screen.dart
    ├── add_edit_transaction_screen.dart
    ├── statistics_screen.dart
    └── settings_screen.dart
test/widget_test.dart                 # Unit test model + formatter
```

Thư viện dùng: `sqflite`, `path`, `provider`, `shared_preferences` (lưu ngân sách), `intl`, `flutter_localizations`.

## Cài đặt và chạy

Yêu cầu: **Flutter 3.22 trở lên**, Android Studio (Android SDK) và một máy ảo hoặc điện thoại Android.

```bash
cd BTL_android

# 1. Sinh thư mục android/ (chỉ cần chạy 1 lần; lib/ và pubspec.yaml được giữ nguyên)
flutter create --project-name expense_manager --org com.btl --platforms android .

# 2. Tải thư viện
flutter pub get

# 3. Chạy test và ứng dụng
flutter test
flutter run
```

Để hiện tên tiếng Việt trên màn hình chính, sửa `android:label` trong
`android/app/src/main/AndroidManifest.xml` thành `"Quản lý chi tiêu"`.

Build file APK: `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`.

## Cơ sở dữ liệu

Bảng `transactions`:

| Cột | Kiểu | Ghi chú |
|---|---|---|
| id | INTEGER PK AUTOINCREMENT | |
| title | TEXT | để trống thì hiển thị tên danh mục |
| amount | REAL | luôn dương |
| type | TEXT | `expense` / `income` |
| category_id | TEXT | ví dụ `food`, `salary` |
| date | INTEGER | millisecondsSinceEpoch |
| note | TEXT | |
