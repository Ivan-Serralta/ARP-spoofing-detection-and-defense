
#!/bin/bash

# Remove only the namespaces created for this project.
for ns in arp-victim arp-attacker arp-gateway arp-server
do
    ip netns del "$ns" 2>/dev/null || true
done

# Remove the project's virtual interfaces if any remain.
for iface in arp-vp arp-ap arp-gp arp-wg arp-ws
do
    ip link del "$iface" 2>/dev/null || true
done

# Remove the project's virtual switch.
ip link del arp-br0 2>/dev/null || true

echo "ARP project network removed."
