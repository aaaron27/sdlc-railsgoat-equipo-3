# Presentación final · OWASP RailsGoat

Equipo 3: Aaron Pérez (`aaaron27`), Daniel Rojas (`odrojasrod`), Alexander Murillo (`AlexanderMurilloSancho`) y `torvalds`.
Repositorio: `aaaron27/sdlc-railsgoat-equipo-3`.

## 1. La app y su arquitectura (1 minuto)

OWASP RailsGoat es un portal web de recursos humanos y nómina desarrollado en Ruby on Rails con base de datos SQLite. Permite a los empleados gestionar su perfil, información laboral, salarios, beneficios, tiempo libre, mensajería interna y plan de retiro. También expone una API REST en `/api/v1/users` y un panel administrativo bajo `/admin/:admin_id/...`.

En el DFD (`seguridad/fase-2/dfd.drawio.svg`) identificamos tres fronteras de confianza principales:

1. **Cliente externo frente al servidor Rails:** separa a visitantes anónimos, usuarios registrados y clientes API del controlador web que recibe las peticiones HTTP.
2. **Aplicación frente a almacenamiento:** separa la lógica de negocio de la base de datos SQLite y de los archivos locales en disco.
3. **Rutas de usuario frente al panel administrativo:** separa las operaciones regulares de empleado de las funciones privilegiadas de gestión de usuarios y salarios en `/admin/:admin_id/...`.

## 2. Los tres riesgos más altos (1 minuto)

De acuerdo con nuestra matriz de riesgos (`seguridad/fase-2/matriz-riesgos.md`), los riesgos prioritarios son:

* **R-01 (P=3, I=3, Riesgo=9):** Acceso anónimo a datos laborales y SSN por identificador secuencial en `GET /users/:id/work_info`.
  * **Caso de abuso:** #4 (Suplantación, CWE-862, carta AUTHORIZATION5).
  * **Requerimiento:** ASVS 8.2.1. Verificar permisos explícitos a nivel de función y recurso antes de servir `GET /users/:id/work_info`, denegando por defecto peticiones anónimas o no autorizadas.
  * **Tratamiento:** Corregir.
* **R-04 (P=3, I=3, Riesgo=9):** Saturación y caída del servidor por falta de límite de peticiones en `GET /login`.
  * **Caso de abuso:** #6 (Denegación de servicio, CWE-770, carta C9).
  * **Requerimiento:** ASVS 2.4.1. Implementar limitación de tasa y protección contra automatización abusiva en `GET /login` y `POST /login`.
  * **Tratamiento:** Mitigar.
* **R-06 (P=2, I=3, Riesgo=6):** Acceso sin autorización al panel administrativo `/admin/:admin_id/get_all_users` y alteración de salarios. Empata en puntaje con R-02, R-03 y R-05, pero tiene impacto directo en integridad de nómina.
  * **Caso de abuso:** #8 (Repudio, CWE-862, carta SM9).
  * **Requerimiento:** ASVS 8.2.1. Comprobar en el backend que el usuario autenticado posea `admin: true` y coincida con la sesión activa en todas las rutas bajo `/admin/:admin_id/...`.
  * **Tratamiento:** Corregir.

## 3. Qué encontró cada técnica (2 minutos)

| Debilidad | CWE | ARA o casos de abuso | SAST | SCA | Secretos | DAST | Prueba |
|:---|:---|:---|:---|:---|:---|:---|:---|
| Acceso anónimo e IDOR en `GET /users/:id/work_info` (R-01 / #4) | CWE-862 | Sí | Sí (regla propia) | No | No | No | Sí |
| Falta de validación de rol administrativo en rutas laborales (R-02 / #3) | CWE-862 | Sí | Sí (regla propia) | No | No | No | Sí |
| Exposición de credenciales y atributos internos en `GET /api/v1/users` y código (R-03 / #5) | CWE-798 | Sí | Parcial | No | Sí (Gitleaks) | Parcial | Sí |
| Falta de límite de peticiones en `GET /login` (R-04 / #6) | CWE-770 | Sí | No | No | No | No | Sí |
| IDOR al modificar cuentas en `PATCH /users/:id` (R-05 / #7) | CWE-639 | Sí | Sí (regla propia) | No | No | No | Sí |
| Acceso sin autorización a `/admin/:admin_id/get_all_users` (R-06 / #8) | CWE-862 | Sí | No | No | No | No | Sí |
| Gemas y paquetes base vulnerables en `Gemfile.lock` y contenedor | CWE-1395 | No | No | Sí (Dependabot y Trivy) | No | No | No |

Lección: ninguna técnica detectó todo por sí sola. Las fallas de autorización por rol, la ausencia de rate limiting y la lógica de negocio solo aparecieron en el ARA y en las pruebas de abuso (`seguridad/fase-4/pruebas/test_casos_abuso.py`). SAST únicamente detectó los patrones de IDOR cuando escribimos nuestra regla propia de Semgrep (`idor-busqueda-directa-usuario.yml`), mientras que las vulnerabilidades en dependencias de terceros solo fueron visibles con SCA mediante Dependabot y Trivy.

## 4. Demo del gate (2 minutos)

* **Release firmado:** mostramos la etiqueta `v1.0.2` publicada en GitHub Releases y la ejecución en verde del workflow `fase5-release.yml`, que corre Trivy como gate, genera el SBOM y firma la imagen del contenedor por digest.
* **Verificación de la attestation:** validamos en vivo la procedencia y firma de la imagen publicada usando el digest del release para comprobar que el artefacto no fue alterado tras salir del pipeline.
* **PR bloqueado por el gate:** mostramos un Pull Request bloqueado por `fase3-seguridad-pr.yml` tras quitar `warn-only: true` y exigir revisiones mediante el Branch Ruleset en `main`, impidiendo el merge ante hallazgos de alta severidad de Dependency Review, Semgrep o Gitleaks.

## 5. Lo que queda pendiente (1 minuto)

* **Riesgos aceptados de la línea base:** las vulnerabilidades altas y críticas de Trivy que no se corrigieron en esta iteración quedaron documentadas con su justificación en `seguridad/fase-5/.trivyignore.yaml`. Corresponden en su mayoría a dependencias heredadas de la versión antigua de Ruby y Rails en RailsGoat cuya actualización rompe compatibilidad.
* **Qué haríamos con una semana más:**
  1. Implementar limitación de tasa real en `/login` con `rack-attack` para cerrar R-04 de forma definitiva.
  2. Migrar la versión base de Ruby, Rails y las gemas críticas para reducir las excepciones en `.trivyignore.yaml`.
  3. Integrar la ejecución automática de `pytest seguridad/fase-4/pruebas` en cada Pull Request para evitar regresiones en los controles de autorización.
