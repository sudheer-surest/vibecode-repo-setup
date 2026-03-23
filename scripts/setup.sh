#!/usr/bin/env zsh
# setup.sh — Local development environment bootstrap
# Run once after cloning the repository

set -euo pipefail

echo "🚀 Setting up SaaS development environment..."

# ─── Prerequisites Check ─────────────────────────────────────────────
check_command() {
  if ! command -v "$1" &>/dev/null; then
    echo "❌ Missing required tool: $1"
    echo "   Install instructions: $2"
    exit 1
  fi
  echo "✅ $1 found ($(command -v "$1"))"
}

echo "\n📋 Checking prerequisites..."
check_command node "https://nodejs.org (v20 LTS)"
check_command java "https://aws.amazon.com/corretto/ (Java 21)"
check_command python3 "https://python.org (3.12)"
check_command docker "https://docker.com"
check_command aws "https://aws.amazon.com/cli/"
check_command terraform "https://terraform.io (1.8+)"
check_command jq "brew install jq"

echo "\n📦 Installing Node.js dependencies..."
npm install

echo "\n🐍 Setting up Python (LLM service)..."
cd services/llm-service
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt -r requirements-dev.txt
deactivate
cd ../../

echo "\n🔐 Setting up local environment files..."
create_env_if_missing() {
  local dir="$1"
  local env_file="$dir/.env.local"
  local example_file="$dir/.env.example"

  if [[ ! -f "$env_file" ]] && [[ -f "$example_file" ]]; then
    cp "$example_file" "$env_file"
    echo "   Created $env_file from example"
  fi
}

create_env_if_missing "apps/web"
create_env_if_missing "apps/mobile"
create_env_if_missing "services/auth-service"
create_env_if_missing "services/llm-service"

echo "\n🐳 Starting local infrastructure (PostgreSQL, Redis, LocalStack)..."
docker compose -f docker/docker-compose.local.yml up -d

echo "\n⏳ Waiting for PostgreSQL to be ready..."
until docker compose -f docker/docker-compose.local.yml exec -T postgres pg_isready -U saasadmin 2>/dev/null; do
  printf "."
  sleep 1
done
echo "\n✅ PostgreSQL ready"

echo "\n📁 Running database migrations..."
for service in user-service auth-service billing-service notification-service; do
  echo "  Running migrations for $service..."
  cd "services/$service"
  ./gradlew flywayMigrate -Pflyway.url=jdbc:postgresql://localhost:5432/saasdb
  cd ../../
done

echo "\n🏗️ Building all Java services..."
./gradlew build -x test --parallel

echo "\n✅ Setup complete!\n"
echo "Next steps:"
echo "  1. Add your API keys to .env.local files"
echo "  2. Start a service: cd services/user-service && ./gradlew bootRun"
echo "  3. Start the web app: cd apps/web && npm run dev"
echo "  4. Run tests: ./gradlew test (Java) | npm test (TypeScript)"
echo ""
echo "🔑 Required env vars (add to respective .env.local files):"
echo "  - AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY (dev only — use SSO in CI)"
echo "  - OPENAI_API_KEY (for llm-service)"
echo "  - STRIPE_TEST_SECRET_KEY (for billing-service)"
