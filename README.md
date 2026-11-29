# TorrServer в Docker

[TorrServer](https://github.com/YouROK/TorrServer) позволяет воспроизводить торренты по HTTP.

## Установка

Требуется Docker на Linux. Создайте каталог для настроек и данных:

```bash
mkdir -p /torrserver/db
```

Скачайте образ и запустите контейнер:

```bash
docker pull ghcr.io/tarmets/tortor:latest

docker run -d \
  --name torrserver \
  --restart unless-stopped \
  --network host \
  -e TZ=Europe/Moscow \
  -v /torrserver/db:/TS/db \
  ghcr.io/tarmets/tortor:latest
```

Откройте `http://IP_СЕРВЕРА:8090`. Пример использует сеть хоста Linux. При необходимости измените часовой пояс `TZ`.

## Обновление

Образ в GitHub Container Registry пересобирается ежедневно с последним стабильным релизом TorrServer. Контейнер также проверяет обновления при запуске и ежедневно в 04:20 по времени контейнера. При установке новой версии TorrServer перезапускается, поэтому активное воспроизведение может прерваться.

Обновление TorrServer внутри контейнера **не обновляет сам Docker-образ**. Чтобы получить новый образ и исправления контейнера, скачайте его и пересоздайте контейнер. Если контейнер был создан командой из раздела «Установка», выполните:

```bash
docker pull ghcr.io/tarmets/tortor:latest
docker stop torrserver
docker rm torrserver

docker run -d \
  --name torrserver \
  --restart unless-stopped \
  --network host \
  -e TZ=Europe/Moscow \
  -v /torrserver/db:/TS/db \
  ghcr.io/tarmets/tortor:latest
```

При другом способе установки сохраните свои параметры запуска и используйте тот же каталог или том, подключённый к `/TS/db`. Удаление контейнера командой `docker rm` не удаляет каталог `/torrserver/db`, но настройки, не сохранённые в томе или параметрах запуска, могут быть потеряны. Не удаляйте том с данными.

Простой `docker restart torrserver` не заменяет образ. Если GitHub недоступен, контейнер запустится с установленной версией; ошибку можно посмотреть в логах.

## Настройки

Настройки контейнера находятся в `/torrserver/db/ts.ini`. При первом запуске файл загружается автоматически, если его ещё нет. Измените нужные параметры и перезапустите контейнер:

```bash
docker restart torrserver
```

Например:

```sh
TS_UPDATE="true"           # Проверять обновления при запуске и по расписанию
cron_task="20 4 * * *"    # Ежедневно в 04:20 по времени контейнера
LINUX_UPDATE="true"        # Обновлять пакеты ОС при запуске контейнера
```

Чтобы отключить автоматическое обновление TorrServer, установите `TS_UPDATE="false"`. Учётные данные хранятся в `/torrserver/db/accs.db`; включить авторизацию можно через `TS_OPTIONS="-a"` в `ts.ini`.

## Проверка

```bash
# Версия установленного в контейнере бинарного файла
docker exec torrserver /TS/TorrServer --version

# Логи запуска и обновлений
docker logs --tail 100 torrserver
```

Подробнее о TorrServer: https://github.com/YouROK/TorrServer
