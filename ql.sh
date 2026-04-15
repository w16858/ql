#!/bin/bash

echo "== 开始清理日志 =="

# 1. 清理系统日志
echo "[1] 清理 /var/log"
find /var/log -type f -exec truncate -s 0 {} \;

# 2. 清理 journalctl
echo "[2] 清理 journalctl"
journalctl --rotate
journalctl --vacuum-time=1s

# 3. 清理登录记录
echo "[3] 清理登录记录"
> /var/log/wtmp
> /var/log/btmp
> /var/log/lastlog

# 4. 清理 auth 日志（SSH/IP记录）
echo "[4] 清理 auth.log / secure"
> /var/log/auth.log 2>/dev/null
> /var/log/secure 2>/dev/null

# 5. 清理 bash 历史
echo "[5] 清理命令历史"
history -c
> ~/.bash_history

# 6. 清理 XUI / xray / v2ray 日志
echo "[6] 清理 XUI / Xray"
rm -rf /etc/x-ui/*.log 2>/dev/null
rm -rf /usr/local/x-ui/*.log 2>/dev/null
rm -rf /var/log/xray 2>/dev/null
rm -rf /var/log/v2ray 2>/dev/null

# 7. 删除可能的数据库（连接/IP记录）
echo "[7] 删除 XUI 数据库（慎用）"
rm -f /etc/x-ui/x-ui.db 2>/dev/null
rm -f /usr/local/x-ui/x-ui.db 2>/dev/null

# 8. 清理临时文件
echo "[8] 清理临时文件"
rm -rf /tmp/*
rm -rf /var/tmp/*

# 9. 清理用户缓存
echo "[9] 清理缓存"
apt-get clean 2>/dev/null
yum clean all 2>/dev/null


echo "[10] 清理 OpenVPN 日志与痕迹"

# 1. 常见 OpenVPN 日志文件
rm -f /var/log/openvpn.log 2>/dev/null
rm -f /var/log/openvpn/*.log 2>/dev/null
rm -f /etc/openvpn/*.log 2>/dev/null
rm -f /var/log/openvpn-status.log 2>/dev/null

# 2. 状态 / 连接记录文件
rm -f /etc/openvpn/server/*.log 2>/dev/null
rm -f /etc/openvpn/server/*.status 2>/dev/null
rm -f /var/run/openvpn/*.log 2>/dev/null
rm -f /var/run/openvpn/*.pid 2>/dev/null

# 3. IP分配 / 客户端记录
rm -f /etc/openvpn/ipp.txt 2>/dev/null
rm -f /etc/openvpn/openvpn-status.log 2>/dev/null

# 4. systemd journal（OpenVPN服务日志）
journalctl --rotate 2>/dev/null
journalctl --vacuum-time=1s 2>/dev/null

# 5. 保险：grep 清理残留（只清日志目录）
find /var/log -type f -name "*openvpn*" -exec truncate -s 0 {} \; 2>/dev/null

echo "== 清理完成 =="
