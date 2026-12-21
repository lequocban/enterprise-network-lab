# Sprint 5, buổi 6 — Failover Edge/ISP

Lab `/LAB-NETWORK/test_import/Enterprise-Network-Integrated.unl`. Phép thử dùng client VLAN40 và INET-TEST trong topology mô phỏng.

**CP5 đạt về chức năng.** TC16 ghi nhận gián đoạn khoảng 158 giây giữa hai phản hồi ICMP. Các thiết bị đã trở về trạng thái vận hành bình thường sau phép thử.

## Baseline

FW1 Track 1 Up, default qua EDGE1 `10.255.0.10`, default dự phòng qua EDGE2 `10.255.0.11`. EDGE1 chọn ISP1 `10.255.0.18`. EDGE2 có đường dự phòng qua ISP2 `10.255.0.22` với Local Preference 100. INET-TEST ban đầu chọn chiều về mạng PAT `10.255.0.8/29` qua ISP2 `203.0.113.5`. PC-APP ping INET đạt 10/10 trong mẫu chính và truy cập được Server VLAN cùng DMZ. INET-TEST tải thành công 13 byte qua static PAT TCP80.

## TC14 — Ngắt T03

Người thực hành shutdown `EDGE1 Gi0/1`. EDGE1 mất peer ISP1 và chọn iBGP qua EDGE2 `10.255.0.11`. EDGE2 đi qua ISP2 `10.255.0.22`. FW1 vẫn Track 1 Up và dùng default qua EDGE1. Mẫu ping có 120/120 phản hồi duy nhất, hai phản hồi trùng. Sau `no shutdown`, interface và peer ISP1 trở lại, route EDGE1 về `10.255.0.18` và mẫu hồi quy đạt 10/10. Không có timestamp từng gói để tính thời gian hội tụ.

## TC15 — Dừng EDGE1

Người thực hành dừng EDGE1. FW1 ghi Track 1 Down/Timeout và dùng default dự phòng `10.255.0.11` với distance 10. Khi EDGE1 còn dừng, INET-TEST mở giao dịch HTTP mới và lưu file 13 byte chứa `SPRINT05-DMZ`. Mẫu ping có 169/183 phản hồi, mất 14 gói ở hai cụm seq 7–9 và 140–150, rồi tiếp tục nhận reply tới seq 182. Thiếu snapshot bảng route của EDGE2 trong lúc EDGE1 dừng. Sau khi EDGE1 lên lại, agent xác nhận Track 1 Up, default FW1 về `.10`, EDGE1 chọn lại ISP1 `.18`.

## TC16 — Ngắt T04

Lần đầu người thực hành shutdown `EDGE2 Gi0/1`. FW1 giữ Track 1 Up và default qua EDGE1. INET-TEST vẫn chọn đường về ISP2 trong mẫu lúc lỗi. EDGE2 ghi peer ISP2 down lúc 22:43:42. ISP2 chỉ ghi peer EDGE2 down lúc 22:44:56, ngay sau lệnh mở lại cổng. Hold time đàm phán là 180 giây. PC-APP nhận 50/122 phản hồi, mất seq 19–90 và có một gói trùng. Lượt này xác nhận phục hồi sau hoàn nguyên, chưa chứng minh chiều về tự chuyển khi T04 còn down.

Agent lặp lại ca với chiều về qua ISP2 sau khi reset riêng phiên INET-TEST ↔ ISP1 và đợi cả hai peer Established. Khi T04 down, FW1 giữ Track 1 Up và default `10.255.0.10`. ISP2 ban đầu vẫn dùng EDGE2 `10.255.0.21`, sau đó ghi `hold time expired` và chuyển route tới mạng PAT qua ISP1 `10.255.0.33`. INET-TEST chọn lại ISP1 `203.0.113.1`.

PC-APP gửi mỗi giây một probe. Tổng cộng 194 gói gửi, 37 phản hồi, mất 157 gói từ seq 5 đến 161. Khoảng cách giữa hai phản hồi seq 4 và 162 khoảng 158 giây theo timestamp thu tại console. Agent xác nhận chuỗi seq 167–171 có reply trong lúc `EDGE2 Gi0/1` vẫn administratively down. Sau khi mở lại T04, interface up/up, peer ISP2 trở lại và EDGE2 có đủ hai đường Local Preference 200 qua EDGE1 và 100 qua ISP2. FW1 vẫn dùng `.10`; INET-TEST tải lại thành công 13 byte từ DMZ qua static PAT sau hoàn nguyên.
