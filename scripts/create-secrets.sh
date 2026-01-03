#!/bin/bash
set -e

ENV_FILE=".env"

if [ ! -f "$ENV_FILE" ]; then
  echo "❌ .env file not found"
  exit 1
fi

echo "▶ Creating Docker secrets from $ENV_FILE"

while IFS='=' read -r key value; do
  # пропускаем комментарии и пустые строки
  if [[ -z "$key" || "$key" =~ ^# ]]; then
    continue
  fi

  secret_name=$(echo "$key" | tr '[:upper:]' '[:lower:]')

  # удаляем старый secret, если существует
  if docker secret inspect "$secret_name" >/dev/null 2>&1; then
    echo "🔁 Updating secret: $secret_name"
    docker secret rm "$secret_name"
  else
    echo "➕ Creating secret: $secret_name"
  fi

  echo -n "$value" | docker secret create "$secret_name" -

done < "$ENV_FILE"

echo "✅ All secrets created successfully"
