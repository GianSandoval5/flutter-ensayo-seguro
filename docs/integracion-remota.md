# Sustituir el sandbox por un backend de producción

La app recibe `DrillRepository`; `main.dart` inyecta `MobileLabDrillRepository`. No existe un servicio alojado ni cuenta conectada.

1. Implementa `DrillRepository` con HTTPS, DTO versionado y un cliente inyectable.
2. Añade autenticación real, autorización por recurso, cifrado, rotación de credenciales y borrado de cuenta.
3. Define migraciones, idempotencia, conflictos, telemetría con consentimiento y retención mínima.
4. Mantén MobileLab solo para desarrollo/CI y pruebas contractuales.
5. Prueba errores 401/403/409/429/5xx y sincronización antes de habilitar datos personales.

No cambies solo `MOBILELAB_URL` hacia Internet: el sandbox no es un backend de producción.
