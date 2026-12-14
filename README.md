# Infra Monitoring Project

Практическая работа УрФУ по мониторингу доступности API, анализу логов и CI.

## Требования и запуск

Нужны Bash, curl, grep, awk, sort, uniq и Docker с плагином Compose. В Windows Bash-скрипты можно запускать из Git Bash.

```bash
docker compose up -d
docker compose ps
curl --fail --show-error http://localhost:80/
./check_api.sh http://localhost:80/
./analyze_logs.sh
docker compose down
```

Команда curl должна вывести `Monitoring Service Active`. Nginx подключён к сети `ingress` для публикации порта 80 на хосте и пересылает запросы сервису `api:8080` по изолированной сети `monitoring`. Echo-сервис подключён только к `monitoring`. Для Compose V1 используйте `docker-compose` вместо `docker compose`.

`check_api.sh` принимает ровно один HTTP(S) URL. Код 200 даёт статус 0, остальные коды и ошибки соединения дают статус 1. При ошибке соединения или неверном URL код 000 означает отсутствие HTTP-ответа.

```bash
./check_api.sh https://httpbin.org/status/200
echo "$?"
./check_api.sh https://httpbin.org/status/404
echo "$?"
./check_api.sh not-a-url
echo "$?"
```

`analyze_logs.sh` заново генерирует учебный `access.log` в текущем каталоге и выводит число запросов, три самых активных IPv4-адреса и число ответов 4xx и 5xx. Ожидается 300 запросов, 120 ответов 4xx и 60 ответов 5xx.

## Git и CI

Рабочая ветка — `feature/monitoring`, целевая — `main`. GitHub Actions запускает проверки на Pull Request в `main`: проверяет синтаксис двух скриптов, запрос к httpbin, результат анализа логов и работу Compose через nginx.

## Деплой через SSH и SCP

Подставьте адрес и имя выделенного пользователя на сервере, на котором установлены Docker и Compose. Сверьте отпечаток ключа сервера с администратором перед первым подключением. Задайте парольную фразу при генерации ключа. Закрытый ключ храните локально.

```bash
ssh-keygen -t ed25519 -a 64 -f ~/.ssh/infra_monitoring_ed25519
ssh-copy-id -i ~/.ssh/infra_monitoring_ed25519.pub deploy@server.example

# Выполняется из корня проекта. В архив попадут файлы коммита.
git archive --format=tar.gz -o infra-monitoring-project.tar.gz HEAD
scp -i ~/.ssh/infra_monitoring_ed25519 infra-monitoring-project.tar.gz deploy@server.example:~/
ssh -i ~/.ssh/infra_monitoring_ed25519 deploy@server.example \
  'mkdir -p ~/infra-monitoring-project &&
   tar -xzf ~/infra-monitoring-project.tar.gz -C ~/infra-monitoring-project &&
   cd ~/infra-monitoring-project &&
   docker compose up -d &&
   docker compose ps &&
   curl --fail --show-error http://localhost:80/'
```
