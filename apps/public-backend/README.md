# public-backend

Proceso backend independiente responsable de las capacidades de negocio públicas que le correspondan. Sus módulos viven bajo backend/public-backend/modules/.

El paquete Rust y su punto de entrada mínimo forman parte del workspace raíz. Este scaffold solo verifica la separación del proceso; no implementa todavía su composición, endpoints, autenticación, autorización ni lógica de negocio.
