# Cheatsheet de AWS CLI (Entorno Local con `aws-emulator`)

Guía de referencia rápida con los comandos esenciales de **AWS CLI** listos para ejecutar en PowerShell contra tu entorno local (`https://127.0.0.1:4566`).

---

## 1. Configuración e Identidad

* **Ver configuración activa y origen de credenciales:**
  ```powershell
  aws configure list
  ```
* **Listar perfiles guardados:**
  ```powershell
  aws configure list-profiles
  ```
* **Consultar identidad activa (cuenta/usuario):**
  ```powershell
  aws sts get-caller-identity
  ```
* **Modificar un parámetro de configuración:**
  ```powershell
  aws configure set region us-east-1
  ```
* **Cambiar el formato de salida de cualquier comando:**
  Agrega `--output table`, `--output yaml`, `--output json` o `--output text`.

---

## 2. Amazon S3 (Almacenamiento de Objetos)

* **Listar buckets:**
  ```powershell
  aws s3 ls
  ```
* **Crear bucket:**
  ```powershell
  aws s3 mb s3://<nombre-bucket>
  ```
* **Eliminar bucket (vacío):**
  ```powershell
  aws s3 rb s3://<nombre-bucket>
  ```
* **Eliminar bucket con todo su contenido:**
  ```powershell
  aws s3 rb s3://<nombre-bucket> --force
  ```
* **Listar archivos dentro de un bucket:**
  ```powershell
  aws s3 ls s3://<nombre-bucket>/
  ```
* **Subir un archivo:**
  ```powershell
  aws s3 cp archivo.txt s3://<nombre-bucket>/
  ```
* **Descargar un archivo:**
  ```powershell
  aws s3 cp s3://<nombre-bucket>/archivo.txt .
  ```
* **Eliminar un archivo en S3:**
  ```powershell
  aws s3 rm s3://<nombre-bucket>/archivo.txt
  ```

### Comandos avanzados con `aws s3 sync`

* **Subir cambios locales (solo nuevos o modificados):**
  ```powershell
  aws s3 sync ./mi-carpeta s3://<nombre-bucket>/backup/
  ```
* **Descargar carpeta desde S3 a local:**
  ```powershell
  aws s3 sync s3://<nombre-bucket>/backup/ ./restaurado/
  ```
* **Espejo exacto (borra en destino lo que ya no existe en origen):**
  ```powershell
  aws s3 sync ./mi-carpeta s3://<nombre-bucket>/backup/ --delete
  ```
* **Filtrar archivos (`--exclude` / `--include`):**
  ```powershell
  aws s3 sync ./mi-carpeta s3://<nombre-bucket>/ --exclude "*.log" --exclude ".git/*"
  ```
* **Simular ejecución sin aplicar cambios (`--dryrun`):**
  ```powershell
  aws s3 sync ./mi-carpeta s3://<nombre-bucket>/ --delete --dryrun
  ```

---

## 3. Amazon DynamoDB (Base de Datos NoSQL)

* **Listar tablas:**
  ```powershell
  aws dynamodb list-tables
  ```
* **Crear tabla básica:**
  ```powershell
  aws dynamodb create-table --table-name Usuarios `
    --attribute-definitions AttributeName=id,AttributeType=S `
    --key-schema AttributeName=id,KeyType=HASH `
    --billing-mode PAY_PER_REQUEST
  ```
* **Insertar registro (`put-item`):**
  ```powershell
  aws dynamodb put-item --table-name Usuarios --item '{"id": {"S": "1"}, "nombre": {"S": "Ana"}}'
  ```
* **Leer todos los registros (`scan`):**
  ```powershell
  aws dynamodb scan --table-name Usuarios
  ```
* **Obtener un registro por clave (`get-item`):**
  ```powershell
  aws dynamodb get-item --table-name Usuarios --key '{"id": {"S": "1"}}'
  ```
* **Eliminar tabla:**
  ```powershell
  aws dynamodb delete-table --table-name Usuarios
  ```

---

## 4. Amazon SQS (Colas de Mensajes)

* **Listar colas:**
  ```powershell
  aws sqs list-queues
  ```
* **Crear cola:**
  ```powershell
  aws sqs create-queue --queue-name mi-cola
  ```
* **Enviar mensaje:**
  ```powershell
  aws sqs send-message --queue-url https://127.0.0.1:4566/000000000000/mi-cola --message-body "Hola mundo"
  ```
* **Recibir mensajes:**
  ```powershell
  aws sqs receive-message --queue-url https://127.0.0.1:4566/000000000000/mi-cola
  ```
* **Eliminar cola:**
  ```powershell
  aws sqs delete-queue --queue-url https://127.0.0.1:4566/000000000000/mi-cola
  ```

---

## 5. Amazon SNS (Notificaciones Pub/Sub)

* **Listar tópicos:**
  ```powershell
  aws sns list-topics
  ```
* **Crear tópico:**
  ```powershell
  aws sns create-topic --name mi-topico
  ```
* **Suscribir una cola SQS al tópico:**
  ```powershell
  aws sns subscribe --topic-arn arn:aws:sns:us-east-1:000000000000:mi-topico `
    --protocol sqs --notification-endpoint arn:aws:sqs:us-east-1:000000000000:mi-cola
  ```
* **Publicar mensaje:**
  ```powershell
  aws sns publish --topic-arn arn:aws:sns:us-east-1:000000000000:mi-topico --message "Evento generado"
  ```

---

## 6. AWS Lambda (Funciones Serverless)

* **Listar funciones:**
  ```powershell
  aws lambda list-functions
  ```
* **Crear función (desde archivo `.zip`):**
  ```powershell
  aws lambda create-function --function-name mi-funcion `
    --runtime python3.11 --handler index.handler `
    --role arn:aws:iam::000000000000:role/lambda-role `
    --zip-file fileb://funcion.zip
  ```
* **Invocar función:**
  ```powershell
  aws lambda invoke --function-name mi-funcion --payload '{"clave": "valor"}' respuesta.json
  ```
* **Eliminar función:**
  ```powershell
  aws lambda delete-function --function-name mi-funcion
  ```

---

## 7. AWS Secrets Manager y Systems Manager (SSM)

* **Crear secreto:**
  ```powershell
  aws secretsmanager create-secret --name db-pass --secret-string "12345"
  ```
* **Leer secreto:**
  ```powershell
  aws secretsmanager get-secret-value --secret-id db-pass
  ```
* **Guardar parámetro en SSM:**
  ```powershell
  aws ssm put-parameter --name "/app/env" --value "local" --type String
  ```
* **Leer parámetro de SSM:**
  ```powershell
  aws ssm get-parameter --name "/app/env"
  ```

---

## 8. Trucos útiles en PowerShell

* **Filtrar resultados con `--query` (JMESPath):**
  ```powershell
  aws s3api list-buckets --query "Buckets[].Name" --output table
  ```
* **Obtener ayuda integrada de cualquier servicio o subcomando:**
  ```powershell
  aws s3 sync help
  ```
