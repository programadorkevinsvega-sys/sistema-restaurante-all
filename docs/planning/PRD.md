# PRD — Restaurant OS

**Estado:** aprobado por el propietario del producto — 2026-12-22
**Versión:** 1.2
**Fecha:** 2026-12-22
**Fuentes normativas:** `requisitos.md`, `ROADMAP.md`,
`docs/planning/master-execution-plan.md`, ADR-0001 a ADR-0027,
`docs/security/rbac-abac-matrix.md`, `docs/architecture/offline-first-spec.md`,
`docs/architecture/offline-operations-matrix.md`,
`docs/infrastructure/tls-crypto-policy.md`,
registros de cierre de subfases 0.1–0.5.

> **Nota:** el estado real del repositorio (binarios scaffold, subfases cerradas,
> CI activo) y las reglas de gobernanza de PR viven en
> `docs/planning/STATUS.md`, no en este documento.

---

## 1. Objetivo del producto

Restaurant OS es una plataforma SaaS de gestión integral para restaurantes con
múltiples sucursales. No se limita a registrar pedidos y cobros: apoya la
operación diaria, controla recursos, automatiza procesos repetitivos y genera
inteligencia empresarial accionable.

La plataforma atiende simultáneamente a su empresa operadora propia y a
clientes externos de distintos tamaños, desde restaurantes independientes hasta
cadenas con cien sucursales, varias marcas y varias empresas legales.

**Fuente:** `requisitos.md` §Visión del producto, §Modelo SaaS; `ROADMAP.md`
§Visión.

---

## 2. Usuarios

| ID | Tipo de usuario | Descripción |
|---|---|---|
| U-01 | Superadministrador de plataforma | Administra toda la plataforma SaaS; gestiona tenants, planes y suscripciones. Rol: `platform_operator`. |
| U-02 | Soporte de plataforma | Acceso de solo lectura sobre datos operativos bajo concesión excepcional acotada. Rol: `platform_support`. |
| U-03 | Propietario / administrador de empresa | Administra su tenant: empresas, marcas, sucursales, configuraciones y usuarios. Rol: `tenant_admin`. |
| U-04 | Administrador de sucursal | Gestiona la operación, personal y configuración de su sucursal. Rol: `branch_manager`. |
| U-05 | Administrador de marca | Configura catálogo, menús y precios de su marca. Rol: `brand_manager`. |
| U-06 | Cajero / operador POS | Abre y cierra caja, crea pedidos, cobra y emite comprobantes. Rol: `cashier`. |
| U-07 | Mesero | Gestiona mesas, toma pedidos y envía comandas. Rol: `waiter`. |
| U-08 | Cocinero / estación KDS | Recibe y actualiza estados de comandas en KDS. Rol: `kitchen_staff`. |
| U-09 | Inventarista | Registra movimientos, conteos, ajustes y transferencias. Rol: `inventory_manager`. |
| U-10 | Responsable de compras | Gestiona proveedores, solicitudes, órdenes y recepciones. Rol: `procurement_officer`. |
| U-11 | Contador / financiero | Consulta y cierra periodos, genera reportes fiscales. Rol: `accountant`. |
| U-12 | Analista / gerente | Consulta dashboards, reportes y hallazgos de IA. Rol: `analyst`. |
| U-13 | Responsable de RRHH | Gestiona empleados, turnos y compensaciones. Rol: `hr_manager`. |
| U-14 | Empleado general | Consulta turnos, asistencia y datos laborales propios. |
| U-15 | Responsable de integraciones | Configura credenciales y webhooks. Rol: `integration_manager`. |
| U-16 | Auditor | Solo lectura sobre registros de auditoría y reportes. Rol: `tenant_auditor`. |
| U-17 | Cliente final | Consulta reservas, pedidos y programa de fidelización (portal/app). |

**Fuente:** `requisitos.md` §Tipos de usuarios empresariales, §Diferencias entre
administradores; `docs/security/rbac-abac-matrix.md` §2 (roles del sistema).

---

## 3. Requisitos funcionales

### RF-01 — Administración central de la plataforma (PLATFORM)

**Fuente:** `requisitos.md` §Grupo A — §Módulo 0; `master-execution-plan.md` §1.1
**Módulo:** PLATFORM (Admin Platform Backend)

| ID | Requisito |
|---|---|
| RF-01.1 | Crear, activar, suspender, reactivar y eliminar/anonimizar tenants con historial de cambios y responsable. |
| RF-01.2 | Gestionar planes con versiones, precios, funcionalidades, límites y vigencias configurables; los planes no se codifican directamente. |
| RF-01.3 | Configurar límites por plan y por tenant (usuarios, sucursales, terminales, almacenamiento, API, automatizaciones, IA, integraciones) con soporte de overrides por tenant. |
| RF-01.4 | Gestionar periodos de prueba, renovaciones, suspensiones y reactivaciones con trazabilidad. |
| RF-01.5 | Registrar facturación SaaS (facturas, pagos recibidos, vencimientos) completamente separada de la facturación fiscal de los restaurantes. |
| RF-01.6 | Habilitar y deshabilitar capacidades (Core, Restaurant Pack, Optional) por tenant, marca o sucursal, respetando dependencias entre capacidades. |
| RF-01.7 | Medir consumo de usuarios activos, sucursales activas, almacenamiento, llamadas API, automatizaciones e IA por tenant y periodo; generar alertas por exceso. |
| RF-01.8 | Gestionar tickets de soporte con clasificación de severidad, responsable, tiempos y estado de resolución; mantener historial por tenant. |
| RF-01.9 | Permitir acceso temporal de soporte solo con autorización justificada, alcance y duración acotados, enmascaramiento/anonimización disponible, y revocación automática al cerrar el caso. Registrar todas las acciones. |
| RF-01.10 | Crear y revocar superadministradores con auditoría independiente de quiénes tuvieron acceso total. |
| RF-01.11 | Preservar datos de clientes finales al eliminar un tenant, conforme a la política de retención (ADR-0014). |
| RF-01.12 | Gestionar parámetros globales de la plataforma, regiones, despliegues, integraciones globales y políticas de soporte. |

**Reglas:** los datos de PLATFORM no se mezclan con los de ningún tenant. Las bajas de tenant no borran datos de clientes que deban conservarse. Los privilegios SaaS son distintos de los permisos de administración de cada tenant.

---

### RF-02 — Estructura empresarial (ORGANIZATION)

**Fuente:** `requisitos.md` §Jerarquía obligatoria, §Empresa legal, §Marca,
§Sucursal, §Área, §Bodega, §Caja, §Terminal, §Requisitos organizacionales;
`master-execution-plan.md` §1.2

