#!/bin/bash

while true
do
  echo -n "Enter workload to bring up (0 - to show options): "
  read INFRA
  
  case $INFRA in 
  
    0)
      echo "1 - WordPress"
      echo "2 - PHPBB (pre)"
      echo "3 - PHPBB (post)"
      echo "4 - Exit script"
      ;;
    1)
     kubectl apply -f wp/wordpress-sc.yaml
     kubectl apply -f wp/wordpress-pvc.yaml
     kubectl apply -f wp/wordpress-deployment.yaml
     kubectl apply -f wp-db/db-statefulset.yaml
     kubectl apply -f wp-db/db-service.yaml
     sleep 30
     WP=$(kubectl get pods -l app=wordpress | grep wordpress | cut -d " " -f 1)
     kubectl cp ../../../backups/wp/. $WP:/var/www/html/.
     kubectl apply -f wp/wordpress-service.yaml
     sleep 30
     cp ../../../backup_wp_aws.sql ../../../backup_wp_aws_1.sql
     NS=$(kubectl get svc wordpress | awk 'NR>1 {print $4}')
     sed -i '' "s/k8s-default-wordpres-779100a44c-d8173c6502373133.elb.us-east-2.amazonaws.com/$NS/g" ../../../backup_wp_aws_1.sql
     kubectl cp ../../../backup_wp_aws_1.sql wordpress-db-0:/tmp/.
     kubectl exec -it wordpress-db-0 -- bash -c "mysql -u wp -pDeadP00l! wp < /tmp/backup_wp_aws_1.sql"
     rm -rf ../../../backup_wp_aws_1.sql
     ;;

    2)
      kubectl apply -f phpbb/phpbb-sc.yaml
      kubectl apply -f phpbb/phpbb-pvc.yaml
      kubectl apply -f phpbb/phpbb-deployment.yaml
      kubectl apply -f phpbb-db/phpbb-db-statefulset.yaml
      kubectl apply -f phpbb-db/phpbb-db-service.yaml
      sleep 20
      kubectl cp ../../../backups/forum/backup_1760547007_1rfcr79heptknhz8.sql phpbb-db-0:/tmp/.
      FORUM=$(kubectl get pods -l app=phpbb | grep phpbb | cut -d " " -f 1)
      sleep 5
      kubectl exec -it phpbb-db-0 -- bash -c "mysql -u root -pDeadP00l! forum < /tmp/backup_1760547007_1rfcr79heptknhz8.sql"
      sleep 20
      kubectl cp ../../../backups/forum/forum_data/. $FORUM:/var/www/html/.
      kubectl cp ../../../backups/forum/config.php $FORUM:/var/www/html/.
      kubectl exec -it $FORUM -- bash -c "rm -rf /var/www/html/io_lock.lock"
      kubectl exec -it $FORUM -- bash -c "chmod 777 store/ cache/ files/ images/avatars/upload"
      kubectl exec -it $FORUM -- bash -c "chmod -R 777 ./cache/"
      kubectl exec -it $FORUM -- bash -c "chmod 666 config.php"
      kubectl exec -it $FORUM -- bash -c "mv install_renamed/ install/"
      kubectl apply -f phpbb/phpbb-service.yaml
      ;;
    
    3)
      FORUM=$(kubectl get pods -l app=phpbb | grep phpbb | cut -d " " -f 1)
      kubectl exec -it $FORUM -- bash -c "chmod 644 config.php"
      kubectl exec -it $FORUM -- bash -c "mv install/ install_renamed"
      ;;
    4)
      exit 0
      ;;
    *)
      echo "unknown"
      ;;
  esac
done
