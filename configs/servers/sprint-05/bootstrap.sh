#!/bin/sh
set -eu

case "${1:-}" in
    PC-APP) address=10.10.40.50; gateway=10.10.40.1; marker= ;;
    SRV-INFRA) address=10.10.50.10; gateway=10.10.50.1; marker=SPRINT05-SERVER ;;
    DMZ-WEB) address=10.10.100.10; gateway=10.10.100.1; marker=SPRINT05-DMZ ;;
    *) echo "Usage: sh bootstrap.sh PC-APP|SRV-INFRA|DMZ-WEB" >&2; exit 2 ;;
esac

test "$(id -u)" -eq 0
test -x /etc/init.d/networking
ip link show eth0 >/dev/null
if [ -n "$marker" ] && [ ! -x /bin/busybox-extras ]; then
    echo "Install the signed Alpine busybox-extras package first." >&2
    exit 1
fi

mkdir -p /etc/network
interfaces=$(mktemp)
trap 'rm -f "$interfaces"' EXIT
cat > "$interfaces" <<EOF
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address $address/24
    gateway $gateway
EOF
if [ -e /etc/network/interfaces ] && ! cmp -s "$interfaces" /etc/network/interfaces; then
    cp -n /etc/network/interfaces /etc/network/interfaces.before-sprint05
fi
install -m 0644 "$interfaces" /etc/network/interfaces
ifquery eth0 >/dev/null
rc-update add networking boot
rc-service networking status || rc-service networking start
ip link set lo up
ip link set eth0 up
ip address replace "$address/24" dev eth0
ip route replace default via "$gateway" dev eth0

if [ -n "$marker" ]; then
    case "$1" in
        SRV-INFRA) webroot=/srv/sprint05-server ;;
        DMZ-WEB) webroot=/srv/sprint05-dmz ;;
    esac
    mkdir -p "$webroot"
    printf '%s\n' "$marker" > "$webroot/index.html"
    cat > /etc/init.d/sprint05-http <<EOF
#!/sbin/openrc-run
command=/bin/busybox-extras
command_args="httpd -f -p $address:80 -h $webroot"
command_background=true
pidfile=/run/sprint05-http.pid
depend() {
    need networking
}
EOF
    chmod 0755 /etc/init.d/sprint05-http
    rc-update add sprint05-http default
    rc-service sprint05-http status || rc-service sprint05-http start
    wget -q -T 5 -O - "http://$address/" | grep -Fx "$marker"
fi

sync
