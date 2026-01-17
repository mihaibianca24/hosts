!/bin/bash

validate_ip() {
    local ip=$1

    if [[ $ip =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        IFS='.' read -ra OCTETS <<< "$ip"
        for octet in "${OCTETS[@]}"; do
            if (( octet > 255 )); then
                return 1
            fi
        done
        return 0
    else
        return 1
    fi
}
check_dns_association() {
         local hostname=$1
         local expected_ip=$2
         local dns_server=${3:-8.8.8.8}
     esolved_ip=${nslookup "$hostname" "$dns_server" 2>/dev/null | awk '/^Adress: / { print $2 }' | tail -n1)
         if [[ -z "$resolved_ip" ]]; then
             return 1
         elif [[ "$resolved_ip" == "$expected_ip" ]]; then
             echo "OK: Asocierea este corecta ($resolved_ip)"
             return 0
         else
             echo "NU: Asocierea este diferita - gasit $resolved_ip, asteptat $expected_ip"
             return 1
         fi
}

while read -r line; do
    [[ -z "$line" || "$line" =~ ^# ]] && continue

    ip=$(echo "$line" | awk '{print $1}')
    hostname=$(echo "$line" | awk '{print $2}')
    if [[ "$ip" == "127.0.0.1" || "$ip" == "::1" ]] && continue
    [[ -z "$hostname" ]] && continue

    echo ""
    echo "Verificare: $hostname = $ip" 

    if validate_ip "$ip"; then
        echo "da $ip ($hostname) - Valid"
    else
        echo "nu $ip ($hostname) - Invalid"
    fi
done < /etc/hosts

