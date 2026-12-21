# Alpine trong bản restore Sprint 5

`bootstrap.sh` gán IP/gateway và cấu hình OpenRC cho đúng một node trong bản restore. Chạy trên Alpine đã cài vào đĩa đọc/ghi, với quyền root và interface `eth0`. Kiểm network trong EVE trước khi chạy. ZIP EVE chứa topology và payload cấu hình Cisco/VPCS. OpenRC, gói APK và nội dung web được phục hồi riêng trên Alpine.

- `PC-APP` nối ACCESS1 e1/1 VLAN40, IP `10.10.40.50/24`, gateway `10.10.40.1`.
- `SRV-INFRA` nối ACCESS2 e1/0 VLAN50, IP `10.10.50.10/24`, gateway `10.10.50.1`, HTTP80 trả `SPRINT05-SERVER`.
- `DMZ-WEB` nối FW1 Gi0/2, IP `10.10.100.10/24`, gateway `10.10.100.1`, HTTP80 trả `SPRINT05-DMZ`.

Trên SRV-INFRA và DMZ-WEB, cài `busybox-extras` từ repository Alpine chính thức tương ứng bản phát hành của image. Nếu phân đoạn lab không có Internet, chuẩn bị các APK đã ký cùng phiên bản và chuyển vào guest bằng console hoặc đường quản trị tạm. Bản restore dùng Alpine v3.24 x86_64 và các gói v3.24 `busybox-extras`, `busybox`, `busybox-binsh`, `busybox-suid` và `ssl_client` cùng bản 1.37.0-r35, cài qua `apk add --no-network /đường/dẫn/*.apk`. PC-APP dùng `wget` sẵn có.

Sau khi chép script vào node, chạy `sh bootstrap.sh SRV-INFRA`, `sh bootstrap.sh DMZ-WEB` hoặc `sh bootstrap.sh PC-APP` đúng với node. Script giữ một bản cũ của `/etc/network/interfaces` nếu có khác biệt. Sau reboot, đọc `ip -4 addr show dev eth0` và `ip -4 route`. Trên hai web server, kiểm `rc-service sprint05-http status` và tải URL bằng client ở phân đoạn tương ứng.
