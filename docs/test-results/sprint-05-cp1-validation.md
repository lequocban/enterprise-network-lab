# Sprint 5 buổi 2 — CP1 nối firewall và định tuyến

**Kết quả** CP1 ĐẠT ngày 09/11/2026. Lab `/LAB-NETWORK/test_import/Enterprise-Network-Integrated.unl`. Cấu hình và ping lấy từ console người thực hành. Allowed VLAN, các dòng startup và tài nguyên được đối chiếu trực tiếp qua EVE API/console lúc 20:34 Asia/Saigon. [Sơ đồ người thực hành cung cấp](../../screenshots/sprint-05/cp1-topology.png) · [Snapshot console và API](sprint-05-cp1-checks.json).

- **T01 và Campus.** CORE1 e1/2, CORE2 e1/0 và FW1 Gi0/0 vào bridge `T01-VLAN90`. SVI90 `.2/.3` up/up. RSTP thấy `Desg FWD` trên CORE1 và `Root FWD` trên CORE2. HSRP90 dùng VIP `10.255.0.6`, CORE1 Active và CORE2 Standby. Các trunk hai Core đều chỉ cho phép `10,20,30,40,50,60,99`. PC-IT↔PC-ACC nhận đủ 10/10 mỗi chiều sau warm-up.
- **FW1 và ba vùng.** ASAv 9.8(1), routed mode. Gi0/0 inside `10.255.0.1/29`, Gi0/1 outside `10.255.0.9/29` nối T02 hiện hữu, Gi0/2 dmz `10.10.100.1/24` nối DMZ-WEB. Cả ba up/up. Ba ACL ingress chặn transit trong giai đoạn dựng route. FW ping hai Core, VIP90 và hai Edge đều 5/5. ARP của VIP `.6` là `0000.0c07.ac5a` trên inside.
- **Route và tracking.** FW có sáu route HQ qua `.6` và ping PC-IT 5/5. SLA1 tới EDGE1 `.10` trả `OK`, RTT 1 ms và track1 Up. Default qua `.10` nằm trong RIB, backup `.11` distance 10 có trong cấu hình. Hai Core có default qua FW `.1`. Object90 Up trên cổng T01 từng Core, gắn cho sáu nhóm HSRP VLAN10–60 với decrement20. Hai Edge đều có bảy route HQ/DMZ `/24` qua FW `.9`.
- **Hồi quy WAN.** EDGE1 nhận 4/6 prefix từ iBGP/eBGP và EDGE2 nhận 6/6, khớp CP0. Hai Edge ping INET `192.0.2.10` với nguồn Lo100 tương ứng đều 10/10.
- **Lưu cấu hình.** Người thực hành xác nhận đã lưu năm thiết bị. Các dòng startup đọc trực tiếp xác nhận SVI90, object90, sáu binding HSRP và default trên hai Core, bảy route trên mỗi Edge, cùng route/track/SLA schedule và ba ACL binding trên FW1. Phạm vi kiểm là các dòng trích trong snapshot. Restart và restore thuộc buổi 8.
- **Tài nguyên tại mốc kiểm.** API EVE 6.2.0-4 có 15 node đang chạy trong lab, gồm 4 IOL, 7 QEMU và 4 VPCS. RAM 41%, swap 0%, CPU 12%, disk 13%. Hai router và hai PC Branch dừng ở thời điểm chụp.

CP1 xác nhận kết nối trực tiếp, bảng route và tracking ở trạng thái ổn định. Phép thử chuyển default và HSRP thuộc checkpoint failover. Luồng client xuyên FW, PAT và HTTP publish thuộc các buổi tiếp theo.
