# 🚀 DESPLIEGUE DE JFROG CON DOCKER - Guía Completa

## Requisitos Previos

### Software Requerido
- **Docker**: v20.10 o superior
- **Docker Compose**: v2.0 o superior
- **Git**: Para clonar el repositorio
- **Java**: Recomendado JDK 17 (solo para pruebas locales)
- **Maven**: Recomendado 3.8+ (solo para pruebas locales)

### Requisitos de Sistema
- **CPU**: Mínimo 2 cores, recomendado 4
- **RAM**: Mínimo 4GB, recomendado 8GB
- **Almacenamiento**: Mínimo 10GB disponibles
- **Conexión**: Acceso a internet (para descargar imágenes Docker)

### Verificar Instalación
```bash
# Verificar Docker
docker --version
# Esperado: Docker version 20.10.x o superior

# Verificar Docker Compose
docker-compose --version
# Esperado: Docker Compose version 2.x.x o superior

# Verificar espacio disponible
df -h
# Necesitamos al menos 10GB en la partición home
```

---

## Parte 1: Despliegue Básico con Docker Compose

### Paso 1: Descargar los Archivos

```bash
# Clonar el repositorio (si no lo tienes ya)
git clone https://github.com/Virtualizacion-de-sistemas/VS-Students2526.git
cd VS-Students2526

# Hacer pull para sincronizar cambios recientes
git pull origin main

# Navegar a la carpeta del trabajo
cd tools/jfrog
pwd
# Deberías ver: .../tools/jfrog
```

### Paso 2: Revisar los Archivos Docker

```bash
# Verificar que existen los archivos necesarios
ls -la
# Deberías ver:
# docker-compose.yml
# Dockerfile (opcional)
# pipelines.yml
# values.yml

# Ver contenido del docker-compose.yml
cat docker-compose.yml
```

### Paso 3: Iniciar los Servicios

```bash
# Cambiar a la carpeta jfrog si no estás ya ahí
cd tools/jfrog

# Iniciar los servicios en segundo plano (-d = detached mode)
docker-compose up -d

# Deberías ver:
# Creating network "jfrog_jfrog-network" with driver "bridge"
# Creating artifactory-postgres ... done
# Creating artifactory       ... done
```

### Paso 4: Monitorear el Arranque

```bash
# Ver el estado de los contenedores
docker-compose ps

# Esperado: ambos servicios en estado "Up"
# CONTAINER ID   IMAGE                        STATUS
# xxxxx          postgres:16.8                Up 2 minutes
# xxxxx          releases-docker.jfrog.io...  Up 1 minute

# Ver los logs de Artifactory
docker-compose logs artifactory

# ESPERAR hasta ver mensajes de SUCCESS y readiness
# Líneas importantes a buscar:
# "Artifactory started successfully"
# "Router service started successfully"

# Para salir de los logs: Ctrl+C
```

### Paso 5: Verificar Conectividad

```bash
# Esperar 2-3 minutos para que Artifactory esté completamente listo
# Luego, verificar que el servicio responde

# Opción 1: Con curl
curl -u admin:password http://localhost:8081/artifactory/api/v1/system/ping

# Esperado: {"status":"OK"}

# Opción 2: Abrir en navegador
# http://localhost:8081

# Deberías ver la interfaz de Artifactory
# Credenciales por defecto: admin / password
```

---

## Parte 2: Configuración de Repositorios Maven

### Paso 1: Acceder a la Interfaz Web

```bash
# Abrir navegador en:
http://localhost:8081

# Login con credenciales por defecto:
# Usuario: admin
# Contraseña: password

# ⚠️ IMPORTANTE: Cambiar la contraseña en primer acceso
# Ve a: Settings → Security → Manage Users → admin → Change Password
```

### Paso 2: Crear Repositorios Locales

#### Crear repositorio para releases

1. **Navegar a**: Administration → Repositories → Local Repositories
2. **Click en**: "New Local Repository"
3. **Nombre**: `libs-release-local`
4. **Tipo de paquete**: Maven
5. **Click**: Save & Finish
6. **Configuración adicional** (opcional):
   - Enable Xray scanning: ON
   - Prevent Artifacts Deletion: ON (para producción)

#### Crear repositorio para snapshots

1. **Navegar a**: Administration → Repositories → Local Repositories
2. **Click en**: "New Local Repository"
3. **Nombre**: `libs-snapshot-local`
4. **Tipo de paquete**: Maven
5. **Snapshot Version Behavior**: Unique
6. **Click**: Save & Finish

