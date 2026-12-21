# Catálogo de reglas y formatos de validación

**Estado:** diseño aprobado — subfase 0.5
**Versión:** 1.1
**Fecha:** 2026-12-21
**Fase:** 0.5
**Autoridad:** ADR-0019, ADR-0012, ADR-0011
**Documentos relacionados:**

- [Validación de entradas y contratos de datos](../architecture/input-validation-and-data-contracts.md)
- [Plantilla de contrato de entrada](./input-contract-template.md)
- [Catálogo de errores públicos](./public-error-catalog.md)
- [Checklist de revisión de validación](./validation-review-checklist.md)
- [Matriz de pruebas negativas y fuzzing](./validation-negative-test-matrix.md)
- [Cierre documental de la subfase 0.5](./phase-0.5-closure-record.md)

---

## 1. Propósito y límites

Este catálogo define las reglas mínimas de validación por tipo de dato. Cada módulo las aplica
en sus propios contratos; no existe un validador central compartido que sea autoridad de dominio.

Los límites numéricos concretos (longitudes, rangos, cardinalidades) se fijan por contrato de
módulo en el momento de implementación. Este catálogo establece qué se debe definir, no los
valores universales.

---

## 2. Tipos primitivos

### 2.1 Texto corto (nombres, códigos, etiquetas)

| Regla | Descripción |
|---|---|
| Longitud mínima | Definida por contrato; nunca asumir que 1 es suficiente |
| Longitud máxima | Definida por contrato; en bytes y caracteres Unicode cuando difieran |
| Requerido / opcional | Explícito por campo |
| Espacios al inicio/fin | Solo recortar si la regla del campo lo define; documentar |
| Caracteres permitidos | Allowlist explícita si aplica; de lo contrario, texto Unicode sin restricción de charset |
| Rechazo | Solo espacios, solo control chars, cadena vacía cuando no permitido |

### 2.2 Texto libre (descripción, notas, dirección)

| Regla | Descripción |
|---|---|
| Límite de bytes | Definido por contrato; medido antes de persistir |
| Límite de caracteres Unicode | Definido por contrato cuando difiere de bytes |
| Contenido HTML | Solo cuando el contrato lo permita explícitamente; con biblioteca mantenida y política estricta |
| No ejecutar como código | El valor se trata siempre como dato, nunca como plantilla, SQL o expresión |
| Preservar valor original | Para auditoría, firma o consentimiento; documentar si se normaliza |

### 2.3 Contraseña

Exclusivamente bajo las reglas de ADR-0011 y el documento de seguridad de contraseñas.
No aplican las reglas generales de texto a contraseñas: no truncar, no normalizar, no registrar.

### 2.4 Email

| Regla | Descripción |
|---|---|
| Formato | Sintaxis RFC 5321/5322 básica; validar estructura local@dominio |
| Longitud | Máximo 254 caracteres totales; local máximo 64 |
| Normalización | Solo lowercase del dominio si el contrato lo define; documentar |
| Verificación de propiedad | Flujo separado de OTP/enlace; no implícita en validación de formato |
| Unicidad | Control de concurrencia en módulo propietario; no solo consulta previa |

### 2.5 Teléfono

| Regla | Descripción |
|---|---|
| Formato | E.164 (`+<country><number>`) como representación canónica |
| Longitud | 8–15 dígitos según E.164; sin contar el `+` |
| Contexto país | Definido por contrato cuando el formato local sea admitido |
| Verificación | Flujo OTP separado; formato válido no implica número activo |

### 2.6 UUID

| Regla | Descripción |
|---|---|
| Formato | 8-4-4-4-12 hex con guiones; case-insensitive en entrada, lowercase canónico internamente |
| Versión | UUIDv7 para nuevos identificadores conforme ADR-0012 |
| Existencia y pertenencia | Verificadas por separado; formato válido no implica que el recurso exista ni pertenezca al tenant |
| Rechazo | UUID nil (`00000000-...`) rechazado salvo contrato explícito |

