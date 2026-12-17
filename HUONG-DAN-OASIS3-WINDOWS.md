# Kindle Oasis 3 + máy Windows: các bước cài

Bộ này đã được chỉnh sẵn cho bạn:

- Ảnh vẽ đúng màn **Kindle Oasis 3 (1264 × 1680)**.
- Bố cục mặc định là **Claude**: **mức dùng Tuần** cỡ rất to ở trên cùng; ngay dưới là **Phiên 5 giờ** và **Fable**; rồi đến dải **ngày, âm lịch, thời tiết, AQI**; sau đó là **việc cần làm**, **lịch hôm nay**, **ngày mai**.
- Phần gửi mức dùng Claude chạy trên **Windows** (thư mục `windows/`), không cần Mac.
- Kindle tự làm mới **15 phút/lần** (0h–8h thì 4 tiếng/lần cho đỡ tốn pin).

Xem ảnh mẫu: `preview/preview-claude.png`.

---

## Bước 0: Jailbreak Kindle Oasis 3

Xem firmware: **Cài đặt → Tùy chọn thiết bị → Thông tin thiết bị**. Vào **https://kindlemodding.org** → Jailbreaking, chọn cách hợp với firmware và làm đúng từng bước. Không cần KUAL. Nhớ tắt cập nhật firmware tự động theo hướng dẫn trên trang đó.

## Bước 1: Apps Script (lấy lịch + việc cần làm)

Làm đúng **Phần 1** trong `README.md` (dán `apps_script.gs`, đổi `TOKEN`, thêm Google Tasks API, Deploy dạng Web app, *Who has access: Anyone*).
Kết quả là **DATA_URL** = `<Web app URL>?token=<TOKEN của bạn>`. Giữ kín link này.

## Bước 2: Đưa lên GitHub

Cài **Git for Windows** (https://git-scm.com/download/win) và **GitHub CLI** (https://cli.github.com). Mở **Git Bash**, chạy:

```bash
cd /e/CLAUDE/CODE/kindle-dashboard
bash setup_github.sh
```

Script hỏi tên repo, toạ độ thành phố (Google Maps, chuột phải vào thành phố), và DATA_URL. Xong nó in ra **link ảnh** và tự điền link đó vào `kindle/dashboard/config.sh`.

(Bố cục Claude, cỡ màn Oasis 3 và cỡ chữ đã đặt sẵn trong `.github/workflows/update.yml`, không cần tạo biến `DASH_LAYOUT`.)

## Bước 3: Bật gửi mức dùng Claude từ Windows

1. Đăng nhập Claude Code bản dòng lệnh **một lần**: mở PowerShell, gõ `claude`, làm theo hướng dẫn đăng nhập, xong gõ `/exit`.
   (Kiểm tra: file `C:\Users\<tên bạn>\.claude\.credentials.json` phải có.)
2. Chạy cài đặt (nó hỏi DATA_URL; khi dán, chữ không hiện ra, cứ dán rồi Enter):
   ```powershell
   powershell -ExecutionPolicy Bypass -File E:\CLAUDE\CODE\kindle-dashboard\windows\install.ps1
   ```
3. Thấy dòng `OK {"five_hour":...` là được. Từ giờ Task Scheduler tự chạy ngầm 10 phút/lần (tác vụ tên *Kindle Dashboard - Claude usage*).

Máy tính phải **bật và đăng nhập** thì mới gửi được. Nếu máy ngủ quá 2 giờ, dashboard sẽ ghi **SỐ LIỆU CŨ**. Muốn chạy liên tục: **Settings → System → Power → Screen and sleep → When plugged in, put my device to sleep after: Never**.

Xem nhật ký: `windows\claude_usage.log`.

## Bước 4: Cài lên Kindle

1. Cắm Kindle vào máy tính.
2. Chép thư mục `kindle\dashboard\` vào **gốc ổ Kindle** (thành `Kindle\dashboard\`).
3. Chép `kindle\documents\Dashboard.sh` vào thư mục **documents** của Kindle.
4. Rút cáp, mở "cuốn sách" **Dashboard Lich & Todo** trong Thư viện.

**Thoát:** bấm nút nguồn 1 lần (không được thì giữ ~40 giây).

## Tuỳ chỉnh nhanh (sửa `.github/workflows/update.yml` trên GitHub)

| Muốn | Sửa |
|---|---|
| Chữ to hơn (ít việc hơn) | `DASH_SCALE: "1.3"` |
| Chữ nhỏ hơn (nhiều việc hơn) | `DASH_SCALE: "1.05"` |
| Quay về bố cục lịch (ngày + thời tiết to ở đầu) | Tab Variables tạo `DASH_LAYOUT` = `lich` |
| Đổi tiêu đề "Claude" | `DASH_TITLE` |
| Đổi tần suất làm mới trên Kindle | `INTERVAL_MIN` trong `dashboard/config.sh` trên Kindle |

## Lưu ý

- Ô **Fable** lấy từ danh sách giới hạn theo model mà Claude trả về. Nếu tài khoản của bạn không có giới hạn Fable riêng, ô này ghi "chưa có số liệu Fable".
- Mức dùng lấy qua một địa chỉ nội bộ chưa công bố của Claude, có thể ngừng hoạt động bất cứ lúc nào.
- Lỡ lộ DATA_URL: đổi `TOKEN` trong Apps Script (Deploy → New version), cập nhật secret `DATA_URL` trên GitHub và file `C:\Users\<tên bạn>\.kindle-dashboard-url`.
