#!/bin/bash

VALID=0
INVALID=0

validate_ip() {
    if [[ $1 =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
        IFS='.' read -ra O <<< "$1"
        [[ ${O[0]} -le 255 && ${O[1]} -le 255 && ${O[2]} -le 255 && ${O[3]} -le 255 ]] && return 0
    fi
    [[ $1 =~ ^([0-9a-fA-F:]+)$ ]] && return 0
    return 1
}

echo "Validare /etc/hosts"
while read ip host; do
    [[ $ip =~ ^# ]] && continue
    [[ -z $ip ]] && continue

    echo "$ip-> $host"
    if validate_ip "$ip"; then
        echo "Valid"
        ((VALID++))
        dns=$(dig +short -x "$ip" 2>/dev/null | head -1)
        [[ -n $dns ]] && echo "  DNS: $dns"
    else
        echo "Invalid"
        ((INVALID++))
    fi
done < "${1:-/etc/hosts}"

echo "Valid: $VALID | Invalid: $INVALID"
