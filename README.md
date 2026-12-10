# dojo-aws-demo

Demos de clase para **Cloud Computing, DevOps y DevOps Culture** (UNIR): temas 3 y 4 (Dojo y VM en EC2) y temas 5 y 6 (entorno efímero serverless por pull request, ver más abajo).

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
| `aws/` | Política de confianza y de permisos del rol `dojo-deploy` y confianza del rol `dojo-preview-lambda` (referencia) |
| `.github/workflows/preview.yml` | Entorno efímero por PR: Lambda + Function URL (temas 5 y 6) |
| `preview/` | Código de la Lambda (`app/`) y su Terraform (`infra/`) |

## Para alumnos: usa tu propia cuenta de AWS

Este repositorio **no** despliega en la cuenta del profesor desde un fork: los roles de esa cuenta solo aceptan tokens de `elmulix/dojo-aws-demo`. Cada alumno usa su fork y su cuenta.

1. **Fork.** En GitHub, *Fork* este repositorio a tu cuenta. En tu fork, pestaña *Actions* → *I understand my workflows, go ahead and enable them*.
2. **Tu cuenta de AWS.** Entra a la consola con un usuario IAM (no root) → CloudFormation → *Crear pila* → *Cargar un archivo de plantilla* → `aws/alumno-cloudformation.yaml`. Parámetros:
   - `GitHubOwner`: tu usuario de GitHub.
   - `RepoName`: el nombre de tu fork (normalmente `dojo-aws-demo`).
   - `CrearProveedorOIDC`: `si`, salvo que tu cuenta ya tenga el proveedor `token.actions.githubusercontent.com`.

   Marca la casilla que reconoce la creación de recursos de IAM y crea la pila (unos 2 minutos).
3. **Variables del repositorio.** En tu fork: *Settings* → *Secrets and variables* → *Actions* → pestaña *Variables* → *New repository variable*. Copia los valores de la pestaña *Salidas* de la pila:

   | Variable | Salida de la pila |
   |---|---|
   | `AWS_ROLE_ARN` | `AWSROLEARN` |
   | `LAMBDA_ROLE_ARN` | `LAMBDAROLEARN` |
   | `TF_STATE_BUCKET` | `TFSTATEBUCKET` |
   | `AWS_REGION` | `AWSREGION` |

   Son variables, no secretos: ninguna es una credencial. Sin ellas, los jobs que tocan AWS simplemente no se ejecutan.
4. **Prueba.** Crea una rama en tu fork, cambia algo y abre un PR **dentro de tu fork** (base: `main` de tu fork). Verás la URL de tu entorno en el PR.
5. **Al terminar el curso.** Cierra tus PR (destruye los entornos), ejecuta `destroy-aws` si usaste el demo de EC2, vacía el bucket de estado y elimina la pila de CloudFormation.

Protecciones que trae la plantilla: el rol solo acepta tu repositorio, EC2 se limita a `t3.micro`/`t2.micro`, Lambda y logs se limitan al prefijo `dojo-preview-`. Se recomienda además un AWS Budget con alerta de 5 USD en tu cuenta.

## Configuración en la cuenta del profesor (referencia)

Cuenta `842718155995`, región `us-east-1`. Variables del repositorio `elmulix/dojo-aws-demo`: `AWS_ROLE_ARN`, `LAMBDA_ROLE_ARN`, `TF_STATE_BUCKET`, `AWS_REGION`. Los alumnos no necesitan esta sección.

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

---

# Demo temas 5 y 6 · Entorno efímero por pull request

Cada pull request crea su propio entorno **serverless** en AWS y lo destruye al cerrarse.

```
PR abierto / nuevo commit ──► pruebas ──► OIDC ──► Terraform ──► Lambda dojo-preview-pr-N + Function URL
                                                                └─► comentario en el PR con la URL
PR cerrado o fusionado ─────► OIDC ──► terraform destroy ──► comentario "entorno eliminado"
```

Cada PR tiene su propio estado de Terraform (`dojo-aws-demo/preview/pr-N.tfstate`), así que varios alumnos pueden tener entornos al mismo tiempo sin pisarse.

## Qué ilustra

