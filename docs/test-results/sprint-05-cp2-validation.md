# Sprint 5 buổi 3 — CP2 PAT và ICMP inspection

**CP2 đạt ngày 11/11/2026.** Lab `/LAB-NETWORK/test_import/Enterprise-Network-Integrated.unl`. Người thực hành cấu hình, chạy ping và lưu FW1. Agent kiểm baseline sau boot, phân tích capture và đọc startup-config sau lưu. [WAN sau hội tụ](sprint-05-cp2-wan-recheck.json) · [Log capture và counter](sprint-05-cp2-fw-captures.txt) · [Startup FW1](sprint-05-cp2-startup.json).

- **TC03 đạt.** PC-IT `10.10.20.20`, PC-HR `10.10.30.20`, PC-ACC `10.10.40.20` và PC-GUEST `10.10.60.20` đều ping INET-TEST `192.0.2.10` và nhận đủ `icmp_seq=1` đến `10` trong mẫu chính tại VPCS. ACL inside cho phép echo tới đúng đích. `inspect icmp` nằm trong `global_policy` đang gắn global.
- **TC04 đạt.** Bốn object PAT dịch VLAN20/30/40/60 sang FW outside `10.255.0.9`. `translate_hits` tại mốc capture lần lượt là 23/12/13/11. Trong khoảng `19:43:58` trở đi theo giờ capture, inside có 10 cặp request/reply cho từng PC và outside có tổng 40 cặp dùng `.9`. IT và HR có các lượt gửi chồng thời gian.
- **Deny Branch đạt qua mô phỏng.** `packet-tracer` từ PC-IT tới `10.20.10.20` và `10.30.10.20` kết thúc `Action: drop` với `acl-drop`. Mỗi phép thử khớp đúng deny `/23` trong `S5-INSIDE-IN`, dù route lookup trước đó xác định outside qua `.10`.
- **Lưu cấu hình đạt.** Người thực hành gỡ capture, xác nhận `show capture` rỗng và chạy `wr` nhận `[OK]`. Startup-config có bốn object PAT, hai deny Branch, bốn permit echo theo đích, deny cuối, ACL binding và `inspect icmp` trong policy global. Kiểm restart/restore thuộc buổi 8.

Đợt PC-IT lúc `19:43:30` có 28 request trong khoảng 6 ms. Outside nhận 28 reply và inside thấy 2 reply. Chênh lệch 26 khớp counter inspection drop 26 ở mẫu cộng dồn. Sau đợt đó, hai phía đều ghi 47 cặp request/reply, gồm đủ 40 cặp trong mẫu chính. Nguyên nhân đợt gói dồn chưa xác định. Giữ log để so sánh nếu tái hiện.
