#!/bin/bash

# Цвета для красоты
BLUE='\033[0;34m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${BLUE}=== Начинаем полную настройку Ubuntu Server 24.04 ===${NC}"

# 1. Обновление системы
echo -e "${GREEN}>>> Обновление пакетов...${NC}"
sudo apt update && sudo apt upgrade -y

# 2. Установка базового софта (SSH, Git, Curl)
echo -e "${GREEN}>>> Установка SSH, Git и Curl...${NC}"
sudo apt install -y openssh-server git curl ca-certificates

# 3. Настройка SSH
sudo systemctl enable --now ssh
sudo ufw allow ssh

# 4. Установка Docker (официальный репозиторий)
echo -e "${GREEN}>>> Установка Docker...${NC}"
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Добавляем пользователя в группу docker (чтобы работать без sudo)
sudo usermod -aG docker $USER

# 5. Установка Ollama
echo -e "${GREEN}>>> Установка Ollama...${NC}"
curl -fsSL https://ollama.com/install.sh | sh

# 6. Настройка Ollama для работы по сети (Remote Access)
echo -e "${GREEN}>>> Настройка Ollama для внешних подключений...${NC}"
# Создаем директорию для конфига, если её нет
sudo mkdir -p /etc/systemd/system/ollama.service.d
# Записываем настройки переопределения
cat <<EOF | sudo tee /etc/systemd/system/ollama.service.d/override.conf
[Service]
Environment="OLLAMA_HOST=0.0.0.0"
Environment="OLLAMA_ORIGINS=*"
EOF

# Перезапуск сервисов
sudo systemctl daemon-reload
sudo systemctl restart ollama
sudo ufw allow 11434/tcp

echo -e "${BLUE}=== Настройка завершена! ===${NC}"
echo -e "Чтобы Docker работал без sudo, перезайди в систему: ${GREEN}exit${NC}"
