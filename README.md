# Kubernetes RBAC - Indirect Secret Access Lab

A hands-on Kubernetes RBAC security lab.

## Overview

This lab demonstrates how a ServiceAccount with permission to create Pods may indirectly access Secrets mounted into those Pods in the same namespace.

## Environment

- Kubernetes
- Kind local cluster
- kubectl
- Namespace: rbac-lab
- ServiceAccount: pod-creator

This is a local Kind cluster running in Google Cloud Shell, not GKE or a production environment.

## Expected Results

- create pods: yes
- get secrets: no

The ServiceAccount creates a Pod that mounts a synthetic Secret as a volume.

Expected lab output: `LAB_ONLY_CONFIDENTIAL_2026`

## Reproduce

Run `chmod +x reproduce.sh` and then `./reproduce.sh`.

## Security Takeaway

Pod creation permissions should be carefully restricted because they may allow indirect access to Secrets available to Pods in the namespace.

## Disclaimer

This is an educational proof of concept using synthetic data in a local Kind cluster. It demonstrates a known Kubernetes security consideration, not a newly discovered vulnerability.
