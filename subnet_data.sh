#!/usr/bin/env bash

# Subtle ANSI colors (enabled only in interactive terminals)
if [[ -t 1 ]]; then
    RESET=$'\e[0m'
    DIM=$'\e[2m'
    BOLD=$'\e[1m'
    CYAN=$'\e[36m'
    GREEN=$'\e[32m'
    YELLOW=$'\e[33m'
    MAGENTA=$'\e[35m'
    RED=$'\e[31m'
else
    RESET="" DIM="" BOLD="" CYAN="" GREEN="" YELLOW="" MAGENTA="" RED=""
fi

verbose=0
input=""

# Parse arguments (-v/--verbose can be placed before or after the CIDR)
for arg in "$@"; do
    case "$arg" in
        -v|--verbose) verbose=1 ;;
        -h|--help)
            echo "${BOLD}Usage:${RESET} subnet [-v] <IP>/<CIDR>"
            exit 0
            ;;
        *) input="$arg" ;;
    esac
done

# Validate IP/CIDR format
if [[ -z "$input" || "$input" != */* ]]; then
    echo "${RED}Error:${RESET} invalid format." >&2
    echo "${BOLD}Usage:${RESET} subnet [-v] <IP>/<CIDR>  ${DIM}(e.g., subnet 192.2.1.29/25)${RESET}" >&2
    exit 1
fi

ip="${input%/*}"
cidr="${input#*/}"

# Validate CIDR range (0-32)
if ! [[ "$cidr" =~ ^[0-9]+$ ]] || (( cidr < 0 || cidr > 32 )); then
    echo "${RED}Error:${RESET} CIDR must be between 0 and 32." >&2
    exit 1
fi

# Validate IPv4 format and octet range (0-255)
if ! [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "${RED}Error:${RESET} invalid IPv4 address." >&2
    exit 1
fi

# Split IP octets
IFS='.' read -r o1 o2 o3 o4 <<< "$ip"
for octet in "$o1" "$o2" "$o3" "$o4"; do
    if (( 10#$octet < 0 || 10#$octet > 255 )); then
        echo "${RED}Error:${RESET} octet '$octet' out of range (0-255)." >&2
        exit 1
    fi
done

# Convert IP octets to a 32-bit integer (force base 10)
ip_int=$(( (10#$o1 << 24) | (10#$o2 << 16) | (10#$o3 << 8) | 10#$o4 ))

# Calculate subnet mask, Network ID, and Broadcast address via bitwise operations
if (( cidr == 0 )); then
    mask_int=0
else
    mask_int=$(( (0xFFFFFFFF << (32 - cidr)) & 0xFFFFFFFF ))
fi

net_int=$(( ip_int & mask_int ))
bcast_int=$(( net_int | (~mask_int & 0xFFFFFFFF) ))

# Format integer with thousands commas (e.g., 16777214 -> 16,777,214)
format_num() {
    local num="$1" res=""
    while (( ${#num} > 3 )); do
        res=",${num: -3}${res}"
        num="${num:0:${#num}-3}"
    done
    printf "%s%s" "$num" "$res"
}

# Calculate usable hosts and networks in class
host_bits=$(( 32 - cidr ))
if (( cidr == 32 )); then
    usable_hosts=1
elif (( cidr == 31 )); then
    usable_hosts=2
else
    usable_hosts=$(( (1 << host_bits) - 2 ))
fi
hosts_str=$(format_num "$usable_hosts")

if (( cidr >= 8 )); then
    nets_in_class=$(( 1 << (cidr - 8) ))
    nets_str=$(format_num "$nets_in_class")
else
    nets_str="N/A"
fi

# Convert a 32-bit integer back to dotted-decimal notation
int_to_ip() {
    local n=$1
    printf "%d.%d.%d.%d" \
        $(( (n >> 24) & 255 )) \
        $(( (n >> 16) & 255 )) \
        $(( (n >> 8) & 255 )) \
        $(( n & 255 ))
}

# Convert a 32-bit integer to dotted 8-bit binary notation
int_to_bin() {
    local n=$1 bin="" i
    for (( i=31; i>=0; i-- )); do
        bin+=$(( (n >> i) & 1 ))
        (( i == 24 || i == 16 || i == 8 )) && bin+="."
    done
    printf "%s" "$bin"
}

ip_str=$(int_to_ip "$ip_int")
mask_str=$(int_to_ip "$mask_int")
net_str=$(int_to_ip "$net_int")
bcast_str=$(int_to_ip "$bcast_int")

if (( verbose )); then
    echo "${DIM}$(int_to_bin "$ip_int")${RESET} ${DIM}->${RESET} (${BOLD}${ip_str}${RESET})"
    echo "${DIM}$(int_to_bin "$mask_int")${RESET} ${DIM}->${RESET} (${CYAN}${mask_str}${RESET})"
    echo "${DIM}---------------------------------${RESET}"
    echo "${DIM}$(int_to_bin "$net_int")${RESET} ${DIM}->${RESET} (${GREEN}${net_str}${RESET} ${DIM}NetworkID${RESET})"
    echo "${DIM}$(int_to_bin "$bcast_int")${RESET} ${DIM}->${RESET} (${YELLOW}${bcast_str}${RESET} ${DIM}Broadcast${RESET})"
    echo "${DIM}---------------------------------${RESET}"
    printf "${DIM}%-18s${RESET} %s\n" "CIDR:" "${BOLD}/${cidr}${RESET}"
    printf "${DIM}%-18s${RESET} %s\n" "Usable hosts:" "${MAGENTA}${hosts_str}${RESET}"
    printf "${DIM}%-18s${RESET} %s\n" "Networks (class):" "${CYAN}${nets_str}${RESET}"
else
    printf "${DIM}%-18s${RESET} %s\n" "IP:" "${BOLD}${ip_str}${RESET}"
    printf "${DIM}%-18s${RESET} %s\n" "Subnet mask:" "${CYAN}${mask_str}${RESET}"
    printf "${DIM}%-18s${RESET} %s\n" "Network ID:" "${GREEN}${net_str}${RESET}"
    printf "${DIM}%-18s${RESET} %s\n" "Broadcast address:" "${YELLOW}${bcast_str}${RESET}"
    printf "${DIM}%-18s${RESET} %s\n" "Usable hosts:" "${MAGENTA}${hosts_str}${RESET}"
    printf "${DIM}%-18s${RESET} %s\n" "Networks (class):" "${CYAN}${nets_str}${RESET}"
fi

