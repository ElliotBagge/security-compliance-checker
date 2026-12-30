#!/bin/bash

# Kontrollera antalet argument
if (( $# > 1 )); then
    echo "FEL: Ange högst ett argument åt gången." >&2
    exit 2
fi

# Hanterar argument
if [ "${1:-}" = "--help" ]; then
    echo "Security Compliance Checker"
    echo "Användning: bash security_checker.sh [--help | --version]"
    echo "--help    Visar hjälp"
    echo "--version Visar programmets version"
    exit 0

elif [ "${1:-}" = "--version" ]; then
    echo "Security Compliance Checker version 1.0"
    exit 0

elif [ -n "${1:-}" ]; then
    echo "FEL: Okänt argument: $1"
    exit 1
fi

# Kontrollera att skriptet körs på Linux
if [ "$(uname -s)" != "Linux" ]; then
    echo "FEL: Security Compliance Checker kräver Linux." >&2
    exit 2
fi

# Samlad status för säkerhetskontrollerna
overall_status=0

# Uppdaterar den samlade säkerhetsstatusen
update_status() {
    local result="$1"

    if [ "$result" = "FAIL" ]; then
        overall_status=1
    elif [ "$result" = "UNKNOWN" ] && [ "$overall_status" -ne 1 ]; then
        overall_status=2
    fi
}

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


# Kontrollerar om UFW finns och är aktivt
kontrollera_brandvagg() {

    # Kontrollera att UFW finns installerat
    if ! command -v ufw > /dev/null 2>&1; then
        echo "UNKNOWN: UFW finns inte installerat"
        update_status "UNKNOWN"
        return
    fi

    # Hämta UFW-status
    if ! status=$(sudo ufw status 2>/dev/null); then
        echo "UNKNOWN: Kunde inte läsa UFW-status"
        update_status "UNKNOWN"
        return
    fi

    # Kontrollera om UFW är aktivt
    if echo "$status" | grep -q "^Status: active$"; then
        echo "PASS: UFW är aktivt"
    elif echo "$status" | grep -q "^Status: inactive$"; then
        echo "FAIL: UFW är inaktivt"
        update_status "FAIL"
    else
        echo "UNKNOWN: Kunde inte avgöra UFW-status"
        update_status "UNKNOWN"
    fi
}

# Kontrollerar SSH-serverns root-inloggning
kontrollera_ssh() {
    echo "Kontrollerar SSH-konfiguration..."

    if [ ! -f /etc/ssh/sshd_config ]; then
        echo "UNKNOWN: SSH-konfiguration saknas"
        update_status "UNKNOWN"
        return
    fi

    if ! ssh_config=$(sudo sshd -T 2>/dev/null); then
        echo "UNKNOWN: Kunde inte läsa SSH-konfigurationen"
        update_status "UNKNOWN"
        return
    fi

    ssh_status=$(echo "$ssh_config" | grep -i "^permitrootlogin ")
    echo "SSH-inställning: $ssh_status"

    if [ "${ssh_status,,}" = "permitrootlogin no" ]; then
        echo "PASS: Root-inloggning är avstängd"
    elif [ "${ssh_status,,}" = "permitrootlogin yes" ]; then
        echo "FAIL: Root-inloggning är tillåten"
        update_status "FAIL"
    elif [ "${ssh_status,,}" = "permitrootlogin prohibit-password" ]; then
        echo "FAIL: Root-inloggning med SSH-nyckel kan vara tillåten"
        update_status "FAIL"
    else
        echo "UNKNOWN: Kunde inte tolka SSH-inställningen"
        update_status "UNKNOWN"
    fi
}

# Kontrollerar tillgängliga paketuppdateringar
kontrollera_uppdateringar() {
    echo "Kontrollerar systemuppdateringar..."

    if ! command -v apt >/dev/null 2>&1; then
    echo "UNKNOWN: APT finns inte installerat"
    update_status "UNKNOWN"
    return
fi

if ! resultat=$(apt list --upgradable 2>/dev/null); then
    echo "UNKNOWN: Kunde inte kontrollera systemuppdateringar"
    update_status "UNKNOWN"
    return
fi
    antal=$(printf '%s\n' "$resultat" | grep -c 'upgradable from:')

    if [ "$antal" -gt 0 ]; then
    echo "FAIL: Det finns $antal tillgängliga uppdateringar"
    update_status "FAIL"
    else
    echo "PASS: Inga tillgängliga uppdateringar"
    update_status "PASS"
fi
}

# Kontrollerar filrättigheter för viktiga systemfiler
kontrollera_filrattigheter() {
    echo "Kontrollerar filrättigheter för viktiga systemfiler..."
    for fil in /etc/passwd /etc/shadow /etc/group; do
    echo "Undersöker fil: $fil"

    if [ ! -f "$fil" ]; then
    echo "UNKNOWN: $fil finns inte"
    update_status "UNKNOWN"
    continue
fi

if ! rattigheter=$(stat -c "%a" "$fil" 2>/dev/null); then
    echo "UNKNOWN: Kunde inte läsa rättigheterna för $fil"
    update_status "UNKNOWN"
    continue
fi

echo "Rättigheter för $fil: $rattigheter"

if ! agare=$(stat -c "%U" "$fil" 2>/dev/null); then
    echo "UNKNOWN: Kunde inte läsa ägare för $fil"
    update_status "UNKNOWN"
    continue
fi

if [ "$agare" != "root" ]; then
    echo "FAIL: $fil ägs av $agare istället för root"
    update_status "FAIL"
else
    echo "PASS: $fil ägs av root"
fi

if (( (8#$rattigheter & 8#022) != 0 )); then
    echo "FAIL: $fil har osäkra skrivrättigheter"
    update_status "FAIL"
else
    echo "PASS: $fil har inga osäkra skrivrättigheter"
fi

if [ "$fil" = "/etc/shadow" ]; then
grupp=$(stat -c "%G" "$fil")
if (( (8#$rattigheter & 8#040) != 0 )) && [ "$grupp" != "shadow" ]; then
    echo "FAIL: /etc/shadow är läsbar för en otillåten grupp: $grupp"
    update_status "FAIL"
else
    echo "PASS: /etc/shadow har godkända grupprättigheter"
fi
    if (( (8#$rattigheter & 8#004) != 0 )); then
    echo "FAIL: /etc/shadow är läsbar för övriga användare"
    update_status "FAIL"
else
    echo "PASS: /etc/shadow är inte läsbar för övriga användare"
fi
fi


done
  
}


visa_banner
visa_systeminfo
kontrollera_brandvagg
kontrollera_ssh
kontrollera_uppdateringar
kontrollera_filrattigheter

# Avsluta med den samlade säkerhetsstatusen
exit "$overall_status"

# Om alla kontroller är godkända blir exit-koden 0.

# Om minst en kontroll ger FAIL blir exit-koden 1.

# Om ingen kontroll ger FAIL men minst en ger UNKNOWN blir exit-koden 2.
