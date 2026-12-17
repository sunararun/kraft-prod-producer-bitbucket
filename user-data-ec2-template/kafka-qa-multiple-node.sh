#!/bin/bash
set -e
KAFKA_VERSION=3.9.0

# --- packages and user ---
dnf install -y java-17-amazon-corretto-headless xfsprogs wget
useradd -r -m kafka || true

# --- data disk (Nitro instances show it as nvme1n1) ---
DEV=/dev/nvme1n1
blkid $DEV || mkfs.xfs $DEV
mkdir -p /data
echo "$DEV /data xfs defaults,noatime 0 2" >> /etc/fstab
mount -a
mkdir -p /data/zookeeper /data/kafka/broker /data/kafka/controller
chown -R kafka:kafka /data

# --- OS tuning ---
echo "vm.swappiness=1" > /etc/sysctl.d/99-kafka.conf && sysctl --system
echo "kafka - nofile 100000" > /etc/security/limits.d/kafka.conf

# --- install Kafka ---
cd /opt
wget -q https://archive.apache.org/dist/kafka/$KAFKA_VERSION/kafka_2.13-$KAFKA_VERSION.tgz
tar xzf kafka_2.13-$KAFKA_VERSION.tgz
ln -s kafka_2.13-$KAFKA_VERSION kafka
chown -R kafka:kafka /opt/kafka*

# --- per-node IDs from the instance tag "NodeId" (1, 2 or 3) ---
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
NODE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/tags/instance/NodeId)
IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/local-ipv4)

cat > /etc/kafka-node.env <<EOF
NODE_ID=$NODE_ID
BROKER_ID=$NODE_ID
CONTROLLER_ID=$((2999 + NODE_ID))
PRIVATE_IP=$IP
EOF

echo "$NODE_ID" > /data/zookeeper/myid
chown kafka:kafka /data/zookeeper/myid