| ID | Requisito |
|---|---|
| RF-02.1 | Gestionar grupos empresariales (opcionales), empresas legales, marcas y sucursales con sus estados y relaciones; conservar datos históricos al cambiar estado. |
| RF-02.2 | Crear, activar, desactivar y suspender sucursales; al desactivar, bloquear nuevas operaciones sin eliminar historial. |
| RF-02.3 | Gestionar áreas, estaciones, bodegas, cajas y terminales dentro de cada sucursal. |
| RF-02.4 | Configurar zona horaria (identificador IANA obligatorio), moneda, idioma, región y datos fiscales por entidad y sucursal. Las fechas internas se almacenan en UTC y se presentan en zona local. |
| RF-02.5 | Mantener herencia de configuración central con excepciones locales por sucursal; mostrar el origen del valor efectivo (central, heredado o local). Un cambio central no sobrescribe excepciones locales sin autorización. |
| RF-02.6 | Registrar dispositivos POS, impresoras, lectores, pantallas KDS y terminales de pago; mantener estado, sucursal y caja asociados. |
| RF-02.7 | Asignar rangos de numeración fiscal autorizados y sin solapamiento a sucursal, punto de venta y dispositivo; alertar cuando queden menos de N folios disponibles. |
| RF-02.8 | Prohibir relaciones entre entidades de distintos tenants en cualquier nivel. |
| RF-02.9 | Gestionar planos de salones: crear zonas dentro del plano, ubicar mesas visualmente, registrar capacidad y tiempo de ocupación por mesa. |
| RF-02.10 | Mantener estados de mesa (disponible, reservada, ocupada, requiere atención, limpieza/preparación, fuera de servicio) reflejados en el plano visual. |
| RF-02.11 | Configurar tiempos límite de ocupación por sucursal; alertar al encargado cuando una mesa los supere. |

**Regla de contexto obligatorio:** toda operación de negocio debe llevar tenant, empresa legal, marca y sucursal; y cuando aplique, caja, terminal, área, estación y bodega.

**Fuente RF-02.9–02.11:** `requisitos.md` §Módulo 3 — §Planos y mesas, §Estados de atención, §Requisitos por sucursal.

---

### RF-03 — Configuración operativa y fiscal (ORGANIZATION)

**Fuente:** `requisitos.md` §Configuración operativa, §Herencia de configuraciones;
`master-execution-plan.md` §1.5

| ID | Requisito |
|---|---|
| RF-03.1 | Configurar datos fiscales, impuestos, horarios y métodos de pago por empresa, marca y sucursal. |
| RF-03.2 | Gestionar plantillas versionadas de facturas, tickets, pedidos, cotizaciones y recepciones con variables dinámicas, encabezados y datos fiscales. |
| RF-03.3 | Aplicar cambios centrales a toda la empresa o a sucursales seleccionadas con previsualización, activación programada y reversión autorizada. |
| RF-03.4 | Configurar objetivos comerciales y metas por sucursal. |
| RF-03.5 | Activar y desactivar modalidades de negocio por sucursal (restaurante, cafetería, bar, comida rápida, delivery); una sucursal puede tener varias modalidades activas. Las capacidades propias de cada modalidad se habilitan sin duplicar el núcleo. |

**Fuente RF-03.5:** `requisitos.md` §Modalidades de negocio, §Activación por entidad.

---

### RF-04 — Identidad, usuarios y sesiones (IDENTITY)

**Fuente:** `requisitos.md` §Diccionario de identidad, §Identidad y membresías;
ADR-0011; `master-execution-plan.md` §1.3

| ID | Requisito |
|---|---|
| RF-04.1 | Mantener identidad global de usuario única; cada usuario puede tener membresías en múltiples tenants sin duplicar su cuenta. |
| RF-04.2 | Gestionar registro, invitaciones, activación y recuperación de cuenta sin filtrar la existencia de la cuenta en mensajes de error. |
| RF-04.3 | Autenticar usuarios con contraseña hasheada exclusivamente con Argon2id (salt único, formato PHC, parámetros mínimos aprobados en ADR-0011); migrar hashes obsoletos al reautenticar. |
| RF-04.4 | Soportar MFA donde corresponda; gestionar sesiones, rotación, expiración y revocación; limpiar estado local al cerrar sesión o cambiar tenant. |
| RF-04.5 | Excluir contraseñas, hashes, salts y secretos de logs, eventos, trazas y contratos públicos. |

---

### RF-05 — Autorización RBAC/ABAC (IDENTITY)

**Fuente:** ADR-0021; `docs/security/rbac-abac-matrix.md` §2–§5;
`master-execution-plan.md` §1.4

| ID | Requisito |
|---|---|
| RF-05.1 | Implementar los roles del sistema definidos en `rbac-abac-matrix.md`: `platform_operator`, `platform_support`, `platform_billing`, `tenant_admin`, `tenant_auditor`, `brand_manager`, `branch_manager`, `cashier`, `waiter`, `kitchen_staff`, `inventory_manager`, `procurement_officer`, `accountant`, `hr_manager`, `analyst`, `integration_manager` y los roles de servicio (`outbox_worker`, `inbox_consumer`, `scheduler`). Los roles no son un catálogo cerrado; se extienden por dominio. |
| RF-05.2 | Aplicar ABAC con los atributos de contexto: `tenant_id` (nunca del payload del cliente), `empresa_legal_id`, `marca_id`, `sucursal_id`, `area_id`, `resource_owner_id`, `resource_state`, `auth_level` (incluye `mfa_verified`), `amount` (umbral de segunda aprobación) y `channel` (POS físico vs web vs API). |
| RF-05.3 | Denegar por defecto; la decisión final de autorización recae en el módulo propietario, nunca en el BFF. |
| RF-05.4 | Proteger acciones de alto impacto (reembolso, anulación de pago, exportación masiva, ajuste de inventario) con `mfa_verified` y, donde la política lo exija, con una segunda aprobación de un actor distinto. |
| RF-05.5 | Un `tenant_admin` no puede asignarse ni asignar a otros un rol de nivel superior al propio. Los roles de plataforma solo los asigna un `platform_operator`. Los roles de servicio no son asignables a usuarios humanos. |
| RF-05.6 | Un `cashier` de una sucursal no puede operar en otra; los roles son contextuales al ámbito (sucursal, marca). |
| RF-05.7 | Separar completamente los privilegios SaaS de PLATFORM de los permisos operativos de cada tenant. Un superadministrador no obtiene acceso a datos operativos de un tenant sin concesión excepcional aprobada. |

**Fuente:** `docs/security/rbac-abac-matrix.md` §2–§5 (roles, atributos ABAC y matriz de acciones).

---

### RF-06 — Catálogo de productos (CATALOG)

**Fuente:** `requisitos.md` §Grupo D — §Catálogo comercial, §Módulo CATALOG,
§Diccionario de catálogo; `master-execution-plan.md` §2.1

| ID | Requisito |
|---|---|
| RF-06.1 | Gestionar categorías jerárquicas, productos, variantes, presentaciones, modificadores, combos y agrupaciones comerciales genéricas. |
| RF-06.2 | Gestionar precios por sucursal; una excepción local no modifica el catálogo maestro de la marca. Las ventas históricas conservan la fotografía comercial (precio, impuestos, descripción) efectiva al momento de la venta. |
| RF-06.3 | Gestionar impuestos y disponibilidad por producto y sucursal; soportar agotados temporales y restricciones de venta. La disponibilidad se calcula dentro de la sucursal. |
| RF-06.4 | Versionar publicaciones de catálogo; una publicación es atómica; la sucursal resuelve la versión efectiva. |
| RF-06.5 | Gestionar imágenes y documentos de producto mediante el flujo seguro de archivos (ADR-0027). |
| RF-06.6 | CATALOG no es propietario de recetas, fórmulas ni menús gastronómicos. Puede almacenar la referencia lógica a la versión efectiva de la receta administrada por PRODUCTION. |

---

### RF-07 — Menús gastronómicos y reglas de servicio (Restaurant vertical)

**Fuente:** `requisitos.md` §Menús gastronómicos y servicio, §Separación de dominios;
`master-execution-plan.md` §3.2

