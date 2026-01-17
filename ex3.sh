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

while read -r line; do
    [[ -z "$line" || "$line" =~ ^# ]] && continue

    ip=$(echo "$line" | awk '{print $1}')
    hostname=$(echo "$line" | awk '{print $2}')

    if validate_ip "$ip"; then
        echo "da $ip ($hostname) - Valid"
    else
        echo "nu $ip ($hostname) - Invalid"
    fi
done < /etc/hosts

