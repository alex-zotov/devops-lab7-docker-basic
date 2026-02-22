## Л07 - Docker basics

Создать образ и запустить контейнер:
- внутри которого будет работать веб-сервер Nginx,
- отдающий статическую html страницу с приветствием с порта,
- для доступа снаружи к nginx по сети пробросить в контейнер порт 54321
- команду запуска контейнера оформить шелл-скриптом

### Инструкция STOPSIGNAL в Dockerfile 
задаёт системный сигнал, который Docker-демон отправит
 контейнеру для завершения его работы. 
В дальнейшем по команде docker stop <имя контейнера>
 будет отправлен SIGTERM

### Параметр daemon off
"daemon off;" — глобальная директива Nginx, передаваемая через опцию -g. Она отключает режим демона (background-режим) для Nginx. Если запусть в фоновом режиме, основной процесс завершится, Docker считает контейнер завершённым и контейнер останавливается.

Собираем образ
```
sudo docker build -t nginx-server ./nginx
```
Создаем и запускаем контейнер  
Правильный порядок аргументов: сначала все опции Docker, затем образ, затем (опционально) команда для контейнера
```
sudo docker run -d \
  --name nginx-cont \
  -p 54321:80 \
  --restart unless-stopped \
  nginx-server
```
Проверяем список контейнеров
```
sudo docker ps -a
```
![ps](./pic/ps.png)

Проверяем доступнось сервера
```
curl 127.0.0.1:54321
```
![curl](./pic/curl.png)

Смотрим логи
```
sudo docker logs -n 10 nginx-cont
```
![logs](./pic/logs.png)

Готовим скрипт запуска deploy.sh  
Проверяем  
Перенаправить и STDOUT, и STDERR в один файл
```
./deploy.sh &> deploy.sh.log
```
[deploy.sh.log](./deploy.sh.log)

### Генерация самоподписанного SSL‑сертификата
openSSl
```
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
-keyout ./nginx/certs/nginx-selfsigned.key \
-out ./nginx/certs/nginx-selfsigned.crt
```

Добавил в conf nginx ssl server

Подключил директорию сертификатов в команде docker run (:ro только чтение)
```
-v ./nginx/certs/:/etc/nginx/certs/:ro \
```

вынес проверку конфигурации nginx из dockerfile в deploy.sh  
на уровне build ещё нет вольюмов

для отладки подключался к контейнеру
```
docker exec -it nginx-cont /bin/bash
```

Проверка
```
./deploy.sh &> deploy.sh.ssl-log
```
[deploy.sh.ssl-log](./deploy.sh.ssl-log)

Скрипт на перезагрузку nginx
Проверка
```
./nginx-reload.sh &> nginx-reload.sh.log
```
[nginx-reload.sh.log](./nginx-reload.sh.log)

