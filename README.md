# Moshi Dock

Bản dock riêng cho máy Mac của mình, sửa lại từ [Dock Studio](https://github.com/kiichingo/dock-studio) 1.2.1 của kiichingo.

Khác bản gốc:

- Cảnh động chạy bằng Core Animation, app không phải vẽ lại từng khung hình. Có nút tắt chuyển động trong Cài đặt.
- 62 giao diện:
  - Địa điểm: Hà Nội, Hà Nội đêm, Sa Pa, Đèo đêm, Bắc Giang, Thái Bình, Điện Biên Phủ, Huế, Cầu Rồng, Đà Lạt, Sài Gòn, Sài Gòn mưa, Tokyo, Singapore, London, Thượng Hải. Theme thành phố theo giờ thật và thời tiết thật ở nơi đó, tắt được trong Cài đặt.
  - Lịch sử Việt Nam: Lạc Long Quân, Trống đồng, Thánh Gióng, Âu Lạc, Hai Bà Trưng, Bạch Đằng, Thăng Long, Chăm Pa, Quang Trung, Triều Nguyễn.
  - Thiên nhiên và lễ: Trời xanh, Bến sông, Bể cá, Thảo nguyên, Sương mai, Áo len Giáng sinh.
  - Tranh và giấy: Riso, Tranh Đông Hồ, Cắt giấy, Bản vẽ.
  - Đời thường: Cà phê sáng, Tàu Thống Nhất, Tết.
  - Trò chơi: Diablo, Path of Exile, Bit Heroes Quest, Terraria, Minecraft, Đế chế. Hình tự vẽ theo cảm hứng từ game, không lấy file nào của game.
  - Pixel và thế giới khác: Khủng long, Không gian, Phố cổ pixel, Đồng lúa pixel, Cyberpunk.
  - Chất liệu: Gạch bông, Sơn mài, Bút chì, Dây tóc.
  - Nền đơn giản: Kính, Kính trong, Sương mờ, Mực, Phiến đá, Nhôm phẳng, Gỗ óc chó, Quầng sáng.
- Chỉnh được cảnh nhô lên trên dock cao hay thấp, để không che app đang làm.
- Tiếng Việt hoặc tiếng Anh, đổi trong Cài đặt. Có ô tìm trong Cài đặt.
- Lịch và đồng hồ có ngày âm.
- Bấm vào ô nhạc là mở app đang phát. Với trình duyệt thì mở đúng tab.
- Không tự cập nhật. Chỉ chạy trên chip Apple, macOS 26 trở lên.
- Tên, mã app và thư mục cài đặt riêng, nên không đụng tới Dock Studio nếu cài cả hai.

Dựng app: `./build.sh`, cần Xcode. Bản dựng nằm ở `~/Library/Caches/moshi-dock-build`.