| ID | Requisito |
|---|---|
| RF-07.1 | Componer menús gastronómicos con referencias a productos de CATALOG; los menús no duplican productos, solo los referencian. |
| RF-07.2 | Configurar menús por horario, sucursal, día y temporada. |
| RF-07.3 | Configurar cursos, modificadores culinarios y reglas de servicio propios del vertical de restaurante. |
| RF-07.4 | Configurar disponibilidad de productos para mostrador, mesa o delivery. |
| RF-07.5 | Versionar configuraciones de menú; el pedido conserva la versión de menú efectiva al momento de crearse. |

---

### RF-08 — Punto de venta y pedidos (SALES)

**Fuente:** `requisitos.md` §Grupo C — §Operación principal, §Modalidades de negocio;
`master-execution-plan.md` §2.2 y §2.5

| ID | Requisito |
|---|---|
| RF-08.1 | Crear pedidos con tipos de venta (mesa, mostrador, para llevar, delivery) y gestionar su ciclo de vida mediante estados explícitos. |
| RF-08.2 | Gestionar descuentos, anulaciones y cambios con permisos por rol; los descuentos manuales requieren `branch_manager` o superior. |
| RF-08.3 | Soportar división/unión de cuentas, transferencia de mesa y asignación de mesero; las transferencias quedan trazadas. |
| RF-08.4 | Separar estado del pedido, estado del pago y estado del documento fiscal como tres estados independientes. |
| RF-08.5 | Aplicar idempotencia a comandos POS; reintentos no duplican pedidos ni pagos. |
| RF-08.6 | Soportar las modalidades del RF-03.5 como configuraciones activables sin duplicar el núcleo; mostrar solo operaciones habilitadas según la configuración del tenant, marca y sucursal. |
| RF-08.7 | Todo pedido lleva tenant, empresa legal, marca, sucursal y modalidad; respetar permisos y caja activa. |

---

### RF-09 — Pagos y devoluciones (PAYMENTS)

**Fuente:** `requisitos.md` §Diccionario de ventas, §Separación de conceptos comerciales;
`master-execution-plan.md` §2.3

| ID | Requisito |
|---|---|
| RF-09.1 | Gestionar métodos de pago, cobros mixtos, autorizaciones, capturas, fallos y devoluciones. |
| RF-09.2 | Gestionar idempotencia en intentos de pago; no asumir que un timeout es un fallo confirmado; reconciliar estado incierto antes de reintentar. |
| RF-09.3 | Separar credenciales de proveedores por entorno y finalidad; no registrar datos sensibles de tarjeta en ningún log o tabla. |
| RF-09.4 | Validar firmas y callbacks/webhooks de pasarelas; reintentos de callback no duplican efectos. |
| RF-09.5 | Proporcionar diferencias de liquidaciones conciliadas para FINANCE. |

---

### RF-10 — Caja y operaciones de efectivo (CASH)

**Fuente:** `requisitos.md` §Diccionario de ventas, §Caja;
`docs/security/rbac-abac-matrix.md` §4.7; `master-execution-plan.md` §2.4

| ID | Requisito |
|---|---|
| RF-10.1 | Gestionar apertura y cierre de caja con fondo inicial, retiros, entradas y gastos. No se pueden cerrar dos veces la misma caja. |
| RF-10.2 | Registrar arqueos; reconstruir saldo desde movimientos; no ocultar diferencias. |
| RF-10.3 | Vincular cada movimiento con actor, motivo y operación de origen; registrar egresos en AUDIT. |
| RF-10.4 | Aplicar permisos, límites y doble aprobación cuando la política lo exija; `cashier` puede registrar egresos pero `branch_manager` debe aprobar los de alto importe según configuración. |
| RF-10.5 | Corregir mediante operaciones trazables; no editar movimientos de forma destructiva. |

---

### RF-11 — Operación offline del POS

**Fuente:** `docs/architecture/offline-first-spec.md`, `docs/architecture/offline-operations-matrix.md`;
`ROADMAP.md` §Fase 2 y §Fase 10; `master-execution-plan.md` §0.10 y §2.6

| ID | Requisito |
|---|---|
| RF-11.1 | Generar identificadores de operación (UUIDv7) en el dispositivo antes del primer envío al servidor; el servidor usa ese ID como clave idempotente. |
| RF-11.2 | Persistir localmente operaciones autorizadas (ventas en efectivo, cobros con métodos pre-autorizados, apertura/cierre de caja, devoluciones autorizadas bajo reglas locales, creación de clientes básicos) mientras no hay conexión. No son operaciones offline: cobros con tarjeta/QR, devoluciones de pagos previos, consulta de historial de otros cajeros, ni pagos por encima del umbral configurable por sucursal. |
| RF-11.3 | Sincronización idempotente: ningún reintento duplica venta, pago, movimiento ni devolución. La cola local es durable y se recupera tras reiniciar el dispositivo. |
| RF-11.4 | Bloquear métodos de pago no autorizados para operación offline y cobros superiores al umbral configurable por sucursal. |
| RF-11.5 | No emitir documentos fiscales si el dispositivo no tiene un rango de numeración válido y vigente; imprimir recibo sin folio fiscal cuando no haya rango. |
| RF-11.6 | Mostrar estados claros de cada operación local: pendiente, sincronizado, fallido y en conflicto. |
| RF-11.7 | Resolver conflictos con reglas deterministas; requerir revisión humana cuando afecten datos financieros y no haya regla determinista aplicable. |
| RF-11.8 | Si el dispositivo no puede descargar el conjunto mínimo de datos al iniciar el turno (catálogo, precios, métodos de pago, configuración fiscal, rangos de numeración, configuración del turno, sesión y permisos del cajero, impresoras), no entrar en modo offline. |
| RF-11.9 | Limpiar datos privados al cerrar sesión, ante revocación o al cambiar de tenant. |

**Fuente RF-11.2:** `offline-operations-matrix.md` §2–§3 (tabla de operaciones permitidas y bloqueadas).
**Fuente RF-11.8:** `offline-first-spec.md` §4 (conjunto mínimo de datos locales).

---

### RF-12 — Mesas, reservas y servicio (Restaurant vertical)

**Fuente:** `requisitos.md` §Módulo 3 — §Planos y mesas, §Reservas y espera,
§Automatizaciones; `master-execution-plan.md` §3.1

| ID | Requisito |
|---|---|
| RF-12.1 | Gestionar zonas, mesas, capacidad, estados y mapa visual del salón dentro de la sucursal. |
| RF-12.2 | Asignar meseros a mesas; la asignación respeta los turnos y permisos de la sucursal. No asignar una mesa a cuentas incompatibles simultáneamente. |
| RF-12.3 | Gestionar reservas por teléfono y web: consultar disponibilidad por fecha, hora y capacidad; crear, modificar y cancelar; enviar notificaciones y recordatorios. |
| RF-12.4 | Gestionar lista de espera con estimación de tiempo; notificar a la sucursal ante acumulación. |
| RF-12.5 | Registrar historial de visitas y controlar clientes con historial de no presentados. |
| RF-12.6 | Alertar cuando una reserva próxima no está confirmada; alertar cuando una mesa supera el tiempo de ocupación configurado. |

---

### RF-13 — Cocina KDS y preparación (KITCHEN)

**Fuente:** `requisitos.md` §Módulo 4 — §Recepción y organización, §Control de preparación,
§Tiempos e historial; `master-execution-plan.md` §3.3

