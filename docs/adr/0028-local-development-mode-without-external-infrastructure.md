# ADR-0028: Modo de desarrollo local sin infraestructura externa

**Estado:** Proposed
**Fecha:** 2026-12-22
**Decisores:** propietario del producto
**ADR relacionados:** ADR-0001, ADR-0010, ADR-0011, ADR-0016, ADR-0017,
ADR-0023

---

## 1. Contexto

Los ADR aceptados (ADR-0001, ADR-0010, ADR-0016, ADR-0017, ADR-0023) exigen
en sus configuraciones nominales:

- PostgreSQL con RLS, roles separados por módulo y conexión TLS.
- Redis Cluster con TLS y ACL.
- NATS Core/JetStream con autorización TLS.
- AWS Secrets Manager / SSM para secretos.
- Certificados mTLS emitidos por la PKI interna (`step-ca`).

En staging toda esa infraestructura está desplegada y funcionando. En
producción aún no. En desarrollo local (máquina de un desarrollador o CI
ligero) instalar y configurar ese stack completo supone una barrera de
entrada significativa y ralentiza el ciclo `code → build → run → test`.

Nada de lo anterior define qué ocurre cuando un desarrollador quiere
ejecutar los binarios sin esa infraestructura. El resultado actual es que
los binarios son scaffolds vacíos que ni siquiera intentan conectarse, pero
en cuanto empiece la Fase 1 cada módulo necesitará poder arrancar en local
sin un Redis Cluster ni certificados mTLS.

---

## 2. Decisión

Se introduce la variable de entorno `RESTAURANT_OS_ENV` con los valores:

| Valor | Significado |
|---|---|
| `development` | Modo local sin TLS, sin AWS Secrets Manager, con credenciales directas en variables de entorno; Redis y NATS opcionales con fallbacks en memoria. |
| `staging` | Infraestructura completa de staging (la actual); TLS/mTLS, AWS Secrets Manager, Redis Cluster y NATS con autorización. |
| `production` | Igual que staging pero con la infraestructura de producción; sin ningún fallback habilitado. |

Cuando `RESTAURANT_OS_ENV=development` los cuatro binarios aplican las
siguientes simplificaciones, **exclusivamente en ese valor**:

### 2.1 PostgreSQL

- Acepta conexión sin TLS (parámetro `sslmode=disable` o `sslmode=prefer`).
- Lee la URL de conexión directamente de `DATABASE_URL` (una URL por
  proceso, no por módulo). Formato:
  `postgres://usuario:contraseña@host:puerto/base`.
- No exige roles separados `*_migrator` / `*_runtime`; el usuario de
  `DATABASE_URL` hace ambas funciones.
- RLS sigue activo si el schema lo tiene; si no tiene RLS, el proceso
  arranca igualmente (no es un error en `development`).

### 2.2 Redis

- Si `REDIS_URL` no está definida o está vacía, el adaptador de caché
  usa una implementación en memoria (HashMap con TTL simple). Ningún
  módulo falla por ausencia de Redis en `development`.
- Si `REDIS_URL` está definida, se conecta sin TLS y sin ACL.

### 2.3 NATS

- Si `NATS_URL` no está definida o está vacía, el dispatcher de Outbox
  usa modo síncrono local: publica el evento directamente al consumidor
  en el mismo proceso, sin broker. Registra un aviso en los logs.
- Si `NATS_URL` está definida, se conecta sin TLS y sin credenciales.

### 2.4 Secretos

- No se consulta AWS Secrets Manager ni SSM. Todas las credenciales se
  leen de variables de entorno con nombres predecibles (ver §4).
- En `development` está permitido (y es el único entorno donde está
  permitido) leer credenciales de un archivo `.env` en la raíz del
  workspace, cargado por la biblioteca de configuración. El archivo
  `.env` está en `.gitignore` y nunca se versiona.

### 2.5 TLS y certificados

- TLS entre procesos desactivado en `development`. Las llamadas gRPC
  usan canales sin cifrar (`http://`).
- No se leen certificados de cliente ni de servidor. No se valida cadena
  de confianza.

### 2.6 Observabilidad