### Paso 3: Crear Repositorio Remoto (Proxy de Maven Central)

1. **Navegar a**: Administration → Repositories → Remote Repositories
2. **Click en**: "New Remote Repository"
3. **Nombre**: `libs-remote-central`
4. **Tipo de paquete**: Maven
5. **URL**: `https://repo1.maven.org/maven2/`
6. **Configuración importante**:
   - Enable Xray scanning: ON
   - Suppress Pom Checks: OFF
7. **Click**: Save & Finish

### Paso 4: Crear Repositorio Virtual

1. **Navegar a**: Administration → Repositories → Virtual Repositories
2. **Click en**: "New Virtual Repository"
3. **Nombre**: `libs-release`
4. **Tipo de paquete**: Maven
5. **Repositories**:
   - Agregar `libs-release-local`
   - Agregar `libs-remote-central`
6. **Default Deployment Repository**: `libs-release-local`
7. **Click**: Save & Finish

Repetir el proceso para crear `libs-snapshot` con:
- `libs-snapshot-local` + `libs-remote-central`
- Default Deployment: `libs-snapshot-local`

### Resultado Esperado

```
Repositorios configurados:
├── Local
│   ├── libs-release-local
│   └── libs-snapshot-local
├── Remote
│   └── libs-remote-central
└── Virtual
    ├── libs-release
    └── libs-snapshot
```

---

## Parte 3: Integración con Maven - JFrog CLI

### Paso 1: Instalar JFrog CLI

```bash
# En Linux/macOS
curl -fL https://install-cli.jfrog.io | sh

# En Windows (PowerShell como Admin)
powershell "Start-Process -Wait -Verb RunAs powershell '-NoProfile iwr https://releases.jfrog.io/artifactory/jfrog-cli/v2-jf/[RELEASE]/jfrog-cli-windows-amd64/jf.exe -OutFile $env:SYSTEMROOT\system32\jf.exe'"

# Verificar instalación
jf --version
# Esperado: jfrog-cli/[version]
```

### Paso 2: Configurar Conexión a Artifactory

```bash
# Configurar el servidor Artifactory
jf c add

# El CLI preguntará:
# 1. Server ID: artifactory (o el nombre que prefieras)
# 2. URL: http://localhost:8081
# 3. Username: admin
# 4. Password: (la contraseña que cambiaste)
# 5. Detectar provider: No
# 6. Default server: Yes

# Verificar configuración
jf c show
# Deberías ver la configuración del servidor
```

### Paso 3: Configurar Maven en el Proyecto

```bash
# Si tienes un proyecto Maven local, navega a su directorio
# Si no, usaremos el ejemplo: ejemplo-proyecto-maven/

cd ejemplo-proyecto-maven

# O crea un nuevo proyecto
mkdir -p mi-proyecto
cd mi-proyecto
mvn archetype:generate -DgroupId=com.ejemplo -DartifactId=app -DarchetypeArtifactId=maven-archetype-quickstart -DinteractiveMode=false

# Una vez en el directorio del proyecto, configurar Maven
jf mvn-config

# El CLI preguntará:
# 1. Resolver dependencies from Artifactory? Y
# 2. Server ID: artifactory (o el que creaste)
# 3. Repo for releases: libs-release
# 4. Repo for snapshots: libs-snapshot-local
# 5. Deploy artifacts? Y
# 6. Deployer repo for releases: libs-release-local
# 7. Deployer repo for snapshots: libs-snapshot-local

# Verificar la configuración se guardó
ls -la .jfrog/projects/maven.yaml
cat .jfrog/projects/maven.yaml
```

### Paso 4: Ejecutar un Build

```bash
# Estar en el directorio del proyecto Maven
# Construir el proyecto
jf mvn clean install --build-name=mi-primera-build --build-number=1

# Esto ejecutará:
# 1. Descarga de dependencias desde Artifactory
# 2. Compilación del código
# 3. Ejecución de tests
# 4. Empaquetamiento del JAR
# 5. Publicación de artefactos en Artifactory

# Esperado: Build Success

# Ver los artefactos publicados en Artifactory
# http://localhost:8081 → Browse → libs-release-local
```

---

## Parte 4: Publicación de Build Info

### Paso 1: Publicar Metadatos de Build

