#!/bin/bash

status="Status: active"

if echo "$status" | grep -q "^Status: active$"; then
    echo "PASS: UFW är aktivt"
elif echo "$status" | grep -q "^Status: inactive$"; then
    echo "FAIL: UFW är inaktivt"
else
    echo "UNKNOWN: Kunde inte avgöra UFW-status"
fi