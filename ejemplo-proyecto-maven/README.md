# 📂 Proyecto Maven de Ejemplo - JFrog

Este directorio contiene un proyecto Maven de ejemplo completo para demostrar la integración con JFrog Artifactory.

## 📋 Estructura del Proyecto

```
ejemplo-proyecto-maven/
├── README.md                    # Este archivo
├── pom.xml                      # Configuración Maven
├── .jfrog/
│   └── projects/
│       └── maven.yaml           # Configuración de JFrog CLI (auto-generado)
└── src/
    ├── main/java/
    │   └── com/ejemplo/jfrog/
    │       └── App.java         # Código principal
    └── test/java/
        └── com/ejemplo/jfrog/
            └── AppTest.java     # Tests unitarios
```

## 📄 Archivos Principales

### pom.xml
Archivo de configuración Maven que define:
- Identificadores del proyecto (groupId, artifactId, version)
- Dependencias (JUnit para tests)
- Plugins de compilación y test
- Configuración de empaquetamiento

### App.java
Aplicación de ejemplo con métodos simples:
- `greet(String)` - Saluda al usuario
- `factorial(int)` - Calcula factorial
- `isPrime(int)` - Verifica si un número es primo

### AppTest.java
Tests unitarios con JUnit que verifican:
- Comportamiento normal de métodos
- Casos excepcionales (parámetros inválidos)
- Números especiales (0, 1, números grandes)

### maven.yaml
Configuración generada por `jf mvn-config` que contiene:
- Conexión a Artifactory
- Repositorios de resolución
- Repositorios de publicación
- Configuración de build-info

## 🚀 Cómo Usar Este Proyecto

### Paso 1: Asegurar que Artifactory esté corriendo

```bash
cd ../  # Ir a tools/jfrog/
docker-compose ps
# Debería ver ambos contenedores (artifactory y postgresql) corriendo
```

### Paso 2: Configurar Maven (si no lo has hecho)

```bash
cd ejemplo-proyecto-maven

# Configurar Maven con JFrog CLI
jf mvn-config

# Responder a las preguntas:
# - Resolver dependencies: Yes
# - Server: artifactory
# - Repo for releases: libs-release
# - Repo for snapshots: libs-snapshot
# - Deploy artifacts: Yes
# - Deployer for releases: libs-release-local
# - Deployer for snapshots: libs-snapshot-local

# Verificar que se creó el archivo
ls -la .jfrog/projects/maven.yaml
```

### Paso 3: Compilar el Proyecto

```bash
# Compilar con Maven usando JFrog CLI
jf mvn clean install --build-name=mi-primera-build --build-number=1

# Esto ejecuta:
# 1. Limpieza (clean)
# 2. Descarga dependencias desde Artifactory
# 3. Compilación del código
# 4. Ejecución de tests (AppTest.java)
# 5. Empaquetamiento (crea JAR)
# 6. Publicación a Artifactory
# 7. Captura de BUILD INFO

# Esperado: BUILD SUCCESS
```

### Paso 4: Verificar Artefactos

```bash
# Ver información del build
jf rt build-info mi-primera-build 1

# Ver en Artifactory UI
# http://localhost:8081 → Browse → libs-release-local
# Deberías ver: com/ejemplo/jfrog/ejemplo-maven-app/1.0.0/

# O con curl
curl -u admin:password http://localhost:8081/artifactory/api/v2/repositories/libs-release-local/storage
```

### Paso 5: Escanear con Xray (Seguridad)

```bash
# Escanear el build
jf rt build-scan mi-primera-build 1

# Ver resultados
jf rt build-scan-result mi-primera-build 1

# En Artifactory UI: Applications → Builds → mi-primera-build
# Tab: "Xray Scan Results"
```

## 📊 Información del Build

Después de ejecutar `jf mvn`, JFrog captura automáticamente:

```json
{
  "buildName": "mi-primera-build",
  "buildNumber": "1",
  "startTime": "2026-01-12T12:30:00Z",
  "duration": "45 seconds",
  "modules": [
    {
      "id": "com.ejemplo.jfrog:ejemplo-maven-app:1.0.0",
      "artifacts": [
        {
          "name": "ejemplo-maven-app-1.0.0.jar",
          "size": "1048576 bytes",
          "sha256": "abc123..."
        }
      ],
      "dependencies": [
        {
          "id": "junit:junit:4.13.2",
          "scope": "test"
        }
      ]
    }
  ]
}
```