```bash
# Después de un build exitoso, publicar la información completa
jf rt build-publish mi-primera-build 1

# Esto publica:
# - Todos los artefactos generados
# - Todas las dependencias utilizadas
# - Variables de compilación
# - Timestamps y información de ejecución
```

### Paso 2: Verificar en la Interfaz Web

```bash
# Navegar a Artifactory UI
# http://localhost:8081

# Ir a: Browse → libs-release-local
# Deberías ver los JAR y archivos publicados

# Ver Build Info completo:
# Applications → Builds
# Buscar "mi-primera-build"
# Ver todas las dependencias y artefactos
```

---

## Parte 5: Escaneo de Seguridad con Xray

### Paso 1: Escanear Build

```bash
# Escanear el build publicado con Xray
jf rt build-scan mi-primera-build 1

# Esto analiza:
# - Vulnerabilidades conocidas (CVEs)
# - Problemas de licencias
# - Configuración insegura

# Esperado: Escaneo completado (puede tomar 1-2 minutos)
```

### Paso 2: Ver Resultados

```bash
# En la interfaz web
# http://localhost:8081

# Ir a: Applications → Builds
# Buscar "mi-primera-build"
# Click en el build
# Ver tab "Xray Scan Results"

# O usar CLI
jf rt build-scan-result mi-primera-build 1
```

---

## Parte 6: Prueba Completa - Tutorial Paso a Paso

### 🧪 PRUEBA 1: Despliegue Básico (5 minutos)

**Objetivo**: Verificar que Artifactory está funcionando

**Pasos**:
1. Ejecutar `docker-compose up -d`
2. Esperar 2-3 minutos
3. Verificar con `curl -u admin:password http://localhost:8081/artifactory/api/v1/system/ping`
4. Abrir navegador en `http://localhost:8081`
5. Login con admin/password

**Resultado esperado**: Ver la interfaz de Artifactory sin errores

---

### 🧪 PRUEBA 2: Crear Repositorios (10 minutos)

**Objetivo**: Configurar los repositorios Maven necesarios

**Pasos**:
1. Acceder a Administration → Repositories
2. Crear 4 repositorios según el documento anterior:
   - 2 locales (releases, snapshots)
   - 1 remoto (proxy de Maven Central)
   - 2 virtuales (para releases y snapshots)
3. Verificar que todos aparecen en Administration → Repositories

**Resultado esperado**: Todos los repositorios creados y visibles

---

### 🧪 PRUEBA 3: Build Maven Local (15 minutos)

**Objetivo**: Compilar un proyecto Maven con JFrog CLI

**Pasos**:
```bash
# 1. Navegar al directorio del proyecto
cd tools/jfrog/ejemplo-proyecto-maven

# 2. Verificar que maven.yaml existe
cat .jfrog/projects/maven.yaml

# 3. Ejecutar build
jf mvn clean install --build-name=test-build --build-number=1

# 4. Publicar información de build
jf rt build-publish test-build 1

# 5. Verificar en Artifactory
# http://localhost:8081 → Browse → libs-release-local
# Deberías ver los JAR publicados
```

**Resultado esperado**: 
- Build exitoso
- Artefactos publicados en Artifactory
- Build info visible en Applications → Builds

---

### 🧪 PRUEBA 4: Escaneo de Seguridad (5 minutos)

**Objetivo**: Ejecutar escaneo de vulnerabilidades con Xray

**Pasos**:
```bash
# 1. Escanear el build
jf rt build-scan test-build 1

# 2. Ver resultados en CLI
jf rt build-scan-result test-build 1

# 3. Ver en la interfaz web
# http://localhost:8081 → Applications → Builds
# Buscar test-build y ver tab "Xray Scan Results"
```

**Resultado esperado**: 
- Escaneo completado
- Reporte de vulnerabilidades (puede estar vacío si no hay issues)

---

### 🧪 PRUEBA 5: Pipeline CI/CD (Avanzado - 20 minutos)

**Objetivo**: Configurar y ejecutar el pipeline YAML completo

**Pasos**:
1. En Artifactory, ir a Administration → Pipelines
2. Click en "Create Pipeline"
3. Copiar contenido de `pipelines.yml` en el editor
4. Editar `values.yml` con tus datos
5. Guardar y ejecutar
6. Ver progreso en "Builds"

**Nota**: Requiere Git connectors y Pipelines habilitado

---

## Parte 7: Comandos Útiles de Mantenimiento

### Monitoreo

