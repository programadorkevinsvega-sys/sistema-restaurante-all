#!/usr/bin/env bash
set -euo pipefail
umask 077

BASE_DIR=/etc/ensambria/credentials/restaurant-os
CA_URL=${STEP_CA_URL:-https://secretos.tail4eafc5.ts.net:9000}
ROOT_CERT="$BASE_DIR/root.crt"
RENEW_BEFORE_SECONDS=${RENEW_BEFORE_SECONDS:-1296000}
LOCK_FILE=/run/lock/restaurant-os-cert-renew.lock
CERT_ENTRIES=(
  "redis/client"
  "nats/client"
  "postgresql/restaurant_migrator/client"
  "postgresql/restaurant_admin_platform/client"
  "postgresql/restaurant_admin_bff/client"
  "postgresql/restaurant_public_backend/client"
  "postgresql/restaurant_public_bff/client"
)

[[ $(id -u) -eq 0 ]] || { echo "debe ejecutarse como root" >&2; exit 1; }
command -v step >/dev/null 2>&1 || { echo "step CLI no está instalado" >&2; exit 1; }
[[ -r "$ROOT_CERT" ]] || { echo "falta certificado raíz: $ROOT_CERT" >&2; exit 1; }

exec 9>"$LOCK_FILE"
flock -n 9 || { echo "ya hay una renovación en curso" >&2; exit 0; }

log() { printf 'restaurant-os-cert-renew: %s\n' "$*"; }

backup_dir=$(mktemp -d /tmp/restaurant-os-cert-renew.XXXXXX)
declare -a backed_up=()
cleanup() { rm -rf "$backup_dir"; }
rollback() {
  local rel
  for rel in "${backed_up[@]}"; do
    install -o root -g root -m 0644 "$backup_dir/$rel.pem" "$BASE_DIR/$rel.crt" || true
  done
  log "rollback aplicado"
}
trap cleanup EXIT

for rel in "${CERT_ENTRIES[@]}"; do
  cert="$BASE_DIR/$rel.crt"
  key="$BASE_DIR/$rel.key"
  if [[ ! -f "$cert" || ! -f "$key" ]]; then
    log "ERROR faltan archivos para $rel"
    rollback
    exit 1
  fi
  if openssl x509 -in "$cert" -noout -checkend "$RENEW_BEFORE_SECONDS" >/dev/null 2>&1; then
    log "vigente: $rel ($(openssl x509 -in "$cert" -noout -enddate | cut -d= -f2))"
    continue
  fi
  log "renovando: $rel"
  tmp=$(mktemp -d /tmp/restaurant-os-cert-renew.tmp.XXXXXX)
  cp "$cert" "$tmp/cert.pem"
  cp "$key" "$tmp/key.pem"
  chmod 0600 "$tmp/key.pem"
  if ! step ca renew --force --ca-url "$CA_URL" --root "$ROOT_CERT" "$tmp/cert.pem" "$tmp/key.pem" >/dev/null 2>&1; then
    log "ERROR step ca renew falló para $rel"
    rm -rf "$tmp"
    rollback
    exit 1
  fi
  if ! step certificate verify "$tmp/cert.pem" --roots "$ROOT_CERT" >/dev/null 2>&1; then
    log "ERROR verificación de cadena falló para $rel"
    rm -rf "$tmp"
    rollback
    exit 1
  fi
  if ! openssl x509 -in "$tmp/cert.pem" -noout -checkend "$RENEW_BEFORE_SECONDS" >/dev/null 2>&1; then
    log "ERROR el certificado renovado sigue por debajo del umbral: $rel"
    rm -rf "$tmp"
    rollback
    exit 1
  fi
  mkdir -p "$backup_dir/$(dirname "$rel")"
  cp -p "$cert" "$backup_dir/$rel.pem"
  if [[ " ${backed_up[*]:-} " != *" $rel "* ]]; then
    backed_up+=("$rel")
  fi
  cert_group=$(stat -c '%G' "$cert")
  install -o root -g "$cert_group" -m 0644 "$tmp/cert.pem" "$cert.next"
  mv -f "$cert.next" "$cert"
  rm -rf "$tmp"
  log "renovado: $rel -> $(openssl x509 -in "$cert" -noout -enddate | cut -d= -f2)"
done

log "completado"
