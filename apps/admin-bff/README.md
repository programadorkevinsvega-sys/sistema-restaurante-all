# admin-bff

Proceso BFF administrativo independiente. Expone HTTP/OpenAPI para los frontends administrativos y coordina llamadas a los backends mediante contratos; no es propietario de las reglas de negocio de los módulos de plataforma.

El paquete Rust y su punto de entrada mínimo forman parte del workspace raíz. Este scaffold solo verifica la separación del proceso; no implementa todavía su composición, endpoints, autenticación, autorización ni lógica de negocio.
