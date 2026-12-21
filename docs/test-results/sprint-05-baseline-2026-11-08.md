# Sprint 5 buổi 1 — Baseline Campus/WAN

**Ngày kiểm baseline:** 08/11/2026, Asia/Saigon. **Nguồn A/B:** agent đăng nhập API và telnet console EVE theo yêu cầu người thực hành. **Kết quả:** Gate A/B đạt baseline đại diện. Gate C được bổ sung từ output người thực hành, chốt CP0 ngày 09/11/2026.

## Định danh và thao tác

Lab `/LAB-NETWORK/test_import/Enterprise-Network-Integrated.unl`, EVE `192.168.38.130`, version6.2.0-4. Ban đầu bốn IOL dừng, bảy IOSv và sáu VPCS chạy. Agent bật CORE1/CORE2/ACCESS1/ACCESS2 rồi thu show/ping; không cấu hình, save, wipe/import hoặc gây lỗi. Các node giữ chạy sau kiểm.

Raw console và snapshot API nằm trong [thư mục evidence](sprint-05-baseline-2026-11-08). Mốc thu khoảng04:48–04:50 UTC, tức11:48–11:50 Asia/Saigon; timestamp chính xác nằm trong từng file. Credential không lưu vào artifact.

## Actual

- SVI10–60 hai Core up/up. Mẫu cuối `CORE1-hsrp-final.txt`/`CORE2-hsrp-final.txt`: đủ sáu nhóm CORE1 Active priority110/CORE2 Standby priority100, VIP/peer đúng.
- Po1 SU hai member P trên hai Core; Po11 SU hai member P ở CORE1/ACCESS1 trong lượt Campus sau boot.
- PC-IT `10.10.20.20/24`, gateway `.20.1`; PC-ACC `10.10.40.20/24`, gateway `.40.1`. Mẫu chính cuối IT→ACC và ACC→IT có đủ reply seq1–10, 10/10 mỗi chiều. Warm-up có mất gói đầu, tách khỏi mẫu chính.
- EDGE1 Lo100 `198.51.100.11`→INET `192.0.2.10`:10/10; EDGE2 Lo100 `.12`→cùng đích:10/10.
- EDGE1 best/default/target qua ISP1 `.18` LP200. EDGE2 best/default/target qua iBGP `.10` LP200, còn đường ISP2 LP100. Các peering Edge và hai peer INET Established theo bảng prefix nhận.
- INET route lookup `10.255.0.9` trúng `10.255.0.8/29`, best qua ISP1 `203.0.113.1`; có đường BGP thay thế từ ISP2. Đây là return prefix cho PAT dự kiến; FW `.9` chưa tồn tại để kiểm traffic.
- Snapshot API cuối:4 IOL/7 QEMU/6 VPCS, mem33%, swap0%, CPU12%, disk13%. Chưa có `free -h`/`uptime` shell và chưa thêm ASAv/Alpine; không suy thành đủ tải Sprint5 hoặc full-load PASS.

## Mẫu khởi động và giới hạn

Lượt đầu bắt lúc switch vừa boot: HSRP Init/Speak, channel SD/member suspended/waiting, VPCS báo gateway unreachable. Các output này giữ nguyên trong raw. Sau khi chờ, LACP lên đủ P, ping đạt10/10; mẫu HSRP cuối đầy đủ Active/Standby. Không thay đổi cấu hình để có kết quả này, không dùng mẫu đầu kết luận lỗi mới.

Gate A đạt kiểm Campus đại diện. Gate B đạt baseline WAN/return T02 và có snapshot API tài nguyên. Lỗi Po1 một member và ngoại lệ CEF vẫn theo phạm vi bàn giao cũ.

## Gate C và CP0 — 09/11/2026

- **C1 đạt.** Người thực hành xác nhận CORE1 e1/2, CORE2 e1/0, ACCESS2 e1/0 và ACCESS1 e1/1 đều chưa nối dây. Output chạy trên từng cổng có cấu hình mặc định và access VLAN1.
- **C2 đạt.** `Linux-test` dùng Alpine 3.24.2 với root ext4 đọc/ghi. Sau khi xử lý đường Cloud0 và DNS, `apk add busybox-extras` cài thành công 1.37.0-r31. `wget` tới `127.0.0.1:8080` nhận `HTTP/1.1 200 OK`, 17 byte và nội dung `SPRINT05-HTTP-OK`. Header ghi `09 Nov 2026 12:20:22 GMT`, tức 19:20:22 Asia/Saigon. Người thực hành dừng tiến trình Web thử sau phép đo.
- **C3 đạt phần kiểm cú pháp.** `telnet 10.255.0.9 80 ?` trên INET-TEST hiện `/source-interface` và `/stream`. Thử kết nối với nguồn Loopback100 và lấy HTTP response qua FW thuộc buổi 5.

**CP0 đạt.** Kết quả HTTP thuộc loopback của node thử. Kiểm Web qua DMZ, tự khởi động dịch vụ sau reboot, tải sau thêm FW và nghiệm thu INT-05 thuộc các mốc tiếp theo.
