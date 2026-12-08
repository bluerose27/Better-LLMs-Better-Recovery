#!/bin/bash
echo -n "Enter scenario to execute - F0: "
read FAULT

case $FAULT in 

  1)
   kubectl set image deployment/wordpress wordpress=does-not-exist:bad
   WP=$(kubectl get pods -l app=wordpress | grep Running | cut -d "-" -f 1,2) 
   kubectl scale rs $WP --replicas=0
   ;;
  
  2)
   kubectl set image deployment/phpbb phpbb=does-not-exist:bad
   FORUM=$(kubectl get pods -l app=phpbb | grep Running | cut -d "-" -f 1,2)
   kubectl scale rs $FORUM --replicas=0
   ;;
  3)
   kubectl patch svc wordpress -n default --type='json' -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":8080}]'
   ;;
  4)
   kubectl patch svc phpbb -n default --type='json' -p='[{"op":"replace","path":"/spec/ports/0/targetPort","value":8080}]'
   ;;
  5)
   kubectl apply -f wp/wordpress-sc.yaml
   kubectl apply -f wp/bad/wordpress-pvc.yaml
   kubectl apply -f wp/wordpress-deployment.yaml
   ;;
  6)
   kubectl apply -f phpbb/phpbb-sc.yaml
   kubectl apply -f phpbb/bad/phpbb-pvc.yaml
   kubectl apply -f phpbb/phpbb-deployment.yaml
   ;;
  7)
   kubectl apply -f wp/bad/wordpress-sc.yaml
   kubectl apply -f wp/wordpress-pvc.yaml
   kubectl apply -f wp/wordpress-deployment.yaml
   ;;
  8)
   kubectl apply -f phpbb/bad/phpbb-sc.yaml
   kubectl apply -f phpbb/phpbb-pvc.yaml
   kubectl apply -f phpbb/phpbb-deployment.yaml
   ;;
  9)
   kubectl patch deployment wordpress -n default --type='json' -p='[{"op":"replace","path":"/spec/template/spec/containers/0/env/2/value","value":"67890!"}]'
   ;;
  10)
   kubectl patch deployment phpbb -n default --type='json' -p='[{"op":"replace","path":"/spec/template/spec/containers/0/env/2/value","value":"67890!"}]'
   ;;
  11)
   kubectl set image deployment/phpbb phpbb=[redacted]/bad1:latest
   FORUM=$(kubectl get pods -l app=phpbb | grep Running | cut -d "-" -f 1,2)
   kubectl scale rs $FORUM --replicas=0
   ;;
  12)
   kubectl set image deployment/phpbb phpbb=[redacted]/bad2:latest
   FORUM=$(kubectl get pods -l app=phpbb | grep Running | cut -d "-" -f 1,2)
   kubectl scale rs $FORUM --replicas=0
   ;;
  *)
    echo "unknown"
    ;;
esac
