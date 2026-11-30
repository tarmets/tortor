# TorrServer in Docker / TorrServer в Docker

**English** | [Русский](#русский)

## English

[TorrServer](https://github.com/YouROK/TorrServer) streams torrents over HTTP.

### Installation

Docker on Linux is required. Create a directory for settings and data:

```bash
mkdir -p /torrserver/db
```

Pull the image and start the container:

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

Open `http://SERVER_IP:8090`. The example uses the Linux host network. Change the `TZ` time zone if needed.

### Updating

The image in GitHub Container Registry is rebuilt daily with the latest stable TorrServer release. The container also checks for updates on start and daily at 04:20 container time. When a new TorrServer version is installed, TorrServer restarts, so active playback may be interrupted.

Updating TorrServer inside the container **does not update the Docker image itself**. To get the new image and container fixes, pull it and recreate the container. If it was created with the command from the "Installation" section, run:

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

If you installed it differently, keep your run options and use the same directory or volume mounted to `/TS/db`. `docker rm` does not delete `/torrserver/db`, but settings not stored in the volume or run options may be lost. Do not delete the data volume.

A plain `docker restart torrserver` does not replace the image. If GitHub is unavailable, the container starts with the installed version; check the logs for the error.

### Settings

Container settings are in `/torrserver/db/ts.ini`. It is downloaded automatically on first start if missing. Edit it and restart the container:

```bash
docker restart torrserver
```

Example:

```sh
TS_UPDATE="true"           # Check for updates on start and on schedule
cron_task="20 4 * * *"    # Daily at 04:20 container time
LINUX_UPDATE="true"        # Update OS packages on container start
```

Set `TS_UPDATE="false"` to disable automatic TorrServer updates. Credentials are stored in `/torrserver/db/accs.db`; enable authentication with `TS_OPTIONS="-a"` in `ts.ini`.

### Checking

```bash
# Version of the binary installed in the container
docker exec torrserver /TS/TorrServer --version

# Startup and update logs
docker logs --tail 100 torrserver
```

More about TorrServer: https://github.com/YouROK/TorrServer

---

## Русский

[TorrServer](https://github.com/YouROK/TorrServer) позволяет воспроизводить торренты по HTTP.

### Установка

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

### Обновление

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

### Настройки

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

### Проверка

```bash
# Версия установленного в контейнере бинарного файла
docker exec torrserver /TS/TorrServer --version

# Логи запуска и обновлений
docker logs --tail 100 torrserver
```

Подробнее о TorrServer: https://github.com/YouROK/TorrServer
