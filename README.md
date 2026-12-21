# OTP BOT — bản chạy 24/7 trên VPS riêng

Bot Telegram điều khiển lõi gửi OTP **73 endpoint**, có phân quyền chủ sở hữu, menu nút bấm,
chạy nền tự khởi động lại khi VPS reboot.

---

## 1. Cài trong 1 lệnh (Ubuntu / Debian 20.04 – 24.04)

```bash
# upload cả thư mục này lên VPS, ví dụ /root/otpbot
cd /root/otpbot

# cấp quyền chạy rồi cài
chmod +x *.sh
sudo bash install.sh
```

Script tự động:

- kiểm tra `BOT_TOKEN` trong `bot.env`
- có Docker → dựng container (`restart: unless-stopped` = tự bật lại sau reboot)
- không có Docker → tạo `venv` + service `systemd` (`Restart=always`)

Muốn ép cách chạy:

```bash
sudo bash install.sh --docker     # bắt buộc dùng Docker (tự cài Docker nếu chưa có)
sudo bash install.sh --systemd    # bắt buộc dùng python + systemd
```

Cài xong nó in luôn log 15 dòng cuối. Đúng thì thấy:

```
Bot @Ayaibot_bot dang chay | 73 endpoint
```

---

## 2. Dùng bot

| Bước | Thao tác |
|---|---|
| 1 | Mở bot, gửi `/start` |
| 2 | Bot hỏi mật khẩu → gửi `hqh-2026` (đổi trong `bot.env`, dòng `ACCESS_PASSWORD`) |
| 3 | Từ đó bot **chỉ phục vụ tài khoản của bạn**, người khác nhắn vào chỉ nhận "Bot riêng tư" |

Menu có sẵn:

- 🎯 **Nhập số** — 1 số hoặc nhiều số cách nhau dấu phẩy
- 🔢 **Số lần** — 1 → 500 vòng, mỗi vòng quét toàn bộ 73 endpoint
- ⚙️ **Cài đặt** — nghỉ giữa vòng 2s / 4s / 8s / 15s
- ▶️ **BẮT ĐẦU** / ⏹ **DỪNG** — dừng giữa chừng được, không phải đợi hết
- 📊 **Trạng thái** — tổng vòng, tổng request, lần chạy gần nhất

Tin nhắn tiến trình **tự update từng vòng** (OK bao nhiêu / lỗi bao nhiêu), không spam tin mới.

Lệnh gõ tay: `/start` `/menu` `/status` `/stop`

---

## 3. Quản lý

```bash
sudo bash logs.sh     # xem log realtime
sudo bash stop.sh     # dừng bot
sudo bash start.sh    # chạy lại
sudo bash install.sh  # cập nhật code mới (giữ nguyên data/)
```

Dữ liệu (số đang nhập, số lần, thống kê) nằm ở `data/data.json` — cập nhật code **không mất**.

---

## 4. `/start` không trả lời — kiểm tra theo thứ tự

1. **Bot có đang chạy không?**
   ```bash
   bash logs.sh
   ```
   - Docker: `docker compose ps` phải thấy `otpbot` trạng thái `Up`
   - systemd: `systemctl status otpbomb` phải thấy `active (running)`
   - Không thấy gì → chưa cài: `sudo bash install.sh`

2. **Log có báo lỗi token?**
   - `TOKEN SAI hoac bi thu hoi` → token bị BotFather reset, lấy token mới bỏ vào `bot.env`, chạy lại `install.sh`
   - `Thieu BOT_TOKEN` → `bot.env` thiếu hoặc sai định dạng

3. **Có process khác đang giữ bot không?** (chạy 2 nơi sẽ tranh tin nhắn, lúc trả lời lúc không)
   - Tắt bản đang chạy trên máy tính / hosting cũ, chỉ giữ 1 nơi.

4. **VPS có ra được internet không?**
   ```bash
   curl -s https://api.telegram.org
   ```
   Lỗi → mở firewall / kiểm tra mạng VPS.

5. **Đổi token thì nhớ**: token cũ phải xoá khỏi mọi nơi, tránh 2 nơi cùng poll.

---

## 5. Lưu ý

- Token bot là chìa khoá — **không chia sẻ, không up lên GitHub public**.
- Mỗi lần chạy 1 vòng = 73 request × số điện thoại. Chạy liên tục có thể bị các site chặn IP VPS;
  khi đó cột "Lỗi" tăng, job vẫn chạy tiếp chứ không chết.
- Timeout request 15s, vòng nào quá 45s thì bỏ qua chạy vòng sau (tránh 1 endpoint treo làm kẹt cả job).
- VPS 1GB RAM là đủ (bot ~60–120MB).
