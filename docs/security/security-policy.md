# Sprint 5 — Policy và endpoint kiểm thử

**Chốt ngày 21/12/2026.** Traffic matrix M01–M11 đã được triển khai và kiểm thử trong phạm vi NET-501–504/INT-05, kế thừa Sprint 4 và thiết kế INT-03. [Báo cáo Sprint 5](../sprint-reports/sprint-05-report.md) · [Sprint 4](../sprint-reports/sprint-04-report.md) · [Thiết kế INT-03](../routing/enterprise-integration-design.md).

## Endpoint và vị trí thực thi

- SRV-INFRA: Alpine, `10.10.50.10/24`, gateway `10.10.50.1`, nối ACCESS2 e1/0 access VLAN50. Sprint 5 dùng ICMP/HTTP80, marker `SPRINT05-SERVER`. DHCP/DNS/NTP/Syslog thuộc Sprint 7.
- DMZ-WEB: Alpine, `10.10.100.10/24`, gateway FW `10.10.100.1`, nối FW Gi0/2, HTTP80 marker `SPRINT05-DMZ`.
- PC-APP: Alpine nối ACCESS1 e1/1, mỗi lượt thử dùng một access VLAN và một IP `.50/24` với gateway `.1` tương ứng. Baseline bàn giao dùng VLAN40, `10.10.40.50/24`.
- PC-OUT tạm: `10.255.0.12/29`, gateway FW `.9`, trên T02, dùng kiểm outside→LAN deny.
- T01/Core/FW và T02/Edge giữ cổng/IP INT-03. Xác nhận cổng trống và địa chỉ chưa sử dụng trước nối dây; không suy trạng thái hiện tại từ export cũ.

## Traffic matrix

1. **M01:** IT→Server `.10`: permit ICMP và TCP80; các dịch vụ/đích khác tới VLAN50 deny. ACL ingress SVI20 hai Core.
2. **M02:** HR→Server `.10`: permit TCP80, deny ICMP và các truy cập khác tới VLAN50. ACL ingress SVI30 hai Core. Đây là định nghĩa cụ thể của “HR limited”.
3. **M03:** Accounting→Server `.10`: permit ICMP/TCP80; các truy cập khác tới VLAN50 deny. ACL ingress SVI40 hai Core.
4. **M04:** Guest→HQ/DMZ/Branch/transit deny trên ingress SVI60 cả hai Core. Giữ HSRPv1 hello UDP từ `10.10.60.2` và `.3` tới `224.0.0.2:1985`. Permit ICMP echo tới VIP60 `10.10.60.1` và INET `192.0.2.10` trước các dòng deny. Lưu lượng giữa các host cùng VLAN60 đi ở lớp 2 và nằm ngoài phạm vi ACL SVI.
5. **M05:** IT/HR/Accounting/Guest→INET `192.0.2.10`: permit ICMP echo trên FW, reply qua ICMP inspection, PAT sang FW outside `10.255.0.9`.
6. **M06:** IT/HR/Accounting→DMZ `.10`: permit TCP80 tới IP real và response stateful. Guest deny từ Core.
7. **M07:** INET Lo100 `192.0.2.10`→FW `10.255.0.9:80`: permit bằng static PAT tới DMZ `.10:80`, outside ACL tham chiếu IP real DMZ. HTTP cần response thật; TCP443 chỉ mở sau khi có TLS và phép thử riêng.
8. **M08:** PC-OUT→PC-IT `10.10.20.20`: deny khởi tạo ICMP/new connection trên FW outside. PC-OUT dùng FW làm gateway để packet thật sự tới nơi thực thi ACL.
9. **M09:** DMZ→IT/Server: deny khởi tạo kết nối trên FW dmz; response của HTTP do inside khởi tạo vẫn được phép.
10. **M10:** HQ→hai summary Branch `10.20.10.0/23`, `10.30.10.0/23`: deny trên FW trong Sprint 5; Guest chặn sớm tại Core. INT-06 mới mở IT↔hai Branch bằng ICMP cùng identity NAT/route VPN/chốt chống leak. Không có nghiệm thu liên site trong Sprint 5.
11. **M11:** giữ IT↔Accounting ICMP và quản trị Campus hiện có; ACL Server giới hạn đích VLAN50, không vô tình chặn các luồng Campus khác.

Core ACL stateless phải kiểm cả request/reply và áp cùng policy trên Core dự phòng. FW dùng allow-list cho inside/outside/dmz; security-level không thay matrix. Dynamic PAT chỉ gồm bốn subnet user20/30/40/60, không NAT toàn HQ /16. Identity NAT cho IT↔hai Branch LAN được thiết kế đứng trước PAT nhưng chỉ kích hoạt cùng kiểm chứng VPN Sprint 6. Edge không NAT lần hai; BGP T02 đã có trong baseline Sprint 4.

## Công cụ thử và nghiệm thu

VPCS dùng ICMP. PC-APP dùng `wget`. Bài publish dùng HTTP client IOSv của INET-TEST với nguồn Loopback100. `copy http://10.255.0.9/index.html flash:sprint05-dmz-check.txt` tải 13 byte, đọc lại bằng `more` được `SPRINT05-DMZ`. [Biên bản CP4](../test-results/sprint-05-cp4-validation.md).

Fallback có điều kiện nếu IOSv không làm HTTP client: chuyển PC-APP sau bài ACL sang INET Gi0/2, dự kiến segment mới `203.0.113.8/30`, INET `.9`, probe `.10`, gateway `.9`. Chỉ cấp phát khi cần sau đối chiếu IP Plan/cabling và route chiều về; ghi source thực của bài test, không dùng PC-OUT cùng T02 thay phép thử qua provider.

Permit ICMP: mẫu10 gói sau warm-up; HTTP: status/body hoặc transcript có marker đúng server. Deny: endpoint/route hợp lệ, counter delta/drop/capture tại đúng Core/FW. Sau mất Core transit phải thử lại HR limited/Guest isolation trên CORE2. Ghi trước/trong/sau và hoàn nguyên mỗi failure test; không suy zero-loss từ ping sau hội tụ.

Hồ sơ INT-05 liên kết từng nhóm kiểm thử policy, PAT/DMZ, failover và persistence/restore. [Báo cáo chốt](../sprint-reports/sprint-05-report.md) · [Mốc tích hợp](../enterprise-integration-milestones.md).
