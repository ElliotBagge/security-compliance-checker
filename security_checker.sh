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



visa_banner
visa_systeminfo
kontrollera_brandvagg

