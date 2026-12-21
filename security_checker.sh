#!/bin/bash

# Funktion som visar programmets välkomsttext
visa_banner() {
    echo "================================"
    echo "  SECURITY COMPLIANCE CHECKER   "
    echo "================================"
}

# Funktion som visar datorns namn
visa_systeminfo() {
    datornamn=$(hostname)
    echo "Datorns namn är: $datornamn"
}

# Kontrollerar om UFW finns tillgängligt
kontrollera_brandvagg() {
    if command -v ufw > /dev/null 2>&1; then
        echo "UFW finns installerat"
    else
        echo "UNKNOWN: UFW kunde inte hittas"
    fi
}

# Kontrollerar om UFW finns och är aktivt
kontrollera_brandvagg() {

    # Kontrollera att UFW finns installerat
    if ! command -v ufw > /dev/null 2>&1; then
        echo "UNKNOWN: UFW finns inte installerat"
        return
    fi

    # Hämta UFW-status
    status=$(sudo ufw status 2>/dev/null)
    if [ $? -ne 0 ]; then
    echo "UNKNOWN: Kunde inte läsa UFW-status"
    return
fi

    # Kontrollera om UFW är aktivt
    if echo "$status" | grep -q "^Status: active$"; then
        echo "PASS: UFW är aktivt"

    elif echo "$status" | grep -q "^Status: inactive$"; then
        echo "FAIL: UFW är inaktivt"

    else
        echo "UNKNOWN: Kunde inte avgöra UFW-status"
    fi
}

# Kontrollerar SSH-serverns root-inloggning
kontrollera_ssh() {
    echo "Kontrollerar SSH-konfiguration..."

    if [ ! -f /etc/ssh/sshd_config ]; then
        echo "UNKNOWN: SSH-konfiguration saknas"
        return
    fi

    if ! ssh_config=$(sudo sshd -T 2>/dev/null); then
    echo "UNKNOWN: Kunde inte läsa SSH-konfigurationen"
    return
fi

ssh_status=$(echo "$ssh_config" | grep -i "^permitrootlogin ")
    echo "SSH-inställning: $ssh_status"

    if [ "${ssh_status,,}" = "permitrootlogin no" ]; then
    echo "PASS: Root-inloggning är avstängd"
elif [ "${ssh_status,,}" = "permitrootlogin yes" ]; then
    echo "FAIL: Root-inloggning är tillåten"
elif [ "${ssh_status,,}" = "permitrootlogin prohibit-password" ]; then
    echo "FAIL: Root-inloggning med SSH-nyckel kan vara tillåten"
else
    echo "UNKNOWN: Kunde inte tolka SSH-inställningen"
fi



}


visa_banner
visa_systeminfo
kontrollera_brandvagg
kontrollera_ssh

