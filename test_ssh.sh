#!/bin/bash

ssh_status="permitrootlogin unknown"

if [ "${ssh_status,,}" = "permitrootlogin no" ]; then
    echo "PASS: Root-inloggning är avstängd"
elif [ "${ssh_status,,}" = "permitrootlogin yes" ]; then
    echo "FAIL: Root-inloggning är tillåten"
elif [ "${ssh_status,,}" = "permitrootlogin prohibit-password" ]; then
    echo "FAIL: Root-inloggning med SSH-nyckel kan vara tillåten"
else
    echo "UNKNOWN: Kunde inte tolka SSH-inställningen"
fi