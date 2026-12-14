# PNote Native (iPadOS — SwiftUI + Apple PencilKit 120Hz)

Phiên bản **Native iPadOS** sử dụng trực tiếp **Apple PencilKit** (mượt 120Hz ProMotion ~9ms, chống tì lòng bàn tay cấp phần cứng y hệt GoodNotes & Apple Notes) và **Apple PDFKit**.

## Cách tự tạo file `PNote.ipa` miễn phí trên Windows (không cần máy Mac)

1. Tạo 1 repository mới trên GitHub (ví dụ `PNote-iPad`) rồi đẩy thư mục `d:\Projects\PNote-iPad` lên:
   ```powershell
   cd d:\Projects\PNote-iPad
   git init
   git add .
   git commit -m "Initial PNote Native iPadOS app"
   git branch -M main
   git remote add origin https://github.com/<TEN_GITHUB_CUA_BAN>/PNote-iPad.git
   git push -u origin main
   ```
2. Vào tab **Actions** trên GitHub → đợi khoảng 3 phút cho workflow **Build PNote iPad IPA** chạy xong.
3. Tải file **`PNote-iPad-IPA`** (chứa `PNote.ipa`) về máy Windows.
4. Cài lên iPad miễn phí bằng **Sideloadly** (cắm cáp USB từ Windows sang iPad) hoặc **AltStore / SideStore** (tự gia hạn qua Wi-Fi).
