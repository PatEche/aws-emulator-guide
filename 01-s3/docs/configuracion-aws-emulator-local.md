# Guía: Ejecutar AWS Emulator en local con Docker (Windows)

AWS no publica una imagen precompilada de **AWS Emulator**, por lo que primero debes construir la imagen localmente a partir de un `Dockerfile` y luego iniciar el contenedor montando un directorio compartido para credenciales, certificados y configuración.

## Requisitos previos
* Tener **Docker** instalado y en ejecución en Windows.
* Revisar los requisitos generales en [Setting up AWS Emulator](https://docs.aws.amazon.com/emulator/latest/userguide/).

---

## 1. Crear el `Dockerfile`
En un directorio vacío, crea un archivo llamado `Dockerfile` con el siguiente contenido:

```dockerfile
FROM public.ecr.aws/amazonlinux/amazonlinux:2023-minimal
ADD [https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS/latest/aws-emulator-x86_64.rpm](https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS/latest/aws-emulator-x86_64.rpm) /tmp/aws-emulator.rpm
RUN rpm -i /tmp/aws-emulator.rpm && rm /tmp/aws-emulator.rpm \
    && mkdir -p /home/emulator && chown 1000 /home/emulator
USER 1000
ENV HOME=/home/emulator EMULATOR_BIND_ADDRESS=0.0.0.0
ENTRYPOINT ["aws-emulator"]



# Configuración de AWS CLI con `aws-emulator` en Local (Windows / PowerShell)

Guía paso a paso con los comandos exactos utilizados para limpiar credenciales previas, levantar el emulador en Docker y configurar AWS CLI por HTTPS con certificado local.

---

## 1. Limpieza de credenciales previas

Para evitar conflictos con cuentas reales de AWS, primero verificamos y limpiamos cualquier credencial o variable de entorno previa:

```powershell
# Limpiar variables de entorno de la sesión actual
Remove-Item Env:AWS_ACCESS_KEY_ID, Env:AWS_SECRET_ACCESS_KEY, Env:AWS_SESSION_TOKEN, Env:AWS_PROFILE -ErrorAction SilentlyContinue

# Eliminar archivos de configuración y credenciales anteriores
Remove-Item ~\.aws\credentials, ~\.aws\config -ErrorAction SilentlyContinue

# Verificar estado limpio
aws configure list
```

---

## 2. Arranque del contenedor `aws-emulator` en Docker

Definimos el puerto `4566` y ejecutamos el contenedor usando `--user root` y un volumen administrado por Docker (`aws-emulator-data`) para evitar errores de permisos de escritura (`Operation not permitted` / `Permission denied`) en Windows:

```powershell
$port = 4566
docker run --rm --user root --memory=2g --memory-swap=2g -p "127.0.0.1:${port}:${port}" `
  -v "aws-emulator-data:/home/emulator/.aws/emulator" `
  aws-emulator -p $port
```

> **Nota:** Mantén esta ventana de PowerShell abierta mientras trabajas. Los datos creados persisten en el volumen `aws-emulator-data`.

---

## 3. Extracción y configuración de credenciales del emulador

`aws-emulator` tiene autenticación habilitada y genera sus propias credenciales internas al arrancar. Para obtenerlas y registrarlas en AWS CLI (en una segunda terminal de PowerShell):

```powershell
# 1. Consultar las credenciales generadas dentro del volumen
docker run --rm -v "aws-emulator-data:/data" alpine cat /data/4566/emulator_credentials

# 2. Guardar las llaves obtenidas en el perfil local por defecto
aws configure set aws_access_key_id EMULATORFFE4830CA123
aws configure set aws_secret_access_key BCB5BE40A236EC037727308751AAEA1C6B9FA782
```

*(Nota: Si recreas el volumen `aws-emulator-data` desde cero, vuelve a ejecutar el paso 1 por si el emulador genera nuevas llaves).*

---

## 4. Configuración de HTTPS y certificado local (`ca.pem`)

El emulador expone los servicios a través de `https://127.0.0.1:4566` usando un certificado autofirmado. Para evitar advertencias SSL (`InsecureRequestWarning`) o problemas de codificación UTF-16 en PowerShell al redirigir salidas con `>`, copiamos el archivo directamente con `docker cp`:

```powershell
# Asegurar que exista la carpeta .aws
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.aws" | Out-Null

# Extraer el certificado CA intacto desde el volumen
$id = docker create -v "aws-emulator-data:/data" alpine
docker cp "${id}:/data/4566/ca.pem" "$env:USERPROFILE\.aws\emulator-ca.pem"
docker rm $id

# Configurar AWS CLI para apuntar siempre al emulador y confiar en su certificado
aws configure set endpoint_url https://127.0.0.1:4566
aws configure set ca_bundle "$env:USERPROFILE\.aws\emulator-ca.pem"
```

---

## 5. Ajuste de región y verificación final

Configuramos `us-east-1` como región por defecto (evitando el error `InvalidLocationConstraint` al crear buckets de S3) y comprobamos el funcionamiento:

```powershell
# Establecer región por defecto
aws configure set region us-east-1

# Crear y listar un bucket de prueba en local
aws s3 mb s3://aws-emulator-test
aws s3 ls
```

Salida esperada:
```text
2026-12-01 14:05:58 aws-emulator-test
```
