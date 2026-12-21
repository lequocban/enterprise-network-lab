# Sprint 5, buổi 7 — Core transit, HSRP và điểm lỗi đơn FW1

**CP6 đạt về chức năng, có điểm theo dõi về gói trùng ở VLAN60.** TC17 và TC18 đã được kiểm bằng probe thật và kiểm lại sau hoàn nguyên.

Kiểm trên lab `/LAB-NETWORK/test_import/Enterprise-Network-Integrated.unl` theo TC17 và TC18. Các thao tác gây lỗi chỉ thực hiện trên node, cổng thuộc từng ca và hoàn nguyên trước ca tiếp theo.

## Kiểm tra và khôi phục baseline

Lúc bắt đầu, PC-APP ping INET đạt 5/5 và mở được HTTP DMZ. SRV-INFRA vẫn lắng nghe TCP80 nhưng không tới được gateway VLAN50. PC-ACC cũng không tới được gateway. ACCESS2 không phản hồi console, cả hai Core chưa thấy CDP từ ACCESS2. Khởi động lại riêng ACCESS2 khôi phục console, các trunk và ping từ SRV-INFRA tới gateway. Ở lượt đầu ngắt T01 của CORE1, CORE2 lên Active và FW1 vẫn chặn Outside → HQ, trong khi probe HQ không ra được INET. Sau hoàn nguyên, ACCESS1 phản hồi CLI thiếu ổn định, PC-IT và PC-APP gặp lỗi tới gateway. Agent khởi động lại ACCESS1 từ startup đã kiểm. PC-APP trở lại VLAN40 và sau hội tụ, HTTP Server/DMZ cùng ping INET hoạt động. Agent bật loopback runtime trên SRV-INFRA trong lúc kiểm HTTP cục bộ.

## TC17 — Mất riêng từng đường T01

- **CORE1 Ethernet1/2 down.** Track 90 trên CORE1 Down. CORE2 lên Active cho sáu VLAN người dùng và VLAN90, gồm VIP chiều về `10.255.0.6` trên FW1. Sau hội tụ, PC-APP ở VLAN40 ping INET 10/10 và nhận HTTP 200 kèm `SPRINT05-DMZ`. Packet từ PC-OUT tới PC-IT bị chặn, counter deny outside tăng. PC-APP ở VLAN30 nhận HTTP 200 kèm `SPRINT05-SERVER` nhưng ping server 0/3. Counter permit TCP80 và deny tới VLAN50 trên CORE2 đều tăng.
- **CORE2 Ethernet1/0 down.** Track 90 trên CORE2 Down, CORE1 giữ Active ở bảy nhóm. PC-APP ping INET 10/10 và nhận HTTP 200 từ DMZ khi transit dự phòng còn down. Sau hoàn nguyên, CORE1 Active, CORE2 Standby. Phiên HTTP mới từ INET-TEST qua static PAT tải được 13 byte.
- **Kiểm Guest khi CORE2 Active.** PC-GUEST không mở được console; EVE báo đã start nhưng node trở về trạng thái dừng. Dùng PC-APP ở VLAN60 và xác nhận egress ổn định trước khi ngắt lại CORE1 Ethernet1/2. Khi CORE2 Active, mẫu chính Guest → INET đạt 10/10, ping tới Server 0/2 và HTTP tới DMZ bị từ chối. `S5-V60-IN` trên CORE2 tăng 10 hit ở dòng permit INET và 3 hit ở dòng deny nội bộ/DMZ. Ping VIP60 có hai lượt nhận thiếu và phản hồi trùng, lượt thứ ba nhận 3/3 phản hồi duy nhất kèm 64 gói trùng. Nguyên nhân gói trùng chưa xác định.

## TC18 — Dừng và khôi phục FW1

Đã đối chiếu running-config và startup-config trước khi dừng FW1. Khi FW1 dừng, PC-IT ↔ PC-ACC vẫn ping 10/10 mỗi chiều. PC-APP ping INET 0/5 và HTTP tới DMZ timeout. Sau khi bật lại, FW1 có Track 1 Up và default qua EDGE1, giữ đủ bốn dynamic PAT, static PAT DMZ và ACL trên ba interface. PC-APP ping INET 10/10 và nhận HTTP 200 từ cả SRV-INFRA lẫn DMZ-WEB. INET-TEST tải lại 13 byte qua static PAT. Agent đăng nhập lại EVE khi phiên API cũ hết hiệu lực trong ca dừng FW1.

## Sau hoàn nguyên

CORE1 Active, CORE2 Standby trên các VLAN người dùng và VLAN90. Hai cổng T01 đã bật lại, cấu hình cổng khớp startup. PC-APP trở về `10.10.40.50/24` trên VLAN40, ping INET 10/10 và nhận HTTP 200 từ DMZ. PC-GUEST đang dừng sau các lần start không giữ được tiến trình.
