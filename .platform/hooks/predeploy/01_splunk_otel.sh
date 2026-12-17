#!/bin/bash
set -euo pipefail

get() { /opt/elasticbeanstalk/bin/get-config environment -k "$1"; }
REALM=$(get SPLUNK_REALM 2>/dev/null || echo au0)
TOKEN=$(get SPLUNK_ACCESS_TOKEN 2>/dev/null || true)

# Java APM agent
curl -fsSL https://github.com/signalfx/splunk-otel-java/releases/latest/download/splunk-otel-javaagent.jar -o /opt/splunk-otel-javaagent.jar
chmod 644 /opt/splunk-otel-javaagent.jar

# No token: keep the deployment going without the collector
if [ -z "$TOKEN" ]; then
  echo "SPLUNK_ACCESS_TOKEN not set; skipping collector setup"
  exit 0
fi

# Collector: update if installed, otherwise install
CONF=/etc/otel/collector/splunk-otel-collector.conf
if [ -f "$CONF" ]; then
  sed -i "s|^SPLUNK_ACCESS_TOKEN=.*|SPLUNK_ACCESS_TOKEN=$TOKEN|" "$CONF"
  systemctl restart splunk-otel-collector
else
  curl -fsSL https://dl.observability.splunkcloud.com/splunk-otel-collector.sh -o /tmp/splunk-otel-collector.sh
  sh /tmp/splunk-otel-collector.sh --realm "$REALM" -- "$TOKEN"
fi