## 🧪 Ejecutar Tests Manualmente

```bash
# Ejecutar solo los tests (sin empaquetar)
mvn test

# Esperado: 9 tests verdes (9 tests executed)

# Ejecutar un test específico
mvn test -Dtest=AppTest#testGreetWithValidName
```

## 🔧 Personalización

### Cambiar Versión del Proyecto

Editar `pom.xml`:
```xml
<groupId>com.ejemplo.jfrog</groupId>
<artifactId>ejemplo-maven-app</artifactId>
<version>2.0.0</version>  <!-- Cambiar aquí -->
```

Luego:
```bash
jf mvn clean install --build-name=mi-build --build-number=2
```

### Agregar Nuevas Dependencias

Editar `pom.xml` en la sección `<dependencies>`:
```xml
<dependency>
    <groupId>org.apache.commons</groupId>
    <artifactId>commons-lang3</artifactId>
    <version>3.12.0</version>
</dependency>
```

Luego:
```bash
jf mvn clean install  # Descargará la nueva dependencia
```

### Agregar Nuevo Código

Crear archivos en `src/main/java/com/ejemplo/jfrog/`:
```bash
touch src/main/java/com/ejemplo/jfrog/Calculadora.java
```

Agregar tests en `src/test/java/com/ejemplo/jfrog/`:
```bash
touch src/test/java/com/ejemplo/jfrog/CalculadoraTest.java
```

## 🐛 Troubleshooting

### Error: "Cannot connect to Artifactory"

```bash
# Verificar que Artifactory está corriendo
docker-compose ps

# Si no está, levantarlo
cd ../
docker-compose up -d
sleep 120
cd ejemplo-proyecto-maven
```

### Error: "Repositories not found"

```bash
# Verificar que los repositorios existen en Artifactory
# http://localhost:8081 → Administration → Repositories

# Si no existen, ver DESPLIEGUE.md sección "Crear Repositorios"
```

### Error: "Permission denied" en .jfrog/

```bash
# Dar permisos de escritura
chmod -R 755 .jfrog/

# Recrear configuración
jf mvn-config
```

### Tests fallan localmente pero pasan en CI

```bash
# Verificar versión de Java
java -version
# Debería ser 17 o superior

# Limpiar caché
rm -rf ~/.m2/repository/com/ejemplo/

# Reintentar
jf mvn clean install
```

## 📈 Métricas del Proyecto

| Métrica | Valor |
|---------|-------|
| **Líneas de código** | ~50 (sin tests) |
| **Líneas de tests** | ~60 |
| **Cobertura de tests** | ~95% |
| **Dependencias directas** | 1 (JUnit) |
| **Tamaño JAR** | ~1 MB |
| **Tiempo de compilación** | ~15 segundos |

## 🎯 Objetivos de Este Ejemplo

Este proyecto demuestra:

✅ **Maven basic**: Estructura POM, ciclo de vida
✅ **Dependencias**: Resolución desde Artifactory
✅ **Tests**: Ejecución automática con Surefire
✅ **Build-Info**: Captura automática de metadatos
✅ **Publicación**: Despliegue a Artifactory
✅ **Seguridad**: Escaneo con Xray
✅ **JFrog CLI**: Integración con herramienta CLI

## 📚 Comandos Útiles

```bash
# Compilar sin tests
jf mvn clean package -DskipTests

# Compilar solo tests
mvn test

# Ver árbol de dependencias
mvn dependency:tree

# Ver configuración final
jf mvn help:describe -Dplugin=maven-jar-plugin

# Limpiar caché
mvn clean

# Ejecutar con verbose
mvn clean install -X
```

## 🔐 Variables de Entorno

Para CI/CD, usa variables en lugar de hardcoded passwords:

```bash
export JF_USER=admin
export JF_PASSWORD=tu_contraseña
export JF_URL=http://localhost:8081

# Luego configurar
jf c add --interactive=false
```

## 📞 Contacto y Ayuda

Si algo no funciona:

1. Verifica que Artifactory está corriendo: `docker-compose ps`
2. Verifica conectividad: `curl -u admin:password http://localhost:8081/artifactory/api/v1/system/ping`
3. Lee los logs de Artifactory: `docker-compose logs artifactory`
4. Mira el archivo DESPLIEGUE.md en la carpeta padre

---

**Última actualización**: 12 de enero de 2026

**Proyecto de ejemplo para**: Trabajo de Virtualización de Sistemas - JFrog
