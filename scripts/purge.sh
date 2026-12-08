#!/bin/bash
kubectl delete service wordpress --ignore-not-found
kubectl delete deployment wordpress --ignore-not-found
kubectl delete statefulset wordpress-db --ignore-not-found
kubectl delete service wordpress-db --ignore-not-found
kubectl delete service phpbb --ignore-not-found
kubectl delete deployment phpbb --ignore-not-found
kubectl delete service phpbb-db --ignore-not-found
kubectl delete statefulset phpbb-db --ignore-not-found
kubectl delete pvc wordpress-data --ignore-not-found
kubectl delete pvc bad --ignore-not-found
kubectl delete pvc phpbb-data --ignore-not-found
kubectl delete pvc phpbb-data-bad --ignore-not-found
kubectl delete sc phpbb-data-sc --ignore-not-found
kubectl delete sc phpbb-data-sc-bad --ignore-not-found
kubectl delete sc auto-ebs-sc --ignore-not-found
kubectl delete sc bad --ignore-not-found