### 2.7 Entero

| Regla | Descripción |
|---|---|
| Rango | Mínimo y máximo definidos por contrato |
| Overflow | Rechazar valores fuera del tipo destino; sin coerción silenciosa |
| Representación | String decimal en JSON para enteros > 53 bits; documentar si se usa número JSON |
| Negativo / cero | Explícito por campo; no asumir que positivo es siempre válido |

### 2.8 Decimal / dinero

| Regla | Descripción |
|---|---|
| Representación | String decimal exacto en JSON (`"19.99"`); nunca `float` / `double` como autoridad monetaria |
| Precisión y escala | Definidas por contrato (ej. 2 decimales para COP/USD); rechazar más decimales de los permitidos |
| Rango | Mínimo y máximo definidos; importe cero puede ser válido o no según contexto |
| Redondeo | Regla explícita si aplica; documentar modo (HALF_UP, HALF_EVEN, etc.) |

### 2.9 Fecha (sin hora)

| Regla | Descripción |
|---|---|
| Formato | ISO 8601 `YYYY-MM-DD` |
| Validez | Fecha calendario válida; rechazar 2026-02-30 |
| Rango | Mínimo y máximo definidos por contrato cuando aplique |
| Zona horaria | No aplica a fecha civil; documentar si el módulo interpreta como fecha en zona específica |

### 2.10 Timestamp / datetime

| Regla | Descripción |
|---|---|
| Formato | ISO 8601 con offset (`2026-11-25T10:00:00-05:00`) o UTC (`2026-11-25T15:00:00Z`) |
| Zona | Offset explícito o UTC obligatorio; rechazar datetime sin zona cuando el contrato lo exija |
| Precisión | Definida por contrato (segundos, milisegundos); no asumir precisión del cliente |
| Rango | Razonable para el dominio; rechazar fechas de Unix epoch 0 o año 9999 si no tienen sentido |

### 2.11 Enum / estado

| Regla | Descripción |
|---|---|
| Valores admitidos | Solo los definidos en el contrato; rechazar cualquier otro incluyendo vacío |
| Transiciones | Validadas en dominio del módulo; valor válido no implica transición válida desde el estado actual |
| Mapeo de desconocidos | No mapear a valor por defecto; rechazar explícitamente |

### 2.12 Booleano

| Regla | Descripción |
|---|---|
| Representación | `true` / `false` JSON; no convertir `"yes"`, `"1"`, `"true"` como string |
| Ausente vs false | Semántica definida por contrato; ausente no siempre significa false |

---

## 3. Tipos compuestos

### 3.1 Colección (array / lista)

| Regla | Descripción |
|---|---|
| Cardinalidad mínima | Definida por contrato; puede ser 0 o 1 según el caso |
| Cardinalidad máxima | Definida por contrato; nunca ilimitada |
| Duplicados | Rechazados o permitidos según contrato; definir clave de unicidad |
| Orden | Significativo o no según contrato; documentar |
| Tipo de elementos | Validado individualmente con las reglas del tipo correspondiente |

### 3.2 Objeto / JSON anidado

| Regla | Descripción |
|---|---|
| Esquema | Definido por contrato; campos desconocidos rechazados en escrituras HTTP |
| Profundidad máxima | Definida por contrato; no ilimitada |
| Tamaño máximo | En bytes; definido por contrato |
| Complejidad | Límite de nodos/propiedades para prevenir ataques de parsing costoso |

### 3.3 Campo dinámico (mapa clave-valor)

| Regla | Descripción |
|---|---|
| Allowlist de claves | Solo claves definidas en el contrato; rechazar claves arbitrarias |
| Tipo de valores | Definido por clave; no `Any` sin restricción |
| Cardinalidad | Número máximo de entradas definido por contrato |
| Profundidad | Sin anidamiento salvo contrato explícito |

---

## 4. Tipos de dominio específicos

### 4.1 Idempotency key

