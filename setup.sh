
#!/bin/bash

set -euo pipefail

# Create the four isolated network namespaces
ip netns add arp-victim
ip netns add arp-attacker
ip netns add arp-gateway
ip netns add arp-server

# Create the virtual Ethernet switch
ip link add arp-br0 type bridge
ip link set arp-br0 up

# Create a LAN connection for each device
add_lan_device() {
    NS="$1"
    HOST_IF="$2"
    PEER_IF="$3"
    ADDRESS="$4"
    MAC="$5"

    ip link add "$HOST_IF" type veth peer name "$PEER_IF"

    ip link set "$HOST_IF" master arp-br0
    ip link set "$HOST_IF" up

    ip link set "$PEER_IF" netns "$NS"

    ip -n "$NS" link set "$PEER_IF" name lan0
    ip -n "$NS" link set lan0 address "$MAC"
    ip -n "$NS" addr add "$ADDRESS" dev lan0

    ip -n "$NS" link set lo up
    ip -n "$NS" link set lan0 up
}

# Connect the victim
add_lan_device arp-victim arp-vp arp-vn \
    10.77.0.10/24 02:00:00:00:00:10

# Connect the attacker
add_lan_device arp-attacker arp-ap arp-an \
    10.77.0.20/24 02:00:00:00:00:20

# Connect the gateway
add_lan_device arp-gateway arp-gp arp-gn \
    10.77.0.1/24 02:00:00:00:00:01

# Create the simulated WAN connection
ip link add arp-wg type veth peer name arp-ws

ip link set arp-wg netns arp-gateway
ip link set arp-ws netns arp-server

ip -n arp-gateway link set arp-wg name wan0
ip -n arp-server link set arp-ws name wan0

# Configure the gateway WAN interface
ip -n arp-gateway link set wan0 address 02:00:00:00:01:01
ip -n arp-gateway addr add 198.51.100.1/24 dev wan0
ip -n arp-gateway link set wan0 up

# Configure the remote server
ip -n arp-server link set wan0 address 02:00:00:00:01:10
ip -n arp-server addr add 198.51.100.10/24 dev wan0
ip -n arp-server link set wan0 up
ip -n arp-server link set lo up

# Configure routes to the simulated remote network
ip -n arp-victim route add 198.51.100.0/24 \
    via 10.77.0.1

ip -n arp-attacker route add 198.51.100.0/24 \
    via 10.77.0.1

ip -n arp-server route add 10.77.0.0/24 \
    via 198.51.100.1

# Enable routing on the gateway
ip netns exec arp-gateway sysctl -qw net.ipv4.ip_forward=1

# Initially disable routing on the attacker
ip netns exec arp-attacker sysctl -qw net.ipv4.ip_forward=0

echo "Virtual network successfully created."
echo "All four lab namespaces are isolated."

ip netns list