| ID | Requisito |
|---|---|
| RF-13.1 | Crear comandas desde pedidos mediante contrato/evento; separar líneas por estaciones (cocina caliente, fría, bebidas, postres, especiales) y prioridades (normal, alta, urgente). |
| RF-13.2 | Gestionar estados de preparación por producto y por pedido: nuevo, iniciado, preparado, listo, entregado; implementar KDS con cronómetros y alertas de demora. |
| RF-13.3 | Notificar al mesero cuando un producto o pedido esté listo. |
| RF-13.4 | Registrar cancelaciones y devoluciones ocurridas durante la preparación; registrar el responsable de cada acción. |
| RF-13.5 | Registrar tiempo de recepción, inicio y final de preparación, y tiempo entre salida de cocina y entrega. Comparar contra tiempos objetivo configurables por producto y estación. |
| RF-13.6 | La reentrega de un evento no duplica una comanda. El estado de cocina no modifica directamente el schema de SALES. |
| RF-13.7 | Detectar cuellos de botella por estación y generar alertas predictivas para pedidos con riesgo de retraso. |

---

### RF-14 — Inventario y trazabilidad (INVENTORY)

**Fuente:** `requisitos.md` §Grupo E, §Diccionario de inventario, §Reglas de inventario;
`master-execution-plan.md` §4.1

| ID | Requisito |
|---|---|
| RF-14.1 | Mantener ledger inmutable de movimientos (entradas, salidas, ajustes, reservas, conteos, transferencias, mermas); saldo reconstruible desde movimientos. |
| RF-14.2 | Gestionar bodegas, lotes con número y vencimiento, y saldos por sucursal/bodega; cantidades no negativas si la política lo prohíbe. |
| RF-14.3 | Registrar inventario en tránsito durante transferencias entre sucursales con estados: borrador, solicitada, aprobada, en tránsito, recibida, cerrada, cancelada; las diferencias se registran con responsable y motivo. |
| RF-14.4 | Aplicar permisos y segunda aprobación a ajustes; cada movimiento conserva actor, causa y contexto; sin edición destructiva. |
| RF-14.5 | Alertar sobre vencimientos próximos y stock mínimo/máximo configurados por sucursal. |
| RF-14.6 | Consumir ingredientes al confirmar ventas o preparación solicitando la receta efectiva a PRODUCTION mediante contratos; SALES no escribe directamente en el ledger; sin consumos duplicados por reintentos. |
| RF-14.7 | Revertir consumo ante devoluciones o anulaciones según política, mediante movimiento de ajuste trazable. |

---

### RF-15 — Recetas, producción y costos (PRODUCTION)

**Fuente:** `requisitos.md` §Grupo D — §Recetas y producción, §Diccionario de producción;
`master-execution-plan.md` §4.2 y §4.3

| ID | Requisito |
|---|---|
| RF-15.1 | Modelar recetas, subrecetas, ingredientes, rendimientos (mayor que cero), mermas y porciones; versionar recetas con vigencia por sucursal; un cambio crea versión nueva sin alterar órdenes ya iniciadas. |
| RF-15.2 | Calcular consumo esperado y costo con precisión decimal (tipo NUMERIC). |
| RF-15.3 | Mantener fichas técnicas con excepción local controlada por sucursal; conservar historial de versiones. |
| RF-15.4 | Gestionar órdenes y lotes de producción; registrar materiales consumidos y productos resultantes mediante contratos de INVENTORY; sin escritura directa cross-schema. |
| RF-15.5 | CATALOG conserva la referencia lógica a la versión efectiva de la receta administrada por PRODUCTION; no almacena la fórmula. |

---

### RF-16 — Compras y proveedores (PROCUREMENT)

**Fuente:** `requisitos.md` §Grupo F; `master-execution-plan.md` §5.1–5.4

| ID | Requisito |
|---|---|
| RF-16.1 | Gestionar proveedores con datos fiscales, contactos, productos suministrados, condiciones de pago, contratos y documentos; evaluar desempeño con historial de precios, cumplimiento y calidad. |
| RF-16.2 | Gestionar solicitudes, cotizaciones y órdenes con estados, versiones y aprobaciones por rol/importe; quien crea la operación no puede aprobarla cuando la política lo exige. |
| RF-16.3 | Registrar recepciones parciales/completas y diferencias; conciliar orden, recepción y factura de proveedor (tres vías); evitar facturas y recepciones duplicadas. |
| RF-16.4 | Gestionar cuentas por pagar con fechas de vencimiento; soportar compras centralizadas para varias sucursales y compras directas por sucursal. |
| RF-16.5 | Gestionar transferencias entre sucursales: solicitud, aprobación, despacho, tránsito y recepción; las diferencias no se ocultan. |
| RF-16.6 | Permitir extracción asistida de datos de facturas de proveedor (OCR/IA) con validación contra proveedor/orden/recepción y revisión humana antes de contabilizar. |

---

### RF-17 — Personal y recursos humanos (WORKFORCE)

**Fuente:** `requisitos.md` §Grupo H; `master-execution-plan.md` §6.1 y §6.2

| ID | Requisito |
|---|---|
| RF-17.1 | Gestionar empleados, cargos, departamentos, contratos y documentos laborales; datos personales protegidos con acceso mínimo por rol. |
| RF-17.2 | Gestionar horarios, turnos, asignaciones, asistencia, horas extra, descansos, ausencias y vacaciones; los horarios pertenecen a una sucursal. |
| RF-17.3 | Registrar correcciones de asistencia con motivo, actor y evidencia auditada. |
| RF-17.4 | Entregar a FINANCE los datos autorizados de turnos, asistencia y variables laborales; WORKFORCE no calcula ni paga nómina. |
| RF-17.5 | Registrar propinas y comisiones como datos de origen y métricas laborales; el cálculo y pago pertenecen a FINANCE. |
| RF-17.6 | Medir rendimiento por empleado (ventas atendidas, pedidos procesados, ticket promedio, puntualidad, horas trabajadas); las predicciones de demanda de personal pertenecen a ANALYTICS. |

---

### RF-18 — Clientes, fidelización y marketing (CUSTOMERS + AUTOMATION + INTEGRATIONS)

**Fuente:** `requisitos.md` §Grupo G; ADR-0014, ADR-0018;
`master-execution-plan.md` §6.3 y §6.4

| ID | Requisito |
|---|---|
| RF-18.1 | Gestionar perfiles de cliente con historial de consumo, preferencias y segmentación; datos compartibles dentro del tenant. |
| RF-18.2 | Registrar y mantener consentimientos por finalidad y canal; permitir revocación efectiva; no condicionar el servicio al consentimiento de marketing. |
| RF-18.3 | Gestionar puntos de fidelización, cupones, tarjetas de regalo y beneficios con vigencias y alcance autorizado; las reglas de acumulación son configurables. |
| RF-18.4 | Definir campañas y calendarios en AUTOMATION usando segmentos autorizados de CUSTOMERS; medir resultados en ANALYTICS. |
| RF-18.5 | Detectar clientes con abandono de frecuencia y proponer campañas de recuperación sin inferir consentimiento comercial. |
| RF-18.6 | Gestionar encuestas, opiniones y calificaciones con finalidad y permisos definidos. |
| RF-18.7 | Preservar perfil de cliente al eliminar un tenant conforme a ADR-0014. |

