# public-bff

Proceso BFF público independiente. Expone HTTP/OpenAPI para las aplicaciones públicas y coordina llamadas a los backends mediante contratos; no sustituye al Public Backend.

El paquete Rust y su punto de entrada mínimo forman parte del workspace raíz. Este scaffold solo verifica la separación del proceso; no implementa todavía su composición, endpoints, autenticación, autorización ni lógica de negocio.