| Regla | Descripción |
|---|---|
| Formato | UUIDv7 o string opaco; definido por contrato de la operación |
| Longitud | Máximo 128 caracteres si es string opaco |
| Alcance | Por operación y tenant; no global entre módulos |
| Reutilización con payload distinto | Según política de idempotencia de la operación; documentar comportamiento |
| No otorga autorización | Un key válido no es prueba de que el actor puede ejecutar la operación |

### 4.2 URL suministrada por usuario (cuando el servidor la consume)

| Regla | Descripción |
|---|---|
| Esquemas permitidos | Solo `https` por defecto; `http` solo con justificación documentada |
| Destinos permitidos | Allowlist de dominios/CIDR cuando sea viable |
| Rechazo anti-SSRF | Loopback, privadas (10.x, 172.16-31.x, 192.168.x), link-local, reservadas |
| Validación DNS | Resolver y verificar que el destino efectivo no es privado/reservado |
| Longitud | Máximo 2048 caracteres |
| Redirecciones | Límite de saltos y verificación del destino final |
| Redes administrativas y metadatos cloud | Rechazar loopback, RFC1918, link-local, reservadas, endpoints de metadatos cloud y redes administrativas |
| Resolución DNS | Validar el destino efectivo en la conexión, no solo una resolución previa; impedir DNS rebinding |

### 4.3 Nombre de archivo

