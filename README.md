# torrserver
## Docker образ TorrServer — стриминг торрентов в HTTP

[TorrServer](https://github.com/YouROK/TorrServer) — стриминг торрентов в HTTP.

### Требования
- Docker
- ~256 MB RAM, ~512 MB диска

### Быстрый старт
```bash
mkdir -p /torrserver/db

# Из GitHub Container Registry (всегда доступен)
docker run --name torrserver -e TZ=Europe/Moscow -d --restart=unless-stopped --net=host \
  -v /torrserver/db:/TS/db ghcr.io/tarmets/tortor

# Или из Docker Hub (если настроен)
docker run --name torrserver -e TZ=Europe/Moscow -d --restart=unless-stopped --net=host \
  -v /torrserver/db:/TS/db tarmets/tortor
```

Настройки — в `ts.ini` (положить в `/torrserver/db`).
Логин/пароль — в `accs.db`.

### Обновления

Образ собирается с последним стабильным релизом TorrServer и пересобирается ежедневно. Контейнер проверяет обновления при запуске и затем ежедневно в 04:20 по времени контейнера. Расписание можно изменить через `cron_task` в `ts.ini`; `TS_UPDATE="false"` отключает автоматическое обновление TorrServer.

Чтобы установить новый образ вместо старого, выполните `docker pull` для используемого образа и пересоздайте контейнер с прежними параметрами и томом `/torrserver/db`. Один `docker restart` образ не обновляет. При недоступности GitHub контейнер продолжит работу с установленной версией, а ошибка будет видна в `docker logs torrserver`.

Подробнее: https://github.com/YouROK/TorrServer
