#!/bin/bash -x

# Удаляем старый контейнер, если есть
docker stop nginx-cont
docker rm nginx-cont

# Собираем образ
docker build -t devops/nginx-server ./nginx

# Создаем и запускаем контейнер
docker run -d --name nginx-cont \
  -p 54321:80 -p 54443:443 \
  --restart unless-stopped \
  -v ./nginx/certs/:/etc/nginx/certs/:ro \
  devops/nginx-server

echo Проверяем
docker ps
sleep 5

docker exec nginx-cont nginx -t

curl 127.0.0.1:54321

# -v verbose
# --insecure самоподписанный сертификат
curl -v --insecure https://127.0.0.1:54443

docker logs -n 10 nginx-cont
