# Moshi Dock

Bản dock riêng cho máy Mac của mình, sửa lại từ [Dock Studio](https://github.com/kiichingo/dock-studio) 1.2.1 của kiichingo.

Khác bản gốc:

- Cảnh động chạy bằng Core Animation, app không phải vẽ lại từng khung hình. Có nút tắt chuyển động trong Cài đặt.
- 24 giao diện:
  - Địa điểm: Hà Nội, Sa Pa, Bắc Giang, Tokyo, Singapore, London, Thượng Hải.
  - Đời thường: Cà phê sáng, Tàu Thống Nhất, Tết.
  - Trò chơi: Hầm quỷ, Bờ lưu đày, Anh hùng tí hon, Lòng đất, Khối vuông. Hình tự vẽ, không lấy từ game nào.
  - Chất liệu: Gạch bông, Sơn mài, Bút chì.
  - Nền trơn: Kính, Sương mờ, Mực, Phiến đá, Nhôm phẳng, Gỗ óc chó.
- Chỉnh được cảnh nhô lên trên dock cao hay thấp, để không che app đang làm.
- Tiếng Việt hoặc tiếng Anh, đổi trong Cài đặt. Có ô tìm trong Cài đặt.
- Lịch và đồng hồ có ngày âm.
- Bấm vào ô nhạc là mở app đang phát. Với trình duyệt thì mở đúng tab.
- Không tự cập nhật. Chỉ chạy trên chip Apple, macOS 26 trở lên.
- Tên, mã app và thư mục cài đặt riêng, nên không đụng tới Dock Studio nếu cài cả hai.

Dựng app: `./build.sh`, cần Xcode. Bản dựng nằm ở `~/Library/Caches/moshi-dock-build`.