| Tema | Concepto | Dónde se ve |
|---|---|---|
| 5 | Entornos de desarrollo y pruebas bajo demanda, paridad con producción | Un entorno por PR, creado y destruido por el pipeline |
| 5 | Control de la proliferación (sprawl) | Destrucción automática, etiquetas `Proyecto`, `Entorno`, `PR` |
| 6 | FaaS / serverless frente a IaaS | Comparar con el demo de EC2: sin SO que administrar y costo cero en reposo |
| 6 | Responsabilidad compartida | El rol IAM y la URL pública son responsabilidad del cliente, no de AWS |
| 6 | FinOps | Logs con retención de 1 día, arquitectura arm64 (Graviton), nada queda encendido |
| 6 | DevOps y nube | Autoservicio: el desarrollador obtiene un entorno sin pedirlo a operaciones |

## Configuración en AWS (una sola vez, además de la del demo anterior)

1. **Rol de ejecución de la Lambda.** IAM → Roles → Crear rol → Servicio de AWS → Lambda. Adjuntar la política administrada `AWSLambdaBasicExecutionRole`. Nombre: `dojo-preview-lambda`. Su confianza debe coincidir con `aws/preview-lambda-trust-policy.json`.
2. **Permisos del pipeline.** IAM → Políticas → `dojo-deploy-policy` → Editar → reemplazar con el JSON actualizado de `aws/permissions-policy.json`. La declaración `SoloInstanciasPequenas` niega cualquier EC2 que no sea `t3.micro` o `t2.micro`. Las declaraciones `Preview*` solo permiten:
   - administrar funciones cuyo nombre empieza con `dojo-preview-`,
   - sus grupos de logs `/aws/lambda/dojo-preview-*`,
   - pasar únicamente el rol `dojo-preview-lambda` y solo al servicio Lambda.

> **Lección para clase: el cambio de octubre de 2025.** Desde esa fecha, AWS exige dos permisos para que una Function URL pública responda: `lambda:InvokeFunctionUrl` y `lambda:InvokeFunction` (este último limitado con la condición `lambda:InvokedViaFunctionUrl`). Muchos tutoriales anteriores solo agregan el primero y la URL responde 403. Ver `preview/infra/main.tf`.

## Guion del demo en clase (≈ 15 min)

1. **Abrir el PR.** Crear una rama, cambiar algo visible (por ejemplo, `sumar` en `src/calc.js` o el texto de `preview/app/index.js`) y abrir un PR contra `main`.
2. **Recorrer el pipeline.** Actions → `preview-efimero`: `pruebas` → `desplegar`. Mostrar la autenticación OIDC, el `terraform apply` y la prueba de humo.
3. **Abrir la URL** que el bot comenta en el PR. Que el grupo la abra en el celular.
4. **Nuevo commit en el mismo PR.** El entorno se actualiza; el comentario cambia al nuevo commit.
5. **Romper una prueba a propósito.** El job `pruebas` falla y `desplegar` ni siquiera corre: el pipeline protege el entorno.
6. **Consola de AWS.** Lambda → `dojo-preview-pr-N`: etiquetas, variables de entorno, política basada en recursos (los dos permisos de la URL).
7. **Cerrar el PR.** El job `destruir` elimina todo y el comentario cambia a "entorno eliminado". Confirmar en la consola que la función ya no existe.

## Costos

Prácticamente cero: Lambda cobra por invocación y por milisegundo, y la capa gratuita incluye un millón de invocaciones al mes. Un entorno olvidado no cuesta nada mientras nadie lo invoque, a diferencia de una EC2 encendida. Aun así, se recomienda un **AWS Budget** con alerta (por ejemplo, 5 USD) en la cuenta de demos.

## Ejercicios para el alumno

- Medir el *cold start*: invocar la URL tras 15 minutos sin uso y comparar el tiempo de respuesta con una segunda llamada.
- Cambiar `architectures` a `x86_64` y comparar el precio por GB-segundo en la página de precios de Lambda.
- Cambiar `authorization_type` a `AWS_IAM` y explicar por qué la URL deja de ser pública (responsabilidad compartida).
- Agregar un workflow programado que destruya entornos con más de 24 horas (gobierno de la proliferación).