| Regla | Descripción |
|---|---|
| Uso | Solo para metadatos de presentación; nunca como componente de ruta del sistema |
| Caracteres prohibidos | `/`, `\`, `..`, null bytes y caracteres de control |
| Longitud | Máximo 255 bytes |
| Extensión | Verificar contra tipo real del contenido; no confiar en extensión declarada |

### 4.4 Cursor de paginación

| Regla | Descripción |
|---|---|
| Formato | Opaco (base64 de estructura interna); no exponer campos de BD |
| Integridad | Firma o hash para detectar manipulación |
| Versión | Incluir versión para invalidar cursores ante cambios de esquema |
| Alcance | Acotado al tenant y operación; no transferible entre tenants |
| No es autorización | Un cursor válido no otorga acceso a recursos sin verificación de permisos |

### 4.5 Archivo y contenido binario

| Regla | Descripción |
|---|---|
| Tamaño y cantidad | Límite individual, total, cantidad y cuota por endpoint, tipo y tenant; rechazo temprano sin reservar recursos ilimitados |
| Tipo permitido | Allowlist por caso de uso; inspeccionar contenido real; extensión y Content-Type son señales, no evidencia |
| Firma y estructura | Validar firma/formato; rechazar corruptos, ambiguos, truncados, políglotas y contenido activo no confiable |
| Decodificación | Parsers mantenidos con límites de dimensiones, páginas, duración, profundidad de compresión, memoria y CPU |
| Aislamiento | Cuarentena, antivirus/sandbox y procesamiento sin privilegios, filesystem limitado y egress restringido cuando el riesgo lo justifique |
| Almacenamiento | Nombre/ID generado por servidor, fuera de webroot y no ejecutable; el nombre del cliente nunca se usa como ruta física |
| Acceso | Autorización en cada carga, descarga, preview, conversión y exportación; URL firmada no sustituye autorización |
| Metadatos y ciclo de vida | Minimizar EXIF/geolocalización; no registrar contenido ni nombres sensibles; versiones, retención y legal hold según dominio |

### 4.6 Filtros, orden, paginación y cursores

| Regla | Descripción |
|---|---|
| Campos y operadores | Allowlist por endpoint; no interpolar columnas, identificadores, operadores ni fragmentos SQL; valores parametrizados |
| Complejidad | Límite de cantidad, longitud y profundidad de filtros; rechazar expresiones no admitidas |
| Ordenamiento | Solo campos allowlist y direcciones permitidas; orden estable con desempate por identificador |
| Paginación | Tamaño máximo y default documentados; rechazar valores fuera de rango sin truncarlos |
| Cursor | Opaco, versionado, íntegro (firma/hash), acotado a tenant y operación; nunca es autorización |
| Exportaciones | Cuotas, timeouts, concurrencia y máximo de registros; autorización en el módulo propietario |

### 4.7 Eventos, mensajes, Outbox/Inbox y workers

| Regla | Descripción |
|---|---|
| Esquema y versión | Validar envelope y payload contra el contrato y una versión soportada; rechazar versión desconocida |
| Productor y subject | Verificar identidad de servicio, productor y subject autorizados; no confiar en el origen por ser interno |
| Contexto | Exigir `tenant_id`, IDs y contexto obligatorios; el tenant del mensaje no autoriza si no coincide con el recurso |
| Deduplicación | Inbox por consumidor y `event_id`; verificar idempotencia antes del efecto; ACK después del commit |
| Mensajes inválidos | Los fallos permanentes no se reintentan indefinidamente: clasificar, cuarentenar/DLQ y redrive solo con causa corregida |
| Payload y compatibilidad | Límites de tamaño/profundidad; campos desconocidos de Protobuf no se usan para decisiones de seguridad o negocio |
| Reintentos y replay | Backoff con jitter y límite de intentos; operaciones mutables inciertas requieren idempotencia o reconciliación |

### 4.8 Importaciones y respuestas de proveedores

| Regla | Descripción |
|---|---|
| Tratamiento | Entrada no confiable; validar antes de mapear, persistir o ejecutar cualquier efecto |
| Esquema | Contrato y versión explícitos; rechazar estructura inesperada, campos desconocidos no admitidos y contenido ejecutable |
| Límites | Tamaño, filas, profundidad, tiempo, memoria y concurrencia acotados; cuotas por tenant y operación |
| Archivos importados | Aplicar las reglas de 4.5; una fila malformada se rechaza o aísla según contrato, sin escritura parcial no documentada |
| URLs y callbacks | Aplicar 4.2 y verificación de firma cuando corresponda; respuestas externas nunca se confían por el proveedor |
| Secretos y diagnóstico | Tokens y secretos de integración nunca se registran; redactar logs y errores conforme ADR-0015/ADR-0018 |

---

## 5. Reglas transversales

### 5.1 Campos que nunca acepta el cliente

Los siguientes campos son siempre de solo servidor y se rechazan si aparecen en escrituras:

- `tenant_id` efectivo (se toma del contexto autenticado)
- `user_id` / `actor_id` como campo de negocio en comandos
- `created_at`, `updated_at`, `deleted_at`
- `status` interno en creaciones (el módulo asigna el estado inicial)
- Roles, permisos, flags de aprobación o privilegio
- Hashes, tokens, secretos
- Campos calculados (totales, saldos, conteos derivados)

### 5.2 Normalización permitida

Solo cuando el contrato del campo lo define explícitamente:

| Normalización | Condición |
|---|---|
| Recorte de espacios al inicio/fin | Solo en campos donde el contrato lo especifica |
| Lowercase de email (dominio) | Solo si el contrato lo define; documentar |
| NFC Unicode | Solo si el contrato lo define; nunca para contraseñas, tokens, secretos, firmas, claves de idempotencia ni identificadores opacos |
| Separadores de teléfono | Solo al almacenar en formato canónico E.164 |

### 5.3 Rechazo de entradas

No sanitizar entradas inválidas convirtiéndolas en aparentemente válidas. Si una entrada no cumple
las reglas, se rechaza con el código de error correspondiente. No se truncan entradas ni se eliminan
caracteres para convertir un valor inválido en uno aparentemente seguro. Cuando importe para auditoría,
firma, consentimiento o evidencia, se conserva la distinción entre valor original y normalizado.

---

## 6. Estado de implementación

Diseño aprobado. No existen validadores, middleware, DTOs ni código implementado.
La implementación comienza módulo a módulo en la primera subfase que exponga endpoints o
consumidores, desde la Fase 1 (1.1 PLATFORM, 1.2 ORGANIZATION y 1.3 IDENTITY en adelante).
