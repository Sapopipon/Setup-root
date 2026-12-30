#!/bin/bash
# Script para habilitar acceso root por SSH
# Ejecutar como root o con sudo

set -e

echo "=== Configurar acceso root SSH ==="

# 1. Establecer nueva contraseña para root
echo "Ingresa la nueva contraseña para root:"
passwd root

# 2. Modificar configuración de SSH
SSHD_CONFIG="/etc/ssh/sshd_config"

# Backup antes de modificar
cp "$SSHD_CONFIG" "${SSHD_CONFIG}.bak.$(date +%F_%H%M%S)"

# Habilitar PermitRootLogin
if grep -q "^PermitRootLogin" "$SSHD_CONFIG"; then
    sed -i 's/^PermitRootLogin.*/PermitRootLogin yes/' "$SSHD_CONFIG"
else
    echo "PermitRootLogin yes" >> "$SSHD_CONFIG"
fi

# Habilitar PasswordAuthentication
if grep -q "^PasswordAuthentication" "$SSHD_CONFIG"; then
    sed -i 's/^PasswordAuthentication.*/PasswordAuthentication yes/' "$SSHD_CONFIG"
else
    echo "PasswordAuthentication yes" >> "$SSHD_CONFIG"
fi

# 3. Reiniciar servicio SSH (detecta el nombre según la distro)
if systemctl list-unit-files | grep -q "^sshd.service"; then
    systemctl restart sshd
elif systemctl list-unit-files | grep -q "^ssh.service"; then
    systemctl restart ssh
else
    service sshd restart 2>/dev/null || service ssh restart
fi

echo "=== Listo. Acceso root por SSH habilitado. ==="