---

### RF-19 — Contabilidad, facturación y finanzas (FINANCE + BILLING)

**Fuente:** `requisitos.md` §Grupo I, §Separación de facturación, §Reglas financieras,
§Fase 7; `master-execution-plan.md` §7.1–7.5

| ID | Requisito |
|---|---|
| RF-19.1 | Gestionar plan de cuentas, centros de costo, asientos balanceados (debe = haber) y cierres de periodo; los periodos cerrados no se alteran sin reapertura auditada y autorizada. |
| RF-19.2 | Gestionar tesorería, cuentas por cobrar y pagar, flujo de caja y conciliaciones bancarias; las correcciones son asientos de reversión, no edición directa. |
| RF-19.3 | Emitir documentos fiscales electrónicos (factura, documento equivalente POS, nota crédito, nota de ajuste) conforme a normativa vigente (Colombia: DIAN); numeraciones por sucursal y punto de venta sin solapamiento. |
| RF-19.4 | Calcular IVA e impuesto nacional al consumo por producto y sucursal según reglas versionadas; no asumir tratamiento fiscal uniforme para todos los productos. |
| RF-19.5 | Calcular y pagar nómina, propinas, comisiones y bonificaciones a partir de los datos autorizados de WORKFORCE; FINANCE es el propietario de este cálculo. |
| RF-19.6 | Separar completamente la facturación SaaS (PLATFORM) de la facturación fiscal de los restaurantes (BILLING). |
| RF-19.7 | Operar fiscalmente offline únicamente con numeración vigente previamente asignada; los documentos pendientes de transmisión se marcan y se concilian sin duplicar consecutivos. |

---

### RF-20 — Analytics e inteligencia (ANALYTICS + IA transversal)

**Fuente:** `requisitos.md` §Grupo J, §Grupo K; `ROADMAP.md` §Fase 8;
ADR-0006 (IA sin schema propio aprobado)

| ID | Requisito |
|---|---|
| RF-20.1 | Proporcionar dashboards operativos (sucursal, marca, empresa, tenant consolidado) con KPIs, comparativos, metas y frescura de datos visible. |
| RF-20.2 | Generar reportes operativos (ventas, costos, rentabilidad, inventario, compras, clientes, empleados, cocina, caja) con filtros por fecha, sucursal, marca, empleado, categoría y canal. |
| RF-20.3 | Ofrecer consultas asistidas por IA sobre datos reales; mostrar periodo, sucursales, fuentes, confianza y supuestos en cada respuesta. |
| RF-20.4 | Proporcionar predicciones de ventas, demanda, inventario, compras y personal con indicación de incertidumbre e historial de calidad. |
| RF-20.5 | Detectar anomalías en ventas, caja, descuentos, anulaciones e inventario. |
| RF-20.6 | Permitir exportación de reportes con autorización, límites y auditoría; `mfa_verified` requerido para exportaciones masivas. |
| RF-20.7 | La IA es una capacidad transversal; no existe un módulo AI con schema propio hasta que se apruebe un ADR específico (ADR-0006). Los datos de predicciones y hallazgos se almacenan en el schema del módulo propietario del proceso. |
| RF-20.8 | Mantener auditoría de instrucciones, ejecuciones e interpretaciones de IA; exigir aprobación humana para acciones de alto impacto propuestas por IA. |

---

### RF-21 — Automatización (AUTOMATION)

**Fuente:** `requisitos.md` §Grupo K — §Constructor visual; `ROADMAP.md` §Fase 9

| ID | Requisito |
|---|---|
| RF-21.1 | Constructor visual de flujos con disparadores, condiciones, acciones, retrasos, aprobaciones, límites de ejecución, reintentos y DLQ. |
| RF-21.2 | Registrar ejecución, reintentos, estado y manejo de errores de cada flujo; los duplicados no repiten efectos. |
| RF-21.3 | Requerir aprobación de actor distinto para acciones sobre pagos, anulaciones y cambios de inventario iniciadas por automatización o IA. |

---

### RF-22 — Integraciones y API (INTEGRATIONS)

**Fuente:** `requisitos.md` §Grupo L; `ROADMAP.md` §Fase 9

| ID | Requisito |
|---|---|
| RF-22.1 | Gestionar conectores a pasarelas de pago, facturación electrónica (DIAN), WhatsApp Business, correo, SMS, Google Maps y plataformas de delivery; credenciales cifradas, aisladas por tenant, con rotación y revocación. |
| RF-22.2 | Exponer API pública versionada con autenticación, scopes, cuotas por cliente y documentación. |
| RF-22.3 | Gestionar webhooks con firma, reintentos, deduplicación y trazabilidad entre evento interno y resultado externo. |
| RF-22.4 | Gestionar hardware: dispositivos POS, impresoras, lectores, cajones, pantallas KDS y terminales de pago; el dispositivo no opera en otra sucursal sin autorización. |

---

### RF-23 — Auditoría transversal (AUDIT)

**Fuente:** `requisitos.md` §Diccionario de identidad — §Auditoría;
ADR-0026; `master-execution-plan.md` §0.8 y §8.6

> **Dependencia de fase:** los eventos auditables se producen desde la Fase 1,
> pero el módulo AUDIT como propietario formal se construye en la Fase 8.
> Hasta entonces, cada módulo registra sus propios eventos de auditoría en su
> schema; AUDIT los consolida al implementarse. Ver §5 (dependencias entre fases).

| ID | Requisito |
|---|---|
| RF-23.1 | Cada módulo es propietario de sus eventos de auditoría en su propio schema; AUDIT consolida mediante contratos versionados y entrega durable, sin crear tablas compartidas. |
| RF-23.2 | Registrar: actor, acción, recurso, tenant/sucursal, resultado, instante, motivo y correlación mínima. |
| RF-23.3 | Mantener auditoría SaaS separada de la auditoría de operaciones de cada tenant. |
| RF-23.4 | Proteger integridad, retención y acceso a evidencias; el acceso queda a su vez auditado. |

---

### RF-24 — Reportes y distribución (REPORTING)

**Fuente:** `requisitos.md` §Grupo J — §Personalización; `ROADMAP.md` §Fase 8;
`master-execution-plan.md` §8.5

| ID | Requisito |
|---|---|
| RF-24.1 | Gestionar plantillas versionadas de reportes con filtros, agrupaciones, campos seleccionables y comparación de periodos. |
| RF-24.2 | Programar generación y distribución respetando zona horaria y permisos vigentes al ejecutar. |
| RF-24.3 | Exportar datos en formatos autorizados con límites de filas, tamaño y frecuencia; exportaciones masivas requieren `mfa_verified` y quedan auditadas. |

---

### RF-25 — Portal de cliente (Fase 10)

**Fuente:** `ROADMAP.md` §Fase 10

| ID | Requisito |
|---|---|
| RF-25.1 | Permitir que clientes finales consulten reservas, hagan pedidos y sigan su estado. |
| RF-25.2 | Mostrar beneficios de fidelización, promociones activas e historial de consumo. |

---

## 4. Reglas de negocio y casos límite

**Fuente:** `requisitos.md` §Reglas oficiales de diseño, §Principios de aislamiento,
§Restricciones por dominio, §Reglas concurrentes; ADR-0013, ADR-0014, ADR-0019.

