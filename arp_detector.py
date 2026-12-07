
from scapy.all import ARP, sniff
from datetime import datetime

# Trusted IP-to-MAC mappings in our virtual lab
trusted_devices = {
    "10.77.0.1": "02:00:00:00:00:01",
    "10.77.0.10": "02:00:00:00:00:10",
    "10.77.0.20": "02:00:00:00:00:20"
}

alerts = 0
valid_packets = 0


def inspect_packet(packet):
    global alerts, valid_packets

    if not packet.haslayer(ARP):
        return

    arp = packet[ARP]

    ip_address = arp.psrc
    mac_address = arp.hwsrc.lower()

    timestamp = datetime.now().strftime("%H:%M:%S")

    if ip_address not in trusted_devices:
        return

    expected_mac = trusted_devices[ip_address]

    if mac_address != expected_mac:

        alerts += 1

        print("\n==============================")
        print(f"[{timestamp}] SECURITY ALERT")
        print("Suspicious ARP mapping detected!")
        print(f"Claimed IP:   {ip_address}")
        print(f"Expected MAC: {expected_mac}")
        print(f"Received MAC: {mac_address}")
        print(f"Total alerts: {alerts}")
        print("==============================")

    else:

        valid_packets += 1

        print(
            f"[{timestamp}] VALID: "
            f"{ip_address} -> {mac_address}"
        )


print("ARP Security Monitor Started")
print("Monitoring interface: lan0")
print("Waiting for ARP packets...")
print("Press Ctrl+C to stop.\n")

try:
    sniff(
        iface="lan0",
        filter="arp",
        prn=inspect_packet,
        store=False
    )

except KeyboardInterrupt:
    pass

finally:
    print("\n--- Monitoring Summary ---")
    print(f"Valid ARP packets: {valid_packets}")
    print(f"Suspicious packets: {alerts}")
