ARP Spoofing Detection and Defense
Overview-The main purpose of this project is to use Address Resolution Protocol to evaluate methods of detecting
 and preventing ARP spoofing.
Using virtual networks, we simulate an attacker, a defender, a gateway, and a remote sender.
Using a Python based program, we can use ARP entries to evaluate defensive techniques.

Installation-
sudo apt update
sudo apt install python3 python3-scapy iproute2 iputils-ping tcpdump wireshark
sudo bash setup.sh

Testing-
Connectivity:

sudo ip netns exec arp-victim ping -c 4 198.51.100.10

Security Monitor on seperate terminal:

sudo ip netns exec arp-victim python3 arp_detector.py

Cleanup-
sudo bash cleanup.sh

Purpose- This project was made for specifically a virtual network used to test traffic and network security with ARP.