```bash
# Ver estado de contenedores
docker-compose ps

# Ver logs de Artifactory (últimas 50 líneas)
docker-compose logs --tail=50 artifactory

# Ver logs de PostgreSQL
docker-compose logs --tail=50 postgresql

# Ver logs en tiempo real
docker-compose logs -f

# Usar Ctrl+C para salir de los logs
```

### Limpiar y Reiniciar

```bash
# Detener servicios (sin eliminar datos)
docker-compose stop

# Reiniciar servicios
docker-compose start

# Reiniciar servicios (recrear contenedores)
docker-compose restart

# Parar y eliminar contenedores (CUIDADO: elimina datos)
docker-compose down

# Eliminar todo incluyendo volúmenes (CUIDADO: elimina TODO)
docker-compose down -v
```

### Limpieza de Espacio

```bash
# Ver espacio usado por Docker
docker system df

# Eliminar imágenes no usadas
docker image prune -a

# Eliminar volúmenes no usados
docker volume prune

# Limpiar sistema completo (cuidado)
docker system prune -a
```

---

## Parte 8: Solución de Problemas

### Problema 1: Puerto 8081 ya en uso

```bash
# Error: Cannot assign requested address

# Solución 1: Verificar qué usa el puerto
lsof -i :8081

# Solución 2: Usar puerto diferente
# Editar docker-compose.yml:
# ports:
#   - "8082:8081"  # Usar 8082 en lugar de 8081

# Luego acceder a: http://localhost:8082
```

### Problema 2: Artifactory no inicia

```bash
# Ver logs detallados
docker-compose logs artifactory

# Buscar errores específicos:
# - "OutOfMemory": Aumentar memoria disponible
# - "Database connection": Verificar PostgreSQL
# - "Port already in use": Ver Problema 1

# Solución: Reintentar
docker-compose restart artifactory
sleep 30
docker-compose logs artifactory
```

### Problema 3: PostgreSQL no conecta

```bash
# Error: cannot connect to repository db

# Verificar que PostgreSQL está corriendo
docker-compose ps postgresql

# Si no está corriendo:
docker-compose restart postgresql

# Esperar a que esté listo
sleep 10
docker-compose restart artifactory
```

### Problema 4: Maven no encuentra dependencias

```bash
# Error: Could not find artifact com.example:app

# Verificar configuración Maven
cat .jfrog/projects/maven.yaml

# Verificar que repos existen en Artifactory
# http://localhost:8081 → Administration → Repositories

# Limpiar caché local
rm -rf ~/.m2/repository

# Reintentar build
jf mvn clean install
```

---

## Parte 9: Verificación Final - Checklist

Ejecuta esto para verificar que todo está funcionando:

```bash
#!/bin/bash

echo "=== VERIFICACIÓN DE JFROG DEPLOYMENT ==="

echo "1. Verificar Docker"
docker --version && echo "✓ Docker OK" || echo "✗ Docker NO OK"

echo -e "\n2. Verificar Docker Compose"
docker-compose --version && echo "✓ Docker Compose OK" || echo "✗ Docker Compose NO OK"

echo -e "\n3. Verificar contenedores corriendo"
docker-compose ps && echo "✓ Contenedores OK" || echo "✗ Contenedores NO OK"

echo -e "\n4. Verificar conectividad Artifactory"
curl -u admin:password http://localhost:8081/artifactory/api/v1/system/ping && echo "✓ Artifactory OK" || echo "✗ Artifactory NO OK"

echo -e "\n5. Verificar JFrog CLI"
jf --version && echo "✓ JFrog CLI OK" || echo "✗ JFrog CLI NO OK"

echo -e "\n6. Verificar configuración Maven"
[ -f .jfrog/projects/maven.yaml ] && echo "✓ Maven config OK" || echo "✗ Maven config NO OK"

echo -e "\n=== VERIFICACIÓN COMPLETADA ==="
```

Guardar como `verificar.sh` y ejecutar:
```bash
chmod +x verificar.sh
./verificar.sh
```

---

## Siguientes Pasos

1. ✅ Despliegue básico completado
2. ✅ Repositorios configurados
3. ✅ Build Maven ejecutado
4. ✅ Artefactos publicados
5. 📚 Siguiente: Ver [INTRODUCCION.md](./INTRODUCCION.md) para teoría
6. 📚 Siguiente: Ver [PIPELINE_EJEMPLO.md](./PIPELINE_EJEMPLO.md) para pipeline avanzado

---

**Última actualización**: 12 de enero de 2026
