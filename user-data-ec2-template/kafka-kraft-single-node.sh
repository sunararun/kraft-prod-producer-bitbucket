#!/bin/bash
set -euxo pipefail
exec > >(tee /var/log/kafka-setup.log) 2>&1

KAFKA_VERSION="4.4.0"
KAFKA_HOME=/opt/kafka
DATA_DIR=/var/lib/kafka/data
CONFIG=$KAFKA_HOME/config/kraft-single.properties

dnf install -y java-21-amazon-corretto-headless tar gzip

id kafka &>/dev/null || useradd -r -s /sbin/nologin kafka

curl -fsSL --retry 5 -o /tmp/kafka.tgz \
  "https://archive.apache.org/dist/kafka/${KAFKA_VERSION}/kafka_2.13-${KAFKA_VERSION}.tgz"
mkdir -p $KAFKA_HOME $DATA_DIR
tar -xzf /tmp/kafka.tgz -C $KAFKA_HOME --strip-components=1

TOKEN=$(curl -fsS -X PUT http://169.254.169.254/latest/api/token \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
PRIVATE_IP=$(curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/local-ipv4)

cat > $CONFIG <<EOF
process.roles=broker,controller
node.id=1
controller.quorum.bootstrap.servers=localhost:9093

listeners=PLAINTEXT://0.0.0.0:9092,CONTROLLER://localhost:9093
advertised.listeners=PLAINTEXT://${PRIVATE_IP}:9092,CONTROLLER://localhost:9093
controller.listener.names=CONTROLLER
inter.broker.listener.name=PLAINTEXT
listener.security.protocol.map=PLAINTEXT:PLAINTEXT,CONTROLLER:PLAINTEXT

log.dirs=${DATA_DIR}
num.partitions=3
default.replication.factor=1
min.insync.replicas=1
offsets.topic.replication.factor=1
transaction.state.log.replication.factor=1
transaction.state.log.min.isr=1
share.coordinator.state.topic.replication.factor=1
share.coordinator.state.topic.min.isr=1

log.retention.hours=24
log.retention.bytes=1073741824
log.segment.bytes=268435456
message.max.bytes=1048576
EOF

chown -R kafka:kafka $KAFKA_HOME /var/lib/kafka

if [ ! -f $DATA_DIR/meta.properties ]; then
  CLUSTER_ID=$($KAFKA_HOME/bin/kafka-storage.sh random-uuid)
  runuser -u kafka -- $KAFKA_HOME/bin/kafka-storage.sh format \
    --standalone -t "$CLUSTER_ID" -c $CONFIG
fi

cat > /etc/systemd/system/kafka.service <<EOF
[Unit]
Description=Apache Kafka (KRaft)
After=network-online.target
Wants=network-online.target

[Service]
User=kafka
Environment="KAFKA_HEAP_OPTS=-Xms768m -Xmx768m"
ExecStart=${KAFKA_HOME}/bin/kafka-server-start.sh ${CONFIG}
ExecStop=${KAFKA_HOME}/bin/kafka-server-stop.sh
Restart=on-failure
LimitNOFILE=100000
SuccessExitStatus=143

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now kafka