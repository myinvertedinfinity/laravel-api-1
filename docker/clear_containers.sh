#!/bin/sh

if [ $( docker ps -a | grep $1_mariadb | wc -l ) -gt 0 ]; then
    docker stop $1_mariadb && docker rm $1_mariadb
    echo $1_mariadb "cleared"
else
    echo $1_mariadb "not run"
fi

if [ $( docker ps -a | grep $1_redis | wc -l ) -gt 0 ]; then
    docker stop $1_redis && docker rm $1_redis
    echo $1_redis "cleared"
else
    echo $1_redis "not run"
fi

if [ $( docker ps -a | grep $1_nginx | wc -l ) -gt 0 ]; then
    docker stop $1_nginx && docker rm $1_nginx
    echo $1_nginx "cleared"
else
    echo $1_nginx "not run"
fi

if [ $( docker ps -a | grep $1_app | wc -l ) -gt 0 ]; then
    docker stop $1_app && docker rm $1_app
    echo $1_app "cleared"
else
    echo $1_app "not run"
fi

if [ $( docker ps -a | grep $1_queue_default | wc -l ) -gt 0 ]; then
    docker stop $1_queue_default && docker rm $1_queue_default
    echo $1_queue_default "cleared"
else
    echo $1_queue_default "not run"
fi

if [ $( docker ps -a | grep $1_cron | wc -l ) -gt 0 ]; then
    docker stop $1_cron && docker rm $1_cron
    echo $1_cron "cleared"
else
    echo $1_cron "not run"
fi
