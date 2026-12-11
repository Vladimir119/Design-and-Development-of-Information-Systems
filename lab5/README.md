# Лаба 5

Два Jenkins pipeline: сборка Python-приложения и отдельный деплой через Ansible.
Сборка запускает Ruff и pytest, публикует Allure, отправляет архив в Nexus,
затем вызывает задачу деплоя с номером сборки. Деплой скачивает именно этот архив.

Нужны Docker Compose, Bash и ssh-keygen. Для стека желательно 6 ГБ свободной RAM.
Команды выполнять из lab5. Порты 8080, 8081, 8082 должны быть свободны.

## Подготовка

```bash
mkdir -p keys/public
ssh-keygen -t ed25519 -N '' -f keys/id_ed25519
cp keys/id_ed25519.pub keys/public/
docker compose up -d --build
docker compose exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
docker compose exec nexus cat /nexus-data/admin.password
```

Jenkins: http://localhost:8080, Nexus: http://localhost:8081.
Первый запуск Nexus занимает несколько минут. Войти в оба сервиса и задать
свои пароли. Пароли и ключи в git не добавлять.

## Nexus и Jenkins

В Nexus создать hosted-репозиторий формата raw с именем `lab5`.
Создать пользователя для загрузки/чтения этого репозитория.

В Jenkins → Credentials добавить:

- `nexus_cred`: Username with password, пользователь Nexus;
- `deploy_key`: SSH Username with private key, username `root`, содержимое
  локального `keys/id_ed25519`.

В Manage Jenkins → Tools добавить Allure Commandline с именем `allure`
и автоматической установкой версии 2.35.1.
Плагины Pipeline, Git, JUnit и Allure устанавливаются при сборке образа.
Для этого учебного стека задачи запускаются на built-in node; поставить 2 executors,
чтобы сборка могла ждать отдельную задачу деплоя.

Создать две задачи типа Pipeline с Definition `Pipeline script from SCM`, SCM `Git`:

- URL: https://github.com/Vladimir119/Design-and-Development-of-Information-Systems.git
- Branch: `*/lab5`
- задача `lab5-build`, Script Path `lab5/Jenkinsfile.build`;
- задача `lab5-deploy`, Script Path `lab5/Jenkinsfile.deploy`.

Запустить `lab5-build`. В результатах появятся JUnit и Allure.
Архив будет в Nexus: `lab5/<номер сборки>/app.tar.gz`.
После успешной сборки автоматически запускается `lab5-deploy`.
Для повторного деплоя запустить ее вручную с параметром VERSION.

```bash
curl -i localhost:8082/health
docker compose exec target supervisorctl status
docker compose ps
```

Исходник — app/app.py, запуск — app/start.sh, плейбук — deploy/playbook.yml.
Вместо Java/Maven используется Python; статический анализ выполняет Ruff.
Остановка: `docker compose down`. Ключ `-v` удалит данные Jenkins и Nexus.
