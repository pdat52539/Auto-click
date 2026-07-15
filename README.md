# AutoClicker (Theos tweak) — build bằng GitHub Actions, không cần máy tính

## 1. Tạo repo trên GitHub (từ điện thoại)
1. Vào github.com, đăng nhập, bấm "New repository" (đặt Private nếu muốn).
2. Trong repo, dùng chức năng "Add file → Upload files" để tải lên toàn bộ
   các file trong gói này (giữ nguyên cấu trúc thư mục, kể cả thư mục
   `.github/workflows/`).
3. Commit lên nhánh `main`.

## 2. Build tự động
- Ngay khi bạn push code, tab **Actions** trên GitHub sẽ tự chạy workflow
  "Build AutoClicker deb" trên máy ảo macOS miễn phí của GitHub.
- Build mất khoảng 5–10 phút (do phải tải Theos + iOS SDK).
- Khi xong, vào tab Actions → chọn lần chạy mới nhất → phần "Artifacts"
  → tải file `AutoClicker-deb.zip` (bên trong có `.deb`), mở được ngay
  trên trình duyệt điện thoại.

## 3. Cài lên máy đã jailbreak
- Giải nén, lấy file `.deb`, đưa vào máy (AirDrop/Files/Telegram...).
- Cài bằng Sileo/Zebra: mở app quản lý gói → Install Local Deb → chọn file.
- Sau khi cài, SpringBoard sẽ tự respring.

## 4. Cấu hình vị trí click / bật-tắt
Tweak đọc file preferences tại:
```
/var/mobile/Library/Preferences/com.yourname.autoclicker.plist
```
Ví dụ nội dung (dùng app quản lý file có quyền root như Filza để sửa):
```xml
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
<dict>
    <key>Enabled</key><true/>
    <key>X</key><real>200</real>
    <key>Y</key><real>400</real>
    <key>Interval</key><real>1.5</real>
</dict>
</plist>
```
Sau khi sửa, gửi Darwin notification để tweak reload mà không cần respring
(dùng app terminal như NewTerm + `notifyutil`):
```
notifyutil -p com.yourname.autoclicker/reload
```

## Lưu ý quan trọng
- Đây là kỹ thuật dùng API riêng tư (`IOHIDEventSystemClient`), có thể
  không hoạt động trên mọi phiên bản iOS/jailbreak (đặc biệt rootless
  jailbreak như Dopamine cần điều chỉnh đường dẫn cài đặt sang
  `/var/jb/...`).
- Nếu app đích chặn synthetic touch event (nhiều game/app ngân hàng có
  cơ chế phát hiện), tweak này sẽ không click được — không có cách nào
  vượt qua điều đó một cách đáng tin cậy.
- Muốn đơn giản hơn và ổn định hơn, cân nhắc dùng tool có sẵn như
  AutoTouch, TouchSprite, hoặc Shortcuts + AssistiveTouch macro thay vì
  tự build tweak.