- OpenTelemetry sigue activo pero exporta a stdout en formato texto
  legible (`OTEL_EXPORTER_OTLP_ENDPOINT` puede estar vacía).

---

## 3. Variables de entorno en modo `development`

| Variable | Uso | Ejemplo |
|---|---|---|
| `RESTAURANT_OS_ENV` | Selecciona el perfil de arranque | `development` |
| `DATABASE_URL` | URL completa de PostgreSQL | `postgres://dev:dev@localhost:5432/restaurant_os` |
| `REDIS_URL` | URL de Redis (opcional) | `redis://localhost:6379` |
| `NATS_URL` | URL de NATS (opcional) | `nats://localhost:4222` |
| `LOG_LEVEL` | Nivel de log | `debug` |

Para `staging` y `production` las variables específicas de cada módulo
(`PLATFORM_DATABASE_URL`, `IDENTITY_DATABASE_URL`, etc.) y los secretos
de AWS Secrets Manager siguen siendo obligatorios, igual que hoy.

---

## 4. Lo que esta decisión NO cambia

- Los ADR de seguridad (ADR-0020 a ADR-0027) siguen vigentes para
  `staging` y `production`. Esta decisión no debilita ningún control
  de esos entornos.
- RLS en PostgreSQL es obligatorio en `staging` y `production`.
  En `development` se recomienda tenerlo pero no bloquea el arranque.
- El modo `development` nunca se habilita si `RESTAURANT_OS_ENV` está
  ausente o tiene otro valor distinto de `development`. El valor por
  defecto es `production` para evitar que un despliegue sin variable
  arranque sin controles.
- Los tests de integración en CI que verifican RLS, aislamiento de tenant
  y seguridad siguen ejecutándose siempre contra PostgreSQL real
  (con o sin TLS según el entorno de CI), nunca contra mocks en memoria.
- Los tests del Paso 3 del PRD (VERIFICADO) solo se otorgan con
  infraestructura real, no con el modo `development`.

---

## 5. Alternativas consideradas

| Alternativa | Razón de descarte |
|---|---|
| Docker Compose completo obligatorio para desarrollo | Barrera alta; PostgreSQL + Redis Cluster + NATS + step-ca + AWS Local Stack requiere 6-8 contenedores y configuración de red. Ralentiza el ciclo. |
| Variable `DISABLE_TLS=true` + `DISABLE_SECRETS=true` (flags separados) | Más flags = más combinaciones no previstas; `RESTAURANT_OS_ENV` unifica el perfil en un solo lugar. |
| Perfil Cargo `--features dev-mode` | Cambia el binario compilado; staging y producción deben usar el mismo binario compilado; los perfiles de entorno deben ser en tiempo de ejecución, no en tiempo de compilación. |
| Hardcodear credenciales de desarrollo en el código | Prohibido por ADR-0023 y ADR-0024. |

---

## 6. Consecuencias

**Positivas:**

- Un desarrollador puede ejecutar cualquier binario con solo PostgreSQL
  local (`brew install postgresql` o `docker run postgres`) y sin más
  dependencias externas.
- El ciclo `cargo run` funciona desde el primer día de la Fase 1.
- El mismo binario compilado funciona en los tres entornos; el perfil
  lo selecciona la variable de entorno.

**Negativas / riesgos:**

- El modo `development` oculta problemas de TLS y de ACL que solo
  aparecerán en staging. Mitigación: CI siempre ejecuta los tests de
  seguridad contra staging con la infraestructura real.
- Si `RESTAURANT_OS_ENV` no se configura en un despliegue real, el
  sistema arranca en modo `production` (el más restrictivo), lo que
  puede causar un fallo de arranque informativo en lugar de un arranque
  inseguro. Ese comportamiento es intencional.

---

## 7. Aprobación

**Estado:** Proposed — pendiente de aprobación explícita del propietario
del producto.

Un agente puede proponer este ADR pero no puede aprobarlo. La aceptación
requiere confirmación explícita del propietario del producto, momento en
que el estado cambia a Accepted y se puede implementar la lógica de
arranque en los cuatro binarios.