| ID | Regla |
|---|---|
| RN-01 | Aislamiento de tenant estricto: ningún dato de un tenant es accesible desde otro. Se aplica en API, base de datos (RLS), almacenamiento y IA. |
| RN-02 | Contexto completo obligatorio: toda operación de negocio lleva tenant, empresa legal, marca y sucursal; no se permiten operaciones sin contexto válido. |
| RN-03 | Idempotencia financiera: una operación de venta, pago, movimiento de inventario o documento fiscal no puede ejecutarse más de una vez con el mismo `operation_id`. |
| RN-04 | Consistencia distribuida por Saga: flujos multi-módulo sin XA/2PC; coordinados con Outbox/Inbox, Saga y compensaciones explícitas (ADR-0013). |
| RN-05 | Inmutabilidad del ledger: movimientos de inventario y asientos contables no se editan; las correcciones son operaciones de negocio nuevas y trazables. |
| RN-06 | Separación de ownership: ningún módulo accede a las tablas de otro; las referencias cross-módulo son IDs lógicos validados por contratos públicos. |
| RN-07 | Versionado de recetas: un cambio en una receta crea versión nueva; no altera órdenes de producción ya iniciadas. |
| RN-08 | Numeración fiscal sin solapamiento: rangos de numeración asignados a distintos puntos de venta o dispositivos no se solapan; la emisión offline requiere rango vigente preexistente. |
| RN-09 | Preservación de datos de clientes: al eliminar un tenant, los datos de clientes que deban conservarse por ley o contrato no se borran automáticamente (ADR-0014). |
| RN-10 | Separación de facturación SaaS y fiscal: las facturas que Restaurant OS emite a sus clientes SaaS no se mezclan con los documentos fiscales de los restaurantes. |
| RN-11 | Configuración central vs. excepción local: una excepción local no modifica el catálogo o configuración maestros; el origen del valor efectivo es visible. |
| RN-12 | Separación CATALOG/PRODUCTION/INVENTORY: sin escritura directa entre sus schemas; CATALOG tiene productos/agrupaciones; PRODUCTION tiene recetas/producción; INVENTORY tiene el ledger de existencias. |
| RN-13 | Frontend no es barrera de seguridad: toda frontera de entrada se revalida en el BFF, el backend propietario y los consumidores (ADR-0019). |
| RN-14 | Separación de funciones: quien crea una operación sensible no puede aprobarla cuando la política lo requiere. |
| RN-15 | Acceso de soporte SaaS solo con autorización explícita, alcance y duración acotados, auditoría completa; sin acceso automático ni break-glass implícito. |
| RN-16 | Offline limitado: operaciones no autorizadas para ejecución offline se bloquean en el dispositivo; documentos fiscales no se emiten sin numeración válida asignada. |
| RN-17 | Importes en NUMERIC: todos los precios, costos, impuestos y contabilidad usan tipo NUMERIC; nunca flotantes. |
| RN-18 | Restricciones de dominio: precios no negativos; cantidades de venta mayores que cero; descuentos no superan el límite permitido; inventario no acepta cantidades negativas si la política lo prohíbe; recetas con rendimiento > 0; transferencias con origen ≠ destino. |

---

## 5. Dependencias entre fases — rupturas y advertencias

Esta sección registra los casos en que un requisito de una fase depende de algo
que solo se construye en una fase posterior, o que requiere coordinación explícita.

| ID | Fase que necesita X | X se construye en | Impacto | Mitigación |
|---|---|---|---|---|
| DEP-01 | Fase 1 (IDENTITY, sesiones, MFA) | Fase 0.7 (PKI interna, TLS/mTLS) | La autenticación funcional requiere mTLS entre procesos; la PKI de producción no existe todavía. | La Fase 1 puede arrancar con TLS unidireccional en staging; mTLS mutuo es requisito antes de producción. `tls-crypto-policy.md` confirma que staging tiene step-ca; producción no tiene CAs ni certificados. |
| DEP-02 | Fase 2 (offline-first, RF-11.5) | Fase 1 (RF-02.7: rangos fiscales asignados a dispositivos) | El POS no puede emitir documentos fiscales offline sin rangos preexistentes. | La subfase 2.6 depende explícitamente de que 1.2.6 esté completado. No hay circularidad; es dependencia lineal. |
| DEP-03 | Fase 1–7 (todos los módulos emiten eventos auditables) | Fase 8 (AUDIT como módulo formal) | Las Fases 1–7 producen eventos auditables antes de que exista AUDIT. | Cada módulo registra sus eventos de auditoría en su propio schema desde Fase 1. AUDIT los consolida al construirse en Fase 8. RF-23 lo documenta explícitamente. No bloquea; requiere que cada módulo implemente su contrato de auditoría desde el inicio. |
| DEP-04 | Fase 7 (RF-19.5: nómina en FINANCE) | Fase 6 (RF-17: WORKFORCE entrega datos laborales) | FINANCE no puede calcular nómina sin los datos de WORKFORCE. | Fase 6 → Fase 7 es el orden correcto. No hay rotura. |
| DEP-05 | Fase 4 (RF-14.6: consumo automático por receta efectiva) | Fase 4 (RF-15.1: recetas versionadas en PRODUCTION) | INVENTORY necesita la receta efectiva de PRODUCTION en la misma fase. | Dentro de la Fase 4 el orden de construcción es: primero PRODUCTION (recetas) → luego el consumo automático en INVENTORY. No hay circularidad entre fases; sí hay orden interno obligatorio. |
| DEP-06 | Fase 2 (RF-08.6: modalidades de negocio activables) | Fase 1 (RF-03.5: configuración de modalidades por sucursal) | El POS no puede mostrar las operaciones correctas sin que la configuración de modalidades exista. | Dependencia lineal Fase 1 → Fase 2. No hay rotura. |
| DEP-07 | Fase 2 (POS, turnos de cajero) | Fase 6 (WORKFORCE: empleados y turnos) | En Fase 2 el POS necesita saber quién es el cajero activo y si su turno es válido. WORKFORCE como módulo de gestión laboral llega en Fase 6. | El POS en Fase 2 opera con la identidad del usuario (IDENTITY, Fase 1) y la caja activa (CASH, Fase 2). La gestión formal de turnos laborales (horarios planificados, aprobación de asistencia) espera a Fase 6. **El POS puede operar sin WORKFORCE; solo pierde la validación del turno laboral planificado.** |
| DEP-08 | Fase 7.5 (facturación DIAN) | Fase 9 (INTEGRATIONS: conectores concretos a proveedores) | La emisión de documentos electrónicos a la DIAN requiere un conector real con el proveedor habilitado. | `master-execution-plan.md` §7.5 y §9.4 modelan esto: 7.5 construye el ciclo documental en BILLING; 9.4 implementa el conector. BILLING puede operar en modo simulado/sandbox hasta que 9.4 esté listo. |

---

## 6. Requisitos no funcionales — valores aprobados

Los valores marcados **[APROBADO-PRD]** fueron aprobados por el propietario
del producto el 2026-12-22 como línea base del PRD; ningún documento normativo
los fija, y los documentos exigen dimensionarlos con pruebas antes de
producción, por lo que cada valor debe confirmarse (o ajustarse con evidencia)
en la fase que le corresponda. Los valores sin marca provienen directamente de
los documentos normativos.

### Seguridad

