# IKEv2 VPN Server (StrongSwan) in Docker (Docker Secrets)

Репозиторий предназначен для развёртывания **IKEv2/IPsec VPN-сервера**
на базе **StrongSwan** внутри **Docker-контейнера** (Ubuntu Server LTS 24.04).

Все чувствительные данные **не передаются через `.env` напрямую**,
а автоматически конвертируются в **Docker Secrets**, которые затем
используются контейнером.

---

## ✨ Ключевые особенности

- IKEv2 + EAP-MSCHAPv2
- Поддержка iOS / macOS / Windows / Android / Linux
- Собственный CA и серверные сертификаты
- Современные криптографические алгоритмы
- Docker Secrets вместо `.env`
- Подходит для VPS и продакшена
- Без systemd внутри контейнера

---

## 📁 Структура проекта

```
vpn-docker/
├── config/
│   ├── ipsec.conf.template
│   ├── ipsec.secrets.template
│   └── strongswan.d/
├── pki/
│   ├── private/        # приватные ключи
│   ├── certs/          # сертификат сервера
│   └── cacerts/        # CA сертификат
├── scripts/
│   └── create-secrets.sh
├── .env                # источник секретов
├── docker-entrypoint.sh
├── Dockerfile
├── docker-compose.yml
└── README.md
```

---

## 🔐 .env — источник секретов

Файл `.env` используется **только для генерации Docker Secrets**  
Контейнер **НЕ читает `.env` напрямую**.

Пример `.env`:

```
VPN_SERVER=vpn.example.com
VPN_DNS=8.8.8.8,8.8.4.4
VPN_SUBNET=10.10.10.0/24
VPN_USER=user1
VPN_PASSWORD=SuperStrongPassword123
```

---

## 🛠 Генерация сертификатов (обязательно)

Все команды выполняются **на хосте**, не в контейнере.

### 1️⃣ Создание структуры PKI

```
mkdir -p pki/{private,certs,cacerts}
chmod 700 pki
```

---

### 2️⃣ Генерация CA

```
./generate-cacert.sh
```

---

### 3️⃣ Генерация сертификата сервера


```
./generate-server-cert.sh
```

📌 CA-сертификат (`ca-cert.pem`) потребуется на клиентских устройствах.

---

## 🐳 Подготовка Docker (один раз)

Docker Secrets работают **только в режиме Swarm**.

```
docker swarm init
```

Проверка:

```
docker info | grep Swarm
```

---

## 🔄 Генерация Docker Secrets из .env

Для этого используется скрипт:

```
scripts/create-secrets.sh
```

Запуск:

```
./scripts/create-secrets.sh
```

Что делает скрипт:
- читает `.env`
- каждую переменную преобразует в Docker Secret
- пересоздаёт secrets при повторном запуске

Проверка:

```
docker secret ls
```

---

## 🐳 Запуск VPN-сервера

### 1️⃣ Сборка образа

```
docker build -t strongswan-vpn .
```

---

### 2️⃣ Деплой в Docker Swarm

```
docker stack deploy -c docker-compose.yml vpn
```

---

### 3️⃣ Проверка логов

```
docker service logs vpn_vpn
```

---

## 🌐 Сетевые требования

На **хосте** должны быть открыты порты:

- UDP 500 — IKE
- UDP 4500 — NAT Traversal

Включите IP forwarding:

```
sysctl -w net.ipv4.ip_forward=1
```

Рекомендуется прописать в `/etc/sysctl.conf`.

---

## 📱 Подключение клиентов

1. Скопируйте `pki/cacerts/ca-cert.pem` на клиент
2. Создайте IKEv2-подключение
3. Укажите:
   - Сервер: `VPN_SERVER`
   - Пользователь / пароль: из `.env`
   - CA-сертификат: `ca-cert.pem`

---

## 🔒 Безопасность

- `.env` и приватные ключи **не коммитятся**
- Контейнер получает секреты только через `/run/secrets`
- Для ротации:
  1. Измените `.env`
  2. Запустите `create-secrets.sh`
  3. Выполните `docker stack deploy`

---

## 📌 Примечания

- Используется `network_mode: host` (обязательно для IPsec)
- Контейнер не использует systemd
- Подходит для VPS, bare-metal и домашнего сервера

---

## 🚀 Возможные улучшения

- Несколько VPN-пользователей
- Автогенерация клиентских профилей
- nftables / UFW пресеты
- Kubernetes Secrets
- Fail2Ban

---

## 📜 Лицензия

MIT. Используйте на свой страх и риск.
