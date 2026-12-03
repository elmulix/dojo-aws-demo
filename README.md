# dojo-aws-demo

Demo de clase para **Cloud Computing, DevOps y DevOps Culture** (UNIR), temas 3 y 4.

Une los dos temas en un solo flujo:

- **Tema 3 · DevOps Dojos:** cada cambio pasa por un pipeline de CI en GitHub Actions, el ritmo de retroalimentación de un hiper-sprint.
- **Tema 4 · Virtualización:** el pipeline crea una máquina virtual en AWS EC2, que corre sobre el hipervisor Nitro (basado en KVM), declarada como código con Terraform.

```
Pull request ──► dojo-ci (pruebas)
                    │
main ──► deploy-aws (manual) ──OIDC──► AWS IAM (rol dojo-deploy) ──► Terraform ──► EC2 t3.micro (Nitro)
                                                                                    └─► página web con sus metadatos
destroy-aws (manual) ──► terraform destroy
```

## Estructura

| Ruta | Contenido |
|---|---|
| `src/`, `test/` | Módulo mínimo y sus pruebas (`node --test`) |
| `.github/workflows/ci.yml` | CI en cada PR y push a `main` |
| `.github/workflows/deploy.yml` | Despliegue manual a AWS con OIDC y Terraform |
| `.github/workflows/destroy.yml` | Elimina los recursos al terminar la clase |
| `infra/` | Terraform: security group + EC2 con nginx; estado remoto en S3 |
| `aws/` | Política de confianza y de permisos del rol `dojo-deploy` (referencia) |

## Configuración en AWS (una sola vez)

Cuenta `842718155995`, región `us-east-1`.

1. **Proveedor OIDC de GitHub.** IAM → Proveedores de identidad → Agregar proveedor → OpenID Connect.
   - URL: `https://token.actions.githubusercontent.com`
   - Audiencia: `sts.amazonaws.com`
2. **Bucket para el estado de Terraform.** S3 → Crear bucket `dojo-aws-demo-tfstate-842718155995` en `us-east-1`, con el acceso público bloqueado y el versionado activado.
3. **Política de permisos.** IAM → Políticas → Crear política con el JSON de `aws/permissions-policy.json`. Nombre: `dojo-deploy-policy`.
4. **Rol.** IAM → Roles → Crear rol → Identidad web → proveedor `token.actions.githubusercontent.com`, audiencia `sts.amazonaws.com`, organización `elmulix`, repositorio `dojo-aws-demo`. Adjuntar `dojo-deploy-policy`. Nombre: `dojo-deploy`. La política de confianza resultante debe coincidir con `aws/trust-policy.json`.

Por qué OIDC: el pipeline recibe credenciales temporales en cada ejecución. No hay llaves de acceso guardadas en GitHub, y el rol solo puede usarlo este repositorio (condición `sub`).

> **Lección aprendida al montar este demo.** El primer despliegue falló con `Not authorized to perform sts:AssumeRoleWithWebIdentity`. En CloudTrail, el evento rechazado mostraba que el token llegaba con un *subject* que incluye los IDs inmutables del dueño y del repositorio:
> `repo:elmulix@69282141/dojo-aws-demo@1482543072:environment:produccion`.
> La política esperaba solo `repo:elmulix/dojo-aws-demo:*`. La solución fue aceptar ambos formatos (ver `aws/trust-policy.json`). Los IDs impiden que alguien que recree un repo con el mismo nombre herede el acceso. Es un buen ejemplo de diagnóstico con evidencia: *leer el log, no adivinar*.

## Guion del demo en clase (≈ 15 min)

1. **CI (Tema 3).** Crear una rama, cambiar `src/calc.js` y abrir un PR. Mostrar que `dojo-ci` corre solo y que un error en las pruebas pone el PR en rojo. Ojo: sin una regla de protección en `main` el PR en rojo **todavía se puede fusionar** (ver la sección 1A de `docs/guia-demo.pdf`). Los PR #1 (verde) y #2 (rojo) quedan abiertos como ejemplo.
2. **Despliegue (Temas 3 y 4).** Actions → `deploy-aws` → *Run workflow*. Recorrer los pasos:
   - `configure-aws-credentials`: el token OIDC se cambia por credenciales temporales.
   - `aws sts get-caller-identity`: el pipeline «es» el rol `dojo-deploy`.
   - `terraform plan` / `apply`: la VM como código.
3. **Resultado.** Abrir la URL del resumen de la ejecución. La página muestra el ID, el tipo y la zona de la instancia. En el resumen aparece el hipervisor reportado por AWS (`nitro`).
4. **Consola de AWS.** EC2 → Instancias → `dojo-web`: mostrar las etiquetas `Reto`, `Proyecto` y `Gestion=terraform`.
5. **Cierre.** Actions → `destroy-aws` → *Run workflow*. Confirmar en EC2 que la instancia quedó terminada.

## Costos

Una `t3.micro` cuesta centavos de dólar por hora (y entra en la capa gratuita de cuentas elegibles). Ejecute siempre `destroy-aws` al terminar.

## Ejercicios para el alumno

- Cambiar `instance_type` a `t2.micro` y comparar el hipervisor que reporta AWS (`xen` frente a `nitro`).
- Agregar un *environment* `produccion` con aprobación manual y explicar su relación con los acuerdos de trabajo del Dojo.
- Calcular la frecuencia de despliegue y el lead time con `gh run list` y `gh pr list`.
