# Лаба 4

Проект из Лабы 2.2: Nginx, Python и PostgreSQL, перенесенный в Kubernetes.
Нужны Docker, kubectl и kind 0.30.0 или новее. Команды для Bash из папки lab4.

```bash
cp .env.example .env
# Заполнить POSTGRES_PASSWORD в .env
bash deploy.sh
kubectl --context kind-lab4 -n lab4 get pods,svc,pvc
curl -i localhost:8080/health
curl localhost:8080/
```

Скрипт создает локальный кластер kind, собирает и загружает образ.
Снаружи доступен только Nginx. Конфигурация хранится в ConfigMap,
пароль — в Secret, данные PostgreSQL — в PVC. Файл .env в git не входит.
Приложение работает без root. Настроены readiness/liveness и лимиты ресурсов.

Проверка сохранения счетчика:

```bash
curl localhost:8080/
kubectl --context kind-lab4 -n lab4 delete pod db-0
kubectl --context kind-lab4 -n lab4 rollout status statefulset/db
curl localhost:8080/
```

После удаления pod счетчик сохраняется. Удаление кластера удаляет и данные:
`kind delete cluster --name lab4`.
При изменении исходников повторить deploy.sh. Смена пароля Secret сама по себе
не меняет пароль в существующей БД.

Проверено в [GitHub Actions](https://github.com/Vladimir119/Design-and-Development-of-Information-Systems/actions/runs/48742601686). Скриншот статуса показывает вывод команд на runner, health — ответ приложения в браузере.

![Статус](screenshots/status.png)
![Health](screenshots/health.png)
