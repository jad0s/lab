# Auth Stack: lldap + Authelia + FreeRADIUS

Test stack for validating LDAP → Authelia (OIDC) + RADIUS (WiFi) integration before touching prod.

## Stack

| Service | Port | Purpose |
|---|---|---|
| lldap | 3890 (LDAP), 17170 (Web UI) | Lightweight LDAP server |
| authelia | 9091 | OIDC / SSO portal |
| redis | 6379 (internal) | Authelia session storage |
| freeradius | 1812/udp, 1813/udp | RADIUS auth (WiFi test) |

---

## 1. Install Docker on Ubuntu 24.04

```bash
# Remove any old packages
sudo apt remove docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc 2>/dev/null

# Add Docker's official repo
sudo apt update
sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker Engine + Compose plugin (no standalone docker-compose needed)
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Let your user run docker without sudo (re-login after this)
sudo usermod -aG docker $USER
newgrp docker
```

Verify:
```bash
docker --version        # 28.x or 29.x
docker compose version  # v2.x
```

> **Note:** On Ubuntu 24.04, `docker compose` (with a space) is the current command — `docker-compose` (hyphenated) is the old v1 binary and is NOT installed.

---

## 2. Configure

### Secrets / env
Copy and edit the env file:
```bash
cp .env.example .env
# Edit .env with your values — at minimum change the passwords and JWT secret
```

### Authelia
- Edit `authelia/configuration.yml` — set your `jwt_secret`, `session.secret`, and domain.
- Notifications go to `authelia/notification.txt` by default (filesystem notifier, no SMTP needed for testing).

### FreeRADIUS
- `freeradius/clients.conf` — add your AP/NAS client and its shared secret.
- `freeradius/ldap.conf` — already pointed at lldap, just verify your base_dn.

---

## 3. Spin up

```bash
docker compose up -d

# Check logs
docker compose logs -f

# Tear down (keeps volumes)
docker compose down

# Tear down + wipe all data
docker compose down -v
```

---

## 4. Test RADIUS auth

```bash
# Install radtest on the host
sudo apt install -y freeradius-utils

# Test a user (replace with a user you created in lldap)
radtest testuser testpassword 127.0.0.1 0 testing123
# "Access-Accept" = working. "Access-Reject" = check logs.
```

## 5. Test Authelia
Open http://localhost:9091 — you should see the Authelia login portal.
Log in with a user you created in lldap.

## 6. lldap Web UI
Open http://localhost:17170
Login: `admin` / whatever you set in `LLDAP_LDAP_USER_PASS` in `.env`

Create a service user for Authelia (e.g. `authelia_svc`) and note its DN:
`uid=authelia_svc,ou=people,dc=example,dc=com`
