#!/bin/bash -x
docker exec nginx-cont nginx -s reload

docker logs -n 10 nginx-cont
