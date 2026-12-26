# Bản Long Trần Port: ghi chú làm tiếp

## Đã làm
- app/Madeira/LongTranPort.swift (mới, đã thêm vào project.pbxproj): credit cầu vồng, 3 nút, màu cyberpunk.
- Onboarding.swift: credit ở trang chào mừng, nền lưới neon.
- MadeiraApp.swift: mặc định tiếng Việt, tint neon, giao diện tối.
- Thay nền systemGrouped bằng CyberTheme.bg / CyberTheme.card.
- knownRegions thêm vi.
- 26/12: dịch HẾT chuỗi trong app/Madeira/Localizable.xcstrings (xem tools/vi/vi.json). Chưa soát lại trên giao diện.

- Thêm 315 chuỗi viết trực tiếp trong Text/Button/Label... còn thiếu (tổng 1665 mục đã dịch). Sửa "Right stick" thành "Cần analog phải".

## Còn lại (theo thứ tự)
Chạy `python3 tools/vi/scan.py` để xem danh sách (ghi ra tools/vi/scan.json; có cả dương tính giả).
1. Chuỗi nội suy "\(...)": thêm khoá dạng %@ / %lld vào vi.json, xem kiểu biến trong Swift.
2. Chuỗi gián tiếp (title:/detail:/return "..."): nhiều nhất ở GameRecommendations.swift, GameFixToggles.swift, Library.swift, LogSummary.swift. Cần String(localized:) hoặc LocalizedStringKey tại nơi hiển thị; sửa xong phải build để kiểm tra.
3. Đổi .tint(.blue/.teal/...) và thẻ/nút sang cyberpunk: NewLook.swift, ContentView.swift.
4. Build bằng Xcode / GitHub Actions (BUILDING.md). CHƯA build thử.
5. Soát bản dịch trên máy thật ("set", "Present", "Look", "Moves", chữ tràn nút).

## Lưu ý
Mã nguồn GPL-3.0: giữ nguyên bản quyền tác giả gốc, phát hành IPA phải kèm mã nguồn.