| ID | Requisito | Valor / condición |
|---|---|---|
| RNF-01 | Aislamiento multi-tenant | RLS activo y forzado en las 477 tablas con `tenant_id`; ninguna consulta devuelve filas de otro tenant en tests. Verificado en CI con PostgreSQL limpio (PR #54). |
| RNF-02 | Hashing de contraseñas | Argon2id exclusivo; salt único generado por la biblioteca; formato PHC. Parámetros mínimos: **[APROBADO-PRD]** `m_cost ≥ 65536` (64 MiB), `t_cost ≥ 3`, `p_cost ≥ 1`, conforme al ADR-0011. |
| RNF-03 | TLS entre procesos | TLS 1.2 mínimo, TLS 1.3 preferido. mTLS entre BFF ↔ backend y backend ↔ backend (gRPC). Sin SSLv3, TLS 1.0 ni TLS 1.1. Certificados de servicio con validez corta (**[APROBADO-PRD]** ≤ 30 días) y renovación automatizada. Fuente: `docs/infrastructure/tls-crypto-policy.md`. |
| RNF-04 | Secretos | Nunca en código, logs, imágenes ni variables de entorno en texto plano; solo referencias a gestor de secretos. Rotación y revocación documentadas en `rotation-runbooks.md`. |
| RNF-05 | Validación de entradas | Todas las fronteras validan; frontend nunca es la única barrera. 60 casos negativos definidos en `validation-negative-test-matrix.md`. Mass assignment rechazado con HTTP 400. |
| RNF-06 | Rate limits (protección de abuso) | **[APROBADO-PRD]** ≤ 60 req/min por IP en endpoints públicos no autenticados; ≤ 300 req/min por token en API autenticada; ≤ 10 intentos de autenticación fallidos por usuario en 15 minutos antes de bloqueo temporal. |
| RNF-07 | Gestión segura de archivos | Cuarentena, análisis antimalware, acceso temporal autorizado, metadata en módulo propietario. Tipos y tamaños máximos definidos por contrato de operación. **[APROBADO-PRD]** Tamaño máximo por archivo: 20 MB para imágenes de producto; 10 MB para documentos de proveedor. Fuente: ADR-0027. |

### Disponibilidad y recuperación

| ID | Requisito | Valor / condición |
|---|---|---|
| RNF-08 | Alta disponibilidad | PostgreSQL HA (primario + al menos 1 réplica síncrona). NATS JetStream HA (mínimo 3 nodos). Redis Cluster TLS (mínimo 3 nodos primarios + 3 réplicas). Fuente: ADR-0001, ADR-0016, ADR-0017. |
| RNF-09 | Backups y PITR | Backups diarios completos + WAL continuo. **[APROBADO-PRD]** RPO ≤ 5 minutos (PITR). Backups retenidos **[APROBADO-PRD]** ≥ 30 días. Restauración de prueba ejecutada antes de habilitar producción y **[APROBADO-PRD]** al menos una vez al mes en producción. |
| RNF-10 | RTO | **[APROBADO-PRD]** RTO ≤ 4 horas para recuperación de desastre completo; ≤ 15 minutos para failover de PostgreSQL HA hacia réplica síncrona. |
| RNF-11 | Pools de conexión | Pool separado por módulo/runtime; sin pool compartido entre módulos; los BFF no tienen pool PostgreSQL de negocio. Presupuesto de conexiones dimensionado con carga real antes de producción. Fuente: ADR-0010, `connection-budget.md`. |

### Rendimiento

| ID | Requisito | Valor / condición |
|---|---|---|
| RNF-12 | Identificadores | UUIDv7 en todas las entidades principales; orden temporal nativo en PostgreSQL. Fuente: ADR-0012. |
| RNF-13 | Latencia de API (POS) | **[APROBADO-PRD]** p99 ≤ 500 ms para comandos POS (crear pedido, registrar cobro) bajo carga nominal. Medido con OpenTelemetry RED. |
| RNF-14 | Latencia de API (consultas) | **[APROBADO-PRD]** p99 ≤ 1 s para consultas de catálogo y dashboard de sucursal bajo carga nominal. |
| RNF-15 | Caché | Redis Cluster como caché distribuida de consultas elegibles; fallback seguro cuando Redis no está disponible; Redis no es fuente de verdad ni broker durable. Fuente: ADR-0016. |
| RNF-16 | Carga nominal de referencia | **[APROBADO-PRD]** El sistema debe validarse con carga de referencia de al menos 50 sucursales activas simultáneamente, cada una con hasta 5 terminales POS concurrentes. Estos valores son de prueba, no límites de producto. |

### Observabilidad

| ID | Requisito | Valor / condición |
|---|---|---|
| RNF-17 | Telemetría | OpenTelemetry con propagación W3C Trace Context entre los cuatro procesos. Métricas RED (Rate, Errors, Duration) y USE (Utilization, Saturation, Errors) por proceso. Logs estructurados sin datos sensibles. Fuente: ADR-0004, ADR-0015. |
| RNF-18 | Alertas | Alertas con runbook por severidad definidas en `alert-matrix.md` antes de habilitar producción. **[APROBADO-PRD]** Tiempo máximo de detección de anomalía crítica (venta sin pago, fuga entre tenants): ≤ 5 minutos desde el evento. |

### Privacidad y cumplimiento

| ID | Requisito | Valor / condición |
|---|---|---|
| RNF-19 | Privacidad | Inventario de tratamientos, consentimientos por finalidad/canal, derechos de acceso/rectificación/eliminación, retención y eliminación por categoría y jurisdicción. Fuente: ADR-0018. |
| RNF-20 | Lanzamiento | La fase final de privacidad, términos legales y cumplimiento se completa antes de habilitar producción por mercado. Sin excepciones. Fuente: ADR-0018. |

### Resiliencia offline

| ID | Requisito | Valor / condición |
|---|---|---|
| RNF-21 | Cola offline durable | La cola local del POS debe sobrevivir al cierre forzado del proceso (crash, reinicio de OS). **[APROBADO-PRD]** Capacidad mínima: 500 operaciones en cola sin degradación. |
| RNF-22 | Tiempo máximo offline | **[APROBADO-PRD]** El dispositivo bloquea operaciones críticas (ventas en efectivo incluidas) si no se ha sincronizado en más de 24 horas continuas. Este umbral es configurable por sucursal dentro de los límites que defina el producto. |

### Calidad

| ID | Requisito | Valor / condición |
|---|---|---|
| RNF-23 | Cobertura de pruebas por riesgo | Pruebas unitarias, de integración, de seguridad, de contrato, E2E, de carga/resiliencia y operativas según el riesgo de cada subfase. Los tipos requeridos por subfase están en `master-execution-plan.md`. |
| RNF-24 | Cadena de suministro | SCA (cargo-deny), SBOM CycloneDX y atestaciones de procedencia en CI en cada merge a `main`. Sin dependencias con licencias incompatibles. Fuente: ADR-0024. |

### Internacionalización y escalabilidad

| ID | Requisito | Valor / condición |
|---|---|---|
| RNF-25 | Zona horaria e internacionalización | Zona horaria IANA explícita y obligatoria por sucursal; fechas internas en UTC; precios y contabilidad en NUMERIC. Soporte de múltiples monedas e idiomas configurables. |
| RNF-26 | Escalabilidad | Arquitectura preparada para separar módulos a microservicios por razón medible sin cambiar reglas de negocio. Shared database inicialmente; bases dedicadas para clientes Enterprise. Particionamiento por fecha evaluado para tablas de alto volumen (ventas, movimientos, auditoría). |

---

## 7. Qué queda fuera del alcance

| ID | Fuera de alcance | Justificación |
|---|---|---|
| OS-01 | Módulo AI con schema o tablas propias | ADR-0006 no aprueba un módulo propietario AI en esta etapa. |
| OS-02 | Módulos propuestos en `futuro.md` (Notifications, Document Management, Search, Scheduling, AI Platform) | Ideas no aprobadas; requieren ADR. |
| OS-03 | Motor de impuestos independiente o motor de precios/promociones como módulo separado | Mencionados en `futuro.md`; no aprobados. |
| OS-04 | Módulo PAYROLL independiente | El cálculo y pago de nómina pertenece a FINANCE; no hay módulo PAYROLL separado. `requisitos.md` §Grupo H lo confirma. |
| OS-05 | Certifications, homologaciones y permisos de operadores de pago por jurisdicción | Dependen de jurisdicciones concretas; no son requisitos de producto. |
| OS-06 | Gestión de activos fijos, control de calidad/inocuidad alimentaria y delivery propio con repartidores (más allá de integración con plataformas externas) | `futuro.md` los clasifica como dependientes del vertical. |
| OS-07 | Control de producción industrial | PRODUCTION gestiona recetas gastronómicas; otros verticales industriales no están comprometidos. |
| OS-08 | Anticipos y pagos parciales de reserva | Decisión registrada (§8.1): las reservas se gestionan sin anticipo monetario. Ningún documento normativo ni SQL define anticipos; ADR-0013 difiere el momento de captura de pagos al diseño de cada caso de uso. El único valor prepago aprobado son los saldos de tarjetas de regalo de CUSTOMERS (`requisitos.md` §Fidelización). |

---

## 8. Decisiones registradas y aprobaciones

### 8.1 Decisión registrada — anticipos de reserva

---

#### Evidencia registrada

**Ámbito afectado:** Fase 3 — RF-12 (reservas).

Los documentos describen reservas con confirmación, recordatorios, lista de
espera y control de no presentados (`requisitos.md` §Módulo 3), pero ninguna
decisión aprobada regula el cobro de un anticipo o depósito al crear una
reserva. Búsqueda exhaustiva ejecutada (2026-12-22) sobre todos los `.md`,
`.sql`, scripts y workflows del repositorio con los términos: anticipo, abono,
seña, prepago, depósito, garantía, pago parcial, pago inicial. Resultado:
cero coincidencias aplicables a reservas. Las únicas decisiones cercanas son:

- **Saldos prepago de tarjetas de regalo**, propiedad de CUSTOMERS
  (`requisitos.md` §Fidelización). Es dinero prepago almacenado, no un
  anticipo de reserva.
- **Reservas de existencias de inventario**, propiedad de INVENTORY
  (`requisitos.md` §Grupo E). Apartan stock, no dinero.
- **ADR-0013 §13**: el momento de solicitar o capturar un pago se decide en el
  diseño de cada caso de uso; el ADR no fija reglas comerciales. Es decir, la
  decisión quedó explícitamente diferida y nunca se resolvió para reservas.

**Nota de ownership:** la migración histórica `modulo_1_organization`
comenta que las reservas pertenecen a SALES; `requisitos.md` (fuente de
verdad) asigna reservas y lista de espera al Restaurant vertical coordinando
con SALES. Prevalece `requisitos.md`.

**Decisión registrada:** las reservas se gestionan sin anticipo monetario.
No existe ninguna decisión, requisito, tabla ni columna aprobada que introduzca
un anticipo, abono, seña, prepago o depósito de reserva; por tanto el PRD no
lo incluye como requisito y permanece fuera de alcance (§7, OS-08). Los
esquemas SQL tampoco modelan aún reservas ni tarjetas de regalo: las únicas
tablas de reservas existentes son `inventory.stock_reservations` (stock, no
dinero). Si el producto quiere anticipos en el futuro, requiere requisito
nuevo y, al cruzar módulos, un caso de uso diseñado conforme a ADR-0013.

#### Valores aprobados como línea base del PRD

El propietario del producto aprobó el 2026-12-22 los valores **[APROBADO-PRD]**
de §6 como línea base del PRD. Ninguno tiene fuente numérica en los documentos
normativos, que exigen confirmarlos con pruebas antes de producción; cada valor
se valida (o se ajusta con evidencia) en la fase que le corresponda:

1. RNF-02 — parámetros Argon2id (`m_cost`, `t_cost`, `p_cost`); validar en Fase 1 (1.3).
2. RNF-03 — validez máxima de certificados de servicio; validar en 0.7/1.x previo a producción.
3. RNF-06 — rate limits y bloqueo de autenticación; validar en Fase 2 (borde POS).
4. RNF-07 — tamaños máximos de archivo por tipo; validar al exponer carga de archivos (2.1/5.1).
5. RNF-09 — RPO y retención de backups; validar en 0.6/10.3.
6. RNF-10 — RTO completo y failover HA; validar en 10.3.
7. RNF-13 y RNF-14 — latencias p99 de comandos POS y consultas; validar con pruebas de carga de Fase 10.
8. RNF-16 — carga de referencia de prueba; validar en las pruebas de carga.
9. RNF-18 — tiempo máximo de detección de anomalía crítica; validar con alertas sintéticas de 0.8.
10. RNF-21 y RNF-22 — capacidad de cola offline y umbral de bloqueo por falta de sincronización; validar en 2.6/10.2.

---

## 9. ADR que condicionan los requisitos

| ADR | Título abreviado | Requisitos que condiciona |
|---|---|---|
| ADR-0001 | PostgreSQL, ownership y migraciones | RF-14 a RF-19; RNF-08, RNF-11 |
| ADR-0003 | Outbox/Inbox y Jobs | RN-04; RF-11; RNF-21 |
| ADR-0004 | W3C Trace Context | RNF-17 |
| ADR-0006 | IA sin schema propio | RF-20.7; OS-01 |
| ADR-0007 | Cuatro backends independientes | Topología completa |
| ADR-0008 | Ownership de módulos | Todos los RF por módulo |
| ADR-0010 | Pools de conexión | RNF-11 |
| ADR-0011 | Argon2id | RF-04.3; RNF-02 |
| ADR-0012 | UUIDv7 | RF-11.1; RNF-12 |
| ADR-0013 | Saga y consistencia distribuida | RN-04; DEP-05 |
| ADR-0014 | Baja de tenant y datos de clientes | RF-01.11; RF-18.7; RN-09 |
| ADR-0016 | Redis Cluster TLS | RNF-08; RNF-15 |
| ADR-0017 | NATS Core/JetStream HA | RNF-08 |
| ADR-0018 | Privacidad y retención | RF-18.2; RNF-19; RNF-20 |
| ADR-0019 | Validación de entradas | RN-13; RNF-05 |
| ADR-0021 | RBAC/ABAC y aislamiento | RF-05; RN-01 |
| ADR-0023 | Infraestructura, red y criptografía | RNF-03; RNF-04; DEP-01 |
| ADR-0024 | CI/CD y cadena de suministro | RNF-24 |
| ADR-0027 | Gestión segura de archivos | RF-06.5; RF-16.1; RNF-07 |

---

*Fin del PRD v1.2 — aprobado por el propietario del producto el 2026-12-22; decisiones registradas consolidadas y valores [APROBADO-PRD] adoptados como línea base sujetos a confirmación por pruebas en sus fases.*
