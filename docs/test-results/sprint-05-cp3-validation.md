# Sprint 5, buổi 4 — Campus ACL và khôi phục sau khi node dừng

Lab `/LAB-NETWORK/test_import/Enterprise-Network-Integrated.unl`, ngày 19/11/2026.

**CP3 đạt.** Sau khi thử lại HR và Guest, PC-APP về VLAN40 với `10.10.40.50/24` qua `10.10.40.1`. Đã đối chiếu running và startup của ACCESS1 e1/1 và kiểm lại HTTP 200 từ PC-APP.

## Sự cố

- Windows khởi động lúc khoảng 18:35, VMware bật EVE khoảng 18:39. Log VMware ghi nhận hoạt động của VM qua khoảng 19:27–19:33, khi các node được bật lại.
- Access log EVE ghi lượt khởi động của CORE1 lúc 19:29:55 và CORE2 lúc 19:29:58, tiếp theo là các node còn lại. Các log web và wrapper đã đọc chưa ghi được thao tác dừng hay lỗi giải thích sự cố. Chưa có nhật ký kernel của máy EVE để xác minh nguyên nhân gốc.
- Sau khi các node chạy lại, bốn ACL và binding trên mỗi Core bị mất, ACCESS1 e1/1 trở về VLAN20 và hai Alpine mất IP/gateway runtime. Tệp trang HTTP trên SRV-INFRA vẫn còn.

## Khôi phục và lưu

- Khôi phục `S5-V20-IN`, `S5-V30-IN`, `S5-V40-IN`, `S5-V60-IN` trên CORE1 và CORE2. Mỗi Core có đủ 20 dòng ACL và bốn binding ingress trên SVI tương ứng. Kiểm lại CORE1 Active và CORE2 Standby, kể cả VLAN60.
- Khôi phục ACCESS1 e1/1 vào VLAN40 cho PC-APP. ACCESS2 e1/0 đã có VLAN50 cho SRV-INFRA trong startup.
- `write memory` trả `[OK]` trên CORE1, CORE2 và ACCESS1. Đọc lại startup-config và đối chiếu từng ACL theo thứ tự, từng binding SVI và access VLAN của PC-APP.
- Gán lại IP/gateway runtime trên PC-APP `10.10.40.50/24` qua `10.10.40.1` và SRV-INFRA `10.10.50.10/24` qua `10.10.50.1`. Chạy lại BusyBox HTTP trên `10.10.50.10:80`, document root `/srv/sprint05-server`. Các thiết lập được lưu cho lần khởi động tiếp theo ở bước chốt buổi dưới đây.

## Kiểm chứng

- **TC05, IT.** Người thực hành nhận ICMP 10/10, HTTP 200 có marker `SPRINT05-SERVER` và thấy counter deny tăng với TCP81. Sau khôi phục, hồi quy IT → Accounting và IT → INET đều 10/10.
- **TC06, HR.** Sau khôi phục, PC-APP tại VLAN30 nhận HTTP 200 có marker, ICMP tới cùng server nhận 0/3. PC-HR nhận ICMP type 3 code 13 khi ping server.
- **TC07, Accounting.** Sau khôi phục, PC-APP tại VLAN40 nhận ICMP 10/10 và HTTP 200 có marker. Thử TCP81 bị từ chối. Hồi quy Accounting → IT đạt 10/10.
- **TC08, Guest.** Trước sự cố, người thực hành xác nhận PC-GUEST ping VIP 3/3, INET 10/10, và nhận ICMP type 3 code 13 từ CORE1 cho Server, DMZ, Branch và transit. Sau sự cố, EVE báo PC-GUEST đang chạy nhưng phiên console kiểm tra không trả dữ liệu. Dùng PC-APP tạm ở VLAN60 với IP `10.10.60.50/24`. VIP đạt 3/3 và INET đạt 10/10 ở mẫu chính sau một gói trùng trong lượt warm-up. Các đích IT, HR, Accounting, Management, Server, DMZ, hai Branch và transit đều bị chặn. Counter deny trên CORE1 tăng lần lượt 7, 1, 1 và 1 ở dòng 50, 60, 70 và 80.

Transcript startup, kết quả probe và nhật ký sự cố được lưu trong thư mục làm việc `ai-agent/sprint-05-cp3-recovery/`.

## Chốt buổi 4

- Đã lưu lại và xác nhận startup-config trên 10 thiết bị Cisco đang chạy gồm CORE1/2, ACCESS1/2, FW1, EDGE1/2, ISP1/2 và INET-TEST. Kiểm lại bốn binding ACL trên mỗi Core, VLAN40 trên ACCESS1 e1/1 và VLAN50 trên ACCESS2 e1/0.
- PC-IT, PC-HR và PC-ACC lưu thành công vào `startup.vpc`. Console PC-GUEST không trả dữ liệu ở lần chốt buổi. Lần lưu trước ngày 11/11 đã xác nhận tạo `startup.vpc`. Hai site Branch và DMZ-WEB đang dừng khi chốt buổi.
- PC-APP và SRV-INFRA lưu địa chỉ và gateway hiện hành vào `/etc/network/interfaces`, có OpenRC `networking` trong runlevel `boot`. SRV-INFRA có dịch vụ `sprint05-http` trong runlevel `default`, phụ thuộc `networking`. Đã đọc lại file, kiểm cấu hình OpenRC và nhận HTTP 200 kèm `SPRINT05-SERVER` từ PC-APP sau lưu. Phép thử khởi động lại và phục hồi theo kế hoạch ở buổi 8.
