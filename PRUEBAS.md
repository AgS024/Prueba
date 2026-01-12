# 🧪 GUÍA DE PRUEBAS COMPLETA - JFrog Artifactory y Pipelines

Este documento te guía paso a paso para realizar pruebas prácticas del sistema JFrog.

---

## 📋 Tabla de Contenidos de Pruebas

| Prueba | Duración | Dificultad | Descripción |
|--------|----------|-----------|-------------|
| [Prueba 1](#prueba-1-despliegue-básico) | 3-5 min | ⭐ Fácil | Levantar Artifactory con Docker |
| [Prueba 2](#prueba-2-crear-repositorios) | 10 min | ⭐ Fácil | Configurar repositorios Maven |
| [Prueba 3](#prueba-3-instalar-jfrog-cli) | 5 min | ⭐ Fácil | Instalar y configurar JFrog CLI |
| [Prueba 4](#prueba-4-ejecutar-build-maven) | 10-15 min | ⭐⭐ Medio | Compilar proyecto con Maven |
| [Prueba 5](#prueba-5-publicar-build-info) | 5 min | ⭐⭐ Medio | Publicar metadatos del build |
| [Prueba 6](#prueba-6-escaneo-seguridad) | 5 min | ⭐⭐ Medio | Ejecutar escaneo de vulnerabilidades |
| [Prueba 7](#prueba-7-pipeline-completo) | 20-30 min | ⭐⭐⭐ Avanzado | Configurar pipeline YAML |

---

## ✅ Prueba 1: Despliegue Básico

**Objetivo**: Verificar que Artifactory se levanta correctamente con Docker

**Duración**: 3-5 minutos

### Pasos

```bash
# Paso 1: Navegar a la carpeta correcta
cd /ruta/a/VS-Students2526/tools/jfrog
pwd

# Paso 2: Iniciar Docker Compose
docker-compose up -d

# Salida esperada:
# Creating network "jfrog_jfrog-network" with driver "bridge"
# Creating artifactory-postgres ... done
# Creating artifactory       ... done
```

### Verificación

```bash
# Paso 3: Esperar 2-3 minutos (Artifactory necesita inicializar)
sleep 120

# Paso 4: Verificar que ambos contenedores están corriendo
docker-compose ps

# Salida esperada:
# CONTAINER ID   IMAGE                              STATUS
# xxxxxxx        postgres:16.8                      Up 2 minutes
# xxxxxxx        releases-docker.jfrog.io/...      Up 2 minutes

# Paso 5: Verificar conectividad con curl
curl -u admin:password http://localhost:8081/artifactory/api/v1/system/ping

# Salida esperada:
# {"status":"OK"}

# Paso 6: Abrir en navegador
open http://localhost:8081
# O en Linux: xdg-open http://localhost:8081

# Deberías ver:
# - Pantalla de login de Artifactory
# - Opción para ingresar credenciales
```

### ✅ Verificación de Éxito

- [ ] Docker Compose shows both containers "Up"
- [ ] Curl devuelve {"status":"OK"}
- [ ] Navegador carga http://localhost:8081
- [ ] Se ve la interfaz de login de Artifactory

---

## ✅ Prueba 2: Crear Repositorios Maven

**Objetivo**: Configurar los repositorios Maven necesarios en Artifactory

**Duración**: 10 minutos

### Pasos

#### 2a. Login en Artifactory

```bash
# Abrir en navegador (si no lo hiciste en Prueba 1)
http://localhost:8081

# Credenciales por defecto:
# Usuario: admin
# Contraseña: password
```

#### 2b. Cambiar Contraseña (IMPORTANTE)

1. Click en **Settings** (engranaje) → **Users**
2. Click en **admin**
3. Click en **Change Password**
4. Ingresa nueva contraseña (recuérdala)
5. **Save**

#### 2c. Crear Repositorio Local para Releases

1. **Administration** → **Repositories** → **Local Repositories**
2. **New Local Repository**
3. **Repository Key**: `libs-release-local`
4. **Package Type**: `Maven`
5. **Enable Xray scanning**: Toggle ON
6. **Save & Finish**

✅ Verificación: Deberías ver `libs-release-local` en la lista

#### 2d. Crear Repositorio Local para Snapshots

1. **Administration** → **Repositories** → **Local Repositories**
2. **New Local Repository**
3. **Repository Key**: `libs-snapshot-local`
4. **Package Type**: `Maven`
5. **Snapshot Version Behavior**: `Unique`
6. **Save & Finish**

✅ Verificación: Deberías ver `libs-snapshot-local` en la lista

#### 2e. Crear Repositorio Remoto (Proxy de Maven Central)

1. **Administration** → **Repositories** → **Remote Repositories**
2. **New Remote Repository**
3. **Repository Key**: `libs-remote-central`
4. **Package Type**: `Maven`
5. **URL**: `https://repo1.maven.org/maven2/`
6. **Save & Finish**

✅ Verificación: Deberías ver `libs-remote-central` en la lista

#### 2f. Crear Repositorio Virtual para Releases

1. **Administration** → **Repositories** → **Virtual Repositories**
2. **New Virtual Repository**
3. **Repository Key**: `libs-release`
4. **Package Type**: `Maven`
5. **Repositories** (en orden):
   - `libs-release-local`
   - `libs-remote-central`
6. **Default Deployment Repository**: `libs-release-local`
7. **Save & Finish**

✅ Verificación: Deberías ver `libs-release` en la lista

#### 2g. Crear Repositorio Virtual para Snapshots

1. **Administration** → **Repositories** → **Virtual Repositories**
2. **New Virtual Repository**
3. **Repository Key**: `libs-snapshot`
4. **Package Type**: `Maven`
5. **Repositories** (en orden):
   - `libs-snapshot-local`
   - `libs-remote-central`
6. **Default Deployment Repository**: `libs-snapshot-local`
7. **Save & Finish**

✅ Verificación: Deberías ver `libs-snapshot` en la lista

### ✅ Verificación Final de Prueba 2

```bash
# En curl
curl -u admin:password http://localhost:8081/artifactory/api/repositories

# Deberías ver una lista JSON con:
# - libs-release-local
# - libs-snapshot-local
# - libs-remote-central
# - libs-release
# - libs-snapshot
```

---

## ✅ Prueba 3: Instalar JFrog CLI

**Objetivo**: Instalar y configurar JFrog CLI para interactuar con Artifactory

**Duración**: 5 minutos

### Pasos

```bash
# Paso 1: Instalar JFrog CLI
curl -fL https://install-cli.jfrog.io | sh

# Paso 2: Verificar instalación
jf --version

# Esperado: jfrog-cli/X.XX.X

# Paso 3: Configurar conexión a Artifactory
jf c add

# Responde a las preguntas:
# Server ID: artifactory
# URL: http://localhost:8081
# Username: admin
# Password: (tu nueva contraseña)
# SSH key path: (dejar en blanco)
# Detect provider: No
# Default server: Yes

# Paso 4: Verificar configuración
jf c show
```

### ✅ Verificación

```bash
# Ejecutar comando ping
jf rt ping

# Esperado:
# Pinging Artifactory...
# OK
```

---

## ✅ Prueba 4: Ejecutar Build Maven

**Objetivo**: Compilar un proyecto Maven con JFrog CLI

**Duración**: 10-15 minutos

### Pasos

```bash
# Paso 1: Navegar al proyecto ejemplo
cd /ruta/a/VS-Students2526/tools/jfrog/ejemplo-proyecto-maven

# Paso 2: Verificar estructura
ls -la
# Deberías ver:
# - pom.xml
# - src/
# - .jfrog/

# Paso 3: Configurar Maven en el proyecto
jf mvn-config

# Responde a preguntas:
# Resolver dependencies: Yes
# Server ID: artifactory
# Repo for releases: libs-release
# Repo for snapshots: libs-snapshot
# Deploy artifacts: Yes
# Deployer repo for releases: libs-release-local
# Deployer repo for snapshots: libs-snapshot-local

# Paso 4: Verificar que maven.yaml se creó
cat .jfrog/projects/maven.yaml

# Deberías ver configuración de Maven
```

### Ejecutar el Build

```bash
# Paso 5: Compilar el proyecto
jf mvn clean install --build-name=prueba-build --build-number=1

# Esto ejecutará:
# - Limpieza (clean)
# - Descarga de dependencias desde Artifactory
# - Compilación
# - Ejecución de tests
# - Empaquetamiento

# Esperado: BUILD SUCCESS

# Paso 6: Verificar artefactos publicados
curl -u admin:password http://localhost:8081/artifactory/api/v2/repositories/libs-release-local/storage

# Deberías ver referencias al proyecto compilado
```

### ✅ Verificación en Interfaz Web

1. Abrir http://localhost:8081
2. **Browse** → **libs-release-local**
3. Deberías ver la carpeta del proyecto: `com/ejemplo/jfrog/ejemplo-maven-app/`

---

## ✅ Prueba 5: Publicar Build Info

**Objetivo**: Publicar metadatos completos del build a Artifactory

**Duración**: 5 minutos

### Pasos

```bash
# Paso 1: Publicar información de build
jf rt build-publish prueba-build 1

# Salida esperada:
# Publishing Build Info to Artifactory...
# Successfully published build info

# Paso 2: Verificar en Artifactory
# En navegador: http://localhost:8081
# Applications → Builds
# Buscar "prueba-build"
```

### Ver Detalles Completos

```bash
# Paso 3: Ver build-info en CLI
jf rt build-info prueba-build 1

# Verás información completa:
# - Nombre del build
# - Número del build
# - Duración
# - Artefactos generados
# - Dependencias utilizadas
# - Usuario y host
# - Timestamp
```

### ✅ Verificación

- [ ] Build aparece en Applications → Builds
- [ ] Se muestra información completa del build
- [ ] Se listan todos los artefactos y dependencias

---

## ✅ Prueba 6: Escaneo de Seguridad (Xray)

**Objetivo**: Ejecutar escaneo de vulnerabilidades con Xray

**Duración**: 5 minutos

### Pasos

```bash
# Paso 1: Escanear el build con Xray
jf rt build-scan prueba-build 1

# Salida esperada:
# Scanning build...
# Scan completed

# Paso 2: Ver resultados en CLI
jf rt build-scan-result prueba-build 1

# Verás:
# - Número de vulnerabilidades por severidad
# - Licencias detectadas
# - Componentes escaneados

# Paso 3: Ver resultados en navegador
# http://localhost:8081
# Applications → Builds
# Click en "prueba-build"
# Tab: "Xray Scan Results"
```

### Interpretar Resultados

```
Si ves algo como:
✓ Critical: 0
✓ High: 0
✓ Medium: 2
✓ Low: 1

Significa:
- 0 vulnerabilidades críticas ✅
- 0 vulnerabilidades altas ✅
- 2 vulnerabilidades medias (revisar)
- 1 vulnerabilidad baja (revisar)
```

---

## ✅ Prueba 7: Pipeline Completo (Avanzado)

**Objetivo**: Configurar y ejecutar el pipeline CI/CD completo

**Duración**: 20-30 minutos

### Paso 1: Habilitar Pipelines en Artifactory

En la versión OSS de Artifactory, Pipelines es limitado. Para prueba completa necesitarías:

```bash
# Option 1: Usar versión trial de JFrog Platform
# Descargar en: https://jfrog.com/download-xray/

# Option 2: Simular pipeline con comandos manuales
# (Lo que se muestra abajo)
```

### Paso 2: Simular Pipeline Manualmente

```bash
# Este script simula los 4 pasos del pipeline

#!/bin/bash

echo "=== SIMULACIÓN DE PIPELINE CI/CD ==="

# Variables
BUILD_NAME="simulation-pipeline"
BUILD_NUMBER=1
PROJECT_DIR="./ejemplo-proyecto-maven"

# PASO 1: Build Maven
echo -e "\n[PASO 1] Compilando con Maven..."
cd $PROJECT_DIR
jf mvn clean install --build-name=$BUILD_NAME --build-number=$BUILD_NUMBER

if [ $? -ne 0 ]; then
    echo "❌ Build falló"
    exit 1
fi
echo "✓ Build exitoso"

# PASO 2: Publicar Build Info
echo -e "\n[PASO 2] Publicando información de build..."
jf rt build-publish $BUILD_NAME $BUILD_NUMBER
echo "✓ Build info publicada"

# PASO 3: Escaneo de Seguridad
echo -e "\n[PASO 3] Escaneando con Xray..."
jf rt build-scan $BUILD_NAME $BUILD_NUMBER
echo "✓ Escaneo completado"

# PASO 4: Promoción a Producción
echo -e "\n[PASO 4] Promocionando a producción..."
jf rt build-promote $BUILD_NAME $BUILD_NUMBER \
    --source-repo=libs-release-local \
    --target-repo=libs-release-local \
    --status=RELEASED
echo "✓ Promoción completada"

echo -e "\n=== PIPELINE COMPLETADO EXITOSAMENTE ==="
```

### Guardar y Ejecutar

```bash
# Crear archivo de script
cat > run-pipeline.sh << 'EOF'
#!/bin/bash

echo "=== SIMULACIÓN DE PIPELINE CI/CD ==="

BUILD_NAME="simulation-pipeline"
BUILD_NUMBER=$(($(date +%s) / 60))
PROJECT_DIR="./ejemplo-proyecto-maven"

echo -e "\n[PASO 1] Compilando con Maven..."
cd $PROJECT_DIR
jf mvn clean install --build-name=$BUILD_NAME --build-number=$BUILD_NUMBER

if [ $? -ne 0 ]; then
    echo "❌ Build falló"
    exit 1
fi

echo -e "\n[PASO 2] Publicando información de build..."
jf rt build-publish $BUILD_NAME $BUILD_NUMBER

echo -e "\n[PASO 3] Escaneando con Xray..."
jf rt build-scan $BUILD_NAME $BUILD_NUMBER

echo -e "\n[PASO 4] Viendo resultados..."
jf rt build-scan-result $BUILD_NAME $BUILD_NUMBER

echo -e "\n=== PIPELINE COMPLETADO ==="
EOF

# Hacer ejecutable
chmod +x run-pipeline.sh

# Ejecutar
./run-pipeline.sh
```

### ✅ Verificación Final

```bash
# Ver todos los builds ejecutados
jf rt builds

# Deberías ver:
# - prueba-build (de Prueba 5)
# - simulation-pipeline (del script)

# Ver build info completo
jf rt build-info simulation-pipeline $BUILD_NUMBER

# Verificar en navegador
# http://localhost:8081 → Applications → Builds
```

---

## 📊 Checklist de Todas las Pruebas

Ejecuta esto para verificar todo:

```bash
#!/bin/bash

echo "🔍 VERIFICACIÓN COMPLETA DEL SISTEMA JFROG"
echo "==========================================="
echo ""

# Prueba 1: Docker
echo "1️⃣ Verificando Docker..."
if docker --version &> /dev/null; then
    echo "   ✅ Docker instalado: $(docker --version)"
else
    echo "   ❌ Docker no instalado"
fi

# Prueba 2: Docker Compose
echo ""
echo "2️⃣ Verificando Docker Compose..."
if docker-compose --version &> /dev/null; then
    echo "   ✅ Docker Compose instalado: $(docker-compose --version)"
else
    echo "   ❌ Docker Compose no instalado"
fi

# Prueba 3: Contenedores corriendo
echo ""
echo "3️⃣ Verificando contenedores..."
if [ $(docker ps -q | wc -l) -ge 2 ]; then
    echo "   ✅ Contenedores corriendo:"
    docker ps --format "table {{.Names}}\t{{.Status}}"
else
    echo "   ❌ Contenedores no está corriendo"
fi

# Prueba 4: Conectividad Artifactory
echo ""
echo "4️⃣ Verificando Artifactory..."
if curl -s -u admin:password http://localhost:8081/artifactory/api/v1/system/ping | grep -q "OK"; then
    echo "   ✅ Artifactory respondiendo correctamente"
else
    echo "   ❌ Artifactory no responde"
fi

# Prueba 5: JFrog CLI
echo ""
echo "5️⃣ Verificando JFrog CLI..."
if jf --version &> /dev/null; then
    echo "   ✅ JFrog CLI instalado: $(jf --version)"
else
    echo "   ❌ JFrog CLI no instalado"
fi

# Prueba 6: Repositorios
echo ""
echo "6️⃣ Verificando repositorios..."
REPOS=$(curl -s -u admin:password http://localhost:8081/artifactory/api/repositories | grep -o '"key":"[^"]*"' | wc -l)
echo "   ✅ Repositorios encontrados: $REPOS"

# Prueba 7: Builds
echo ""
echo "7️⃣ Verificando builds..."
if command -v jf &> /dev/null; then
    BUILDS=$(jf rt builds | grep -c "prueba-build" || echo "0")
    echo "   ✅ Builds encontrados: $BUILDS"
else
    echo "   ⚠️ No se pudo verificar builds (JFrog CLI no disponible)"
fi

echo ""
echo "==========================================="
echo "✅ VERIFICACIÓN COMPLETADA"
```

Guardar como `verify-all.sh` y ejecutar:

```bash
chmod +x verify-all.sh
./verify-all.sh
```

---

## 📝 Resumen de Pruebas

| # | Prueba | Estado | Notas |
|----|--------|--------|-------|
| 1 | Despliegue Básico | ⬜ | |
| 2 | Crear Repositorios | ⬜ | |
| 3 | Instalar JFrog CLI | ⬜ | |
| 4 | Build Maven | ⬜ | |
| 5 | Publicar Build Info | ⬜ | |
| 6 | Escaneo Seguridad | ⬜ | |
| 7 | Pipeline Completo | ⬜ | |

Marca con ✅ cuando completes cada prueba.

---

## 🎓 Próximos Pasos

Después de completar todas las pruebas:

1. ✅ Leer [INTRODUCCION.md](./INTRODUCCION.md) - Entender la teoría
2. ✅ Leer [PIPELINE_EJEMPLO.md](./PIPELINE_EJEMPLO.md) - Aprender pipeline YAML
3. ✅ Leer [DESPLIEGUE.md](./DESPLIEGUE.md) - Referencia completa
4. ✅ Preparar presentación para 19 de enero

---

**¡Buena suerte con las pruebas! 🚀**
