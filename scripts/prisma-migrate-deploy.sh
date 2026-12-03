#!/usr/bin/env bash
set -e

# Prisma migra con DIRECT_URL (schema.prisma: directUrl). La integración
# Neon-Vercel inyecta DATABASE_URL_UNPOOLED solo en Preview, apuntando a la
# rama `preview/<rama>` del PR. Si existe, reemplaza a DIRECT_URL para que las
# migraciones del PR vayan a esa rama y no a la rama fija de preview.
# Sin la variable (integración apagada) se conserva DIRECT_URL, como antes.
if [ "${VERCEL_ENV:-}" = "preview" ] && [ -n "${DATABASE_URL_UNPOOLED:-}" ]; then
  export DIRECT_URL="$DATABASE_URL_UNPOOLED"
  echo "preview: migrando con DATABASE_URL_UNPOOLED (rama de Neon del PR)"
elif [ "${VERCEL_ENV:-}" = "preview" ]; then
  echo "preview: sin DATABASE_URL_UNPOOLED; migrando con DIRECT_URL (rama fija)"
fi

attempts=3
for i in $(seq 1 "$attempts"); do
  if npx prisma migrate deploy; then
    exit 0
  fi
  if [ "$i" -lt "$attempts" ]; then
    echo "prisma migrate deploy fallo (intento $i/$attempts); reintentando en 5s..."
    sleep 5
  fi
done
echo "prisma migrate deploy fallo tras $attempts intentos"
exit 1
