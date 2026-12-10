#!/usr/bin/env bash
# Installs kind v0.33.0 into /usr/local/bin, creates the cluster from kubernetes/kind-config.yaml
# (unless a cluster named kind exists), then builds both images and loads them into the cluster.
# Writes /usr/local/bin/kind, files in /tmp, ~/.kube/config, the Docker images and the kind node.
# Writes nothing into your repo. Safe to run twice.
set -euo pipefail

echo "== 2/6 create the cluster from kubernetes/kind-config.yaml (skipped when a cluster named kind exists)"
clusters="$(kind get clusters)"
if grep -qx kind <<<"${clusters}"; then
  echo "cluster kind exists, skipped"
else
  kind create cluster --config kubernetes/kind-config.yaml --wait 5m
fi

echo "== 3/6 build tasks-api:local"
docker build -t tasks-api:local services/tasks-api

echo "== 4/6 build title-normalizer:local"
docker build -t title-normalizer:local services/title-normalizer

echo "== 5/6 save both images to /tmp"
docker image save --output /tmp/tasks-api.tar tasks-api:local
docker image save --output /tmp/title-normalizer.tar title-normalizer:local

echo "== 6/6 load both images into the cluster"
kind load image-archive /tmp/tasks-api.tar
kind load image-archive /tmp/title-normalizer.tar

kubectl get nodes
