# Sprint 5, buổi 8 — Export, restore và cold reboot

**TC19 và TC20 đạt trên bản restore đã bootstrap.** Người thực hành xác nhận chốt Sprint 5 ngày 21/12/2026 với các follow-up trong [báo cáo bàn giao](../sprint-reports/sprint-05-report.md).

## Gói bàn giao và phạm vi

- Checkpoint gốc `sprint-05-checkpoint-2026-12-21.zip`, SHA-256 `8ba3e2684a038ddf5903e060b1ed486db5eab13a568beea3cc806d7f84779cb3`. Export EVE nguồn được bổ sung cấu hình đã lưu lấy trực tiếp qua console vì payload Core/Access trong export gốc còn cũ và FW1 chưa có payload boot. Cấu hình Branch và các VPCS đã có payload giữ theo bản nguồn. PC-OUT dùng startup dựng từ IP/gateway đã xác nhận.
- ZIP restore cô lập gốc `sprint-05-restore-isolated-2026-12-21.zip`, SHA-256 `73d4eb2a14313f00fab193edb6e22bec996342800e838afc921ec1f8503b06d1`. Cả hai ZIP gốc đạt CRC/XML, có 22 node, 25 bridge, 53 đầu nối và 19 payload Cisco/VPCS trùng byte theo tên thiết bị. Hai ZIP gốc lưu tại workspace. Các ZIP chia sẻ đã lược bỏ dòng xác thực FW1 và có SHA-256 riêng. [Bản chia sẻ và hash](../../eve-exports/README.md#sprint-05--checkpoint-và-restore-cô-lập-21122026).
- Bản lab đã thử là `/LAB-NETWORK/SPRINT05-RESTORE-2026-12-21-113707-B/Enterprise-Network-Integrated.unl`. Node và bridge ID tăng 26, console port và bridge ID không trùng lab nguồn. QEMU dùng định danh riêng. RAM Alpine của bản này là 768 MiB/node. Bản import thử đầu tiên dùng offset 64 có IOL tự dừng sau start. Các node thử đã được dừng và lượt nghiệm thu dùng bản B.
- [Bootstrap Alpine](../../configs/servers/sprint-05/README.md) bổ sung IP/gateway, runlevel OpenRC và trang HTTP. ZIP không mang filesystem Alpine. Trên bản restore dùng package ký của Alpine v3.24 và `apk add --no-network` cho hai web server.

## TC19 — Persistence trên bản restore

Lần boot từ ZIP nạp cấu hình vào running ở các Core và IOSv, nhưng startup ban đầu thiếu ACL hoặc BGP. Các cổng WAN đang dùng trên EDGE1/2, ISP1/2 và INET-TEST cần `no shutdown` sau import. Agent xác nhận cấu hình đã nạp, mở đúng cổng WAN trong topology rồi `write memory` trên bản restore. FW1 có static PAT DMZ, bốn dynamic PAT và ba binding ACL.

Đã stop/start đủ 22 node trên bản restore. Hai Core giữ ACL và vai trò HSRP, FW1 giữ static PAT/ACL và Track 1 Up, các tiến trình BGP đã lên lại. Bảy VPCS giữ IP/gateway, gồm PC-GUEST và PC-OUT. Ba Alpine có boot ID mới và tự lên IP/gateway. Hai dịch vụ HTTP trên SRV-INFRA và DMZ-WEB tự chạy qua OpenRC và trả đúng nội dung khi kiểm sau reboot, trước khi thực hiện bất kỳ bootstrap bổ sung nào.

## TC20 — Kiểm thử xuyên mạng sau restore

- IT ↔ Accounting đạt 10/10 mỗi chiều, hai VPCS Branch ping gateway đạt 10/10. Đây là phép thử Campus và gateway LAN từng Branch.
- PC-APP ping INET 8/10 ở mẫu đầu. Mẫu lặp sau hội tụ đạt 10/10, PAT VLAN40 tăng 10 hit, HTTP tới SRV-INFRA và DMZ-WEB đều trả đúng marker.
- Guest ping được gateway và INET. Ping tới Server và DMZ bị chặn tại ACL VLAN60. HR nhận HTTP 200 từ SRV-INFRA, ping cùng máy chủ bị chặn và các counter permit/deny tương ứng tăng. Sau thử, PC-APP được đưa lại vào VLAN40.
- INET-TEST tải được file 13 byte có nội dung `SPRINT05-DMZ` qua `10.255.0.9:80`. PC-OUT không ping được PC-IT và đúng dòng deny của ACL outside tăng.

Cold reboot và bootstrap trong buổi này áp dụng cho bản restore B. DMZ-WEB của lab nguồn vẫn là cấu hình runtime tại mốc đọc, còn PC-GUEST nguồn đang dừng sau sự cố ở buổi 7. PC-GUEST boot và hoạt động trên bản restore. Cách ly được kiểm qua lab ID, console port và bridge ID. Kết quả là kiểm chức năng, kèm một mẫu ICMP bị mất gói trước khi kiểm lại đạt.

## Cách lặp lại

Import ZIP restore cô lập vào thư mục trống. Nếu chạy đồng thời với lab khác trên cùng EVE, kiểm console port và bridge ID của cả hai lab. Boot, kiểm running, bật lại các interface WAN dùng thực tế nếu chúng ở trạng thái shutdown sau import, lưu startup Cisco và chuẩn bị ba Alpine theo bootstrap. Sau cold reboot, kiểm HSRP, BGP, Track 1, route tới mạng PAT, dịch vụ HTTP và các luồng permit/deny. Khi thử HTTP từ INET-TEST, cấu hình probe dùng Loopback100 làm nguồn theo chính sách outside.
