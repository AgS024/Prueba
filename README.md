# JFrog: Plataforma DevOps End-to-End para CI/CD

**Alumno:** Antonio González de los Santos  
**Asignatura:** Virtualización de Sistemas  
**Trabajo de Grupo:** Herramientas DevOps  
**Fecha:** Enero 2026

---

## 📚 Índice de Contenidos

Este trabajo presenta un análisis exhaustivo de **JFrog** como herramienta de DevOps, CI/CD e Infraestructura como Código (IaC). A continuación encontrarás todos los documentos y recursos del proyecto:

### 1. [INTRODUCCION.md](./INTRODUCCION.md) - Teoría y Conceptos
- Introducción a JFrog y su arquitectura
- Componentes principales: Artifactory, Pipelines, Xray, Distribution
- Capacidades DevOps y CI/CD
- Comparación con Jenkins, GitLab CI y otras herramientas

### 2. [PIPELINE_EJEMPLO.md](./PIPELINE_EJEMPLO.md) - Pipeline CI/CD Práctico
- Estructura completa del pipeline Maven
- Explicación línea por línea del YAML
- Mejores prácticas y patrones
- Casos de uso reales

### 3. [DESPLIEGUE.md](./DESPLIEGUE.md) - Guía de Instalación
- Despliegue con Docker Compose
- Configuración de repositorios Maven
- Integración con JFrog CLI
- Paso a paso para hacer pruebas

### 4. [Archivos Técnicos](##-archivos-técnicos)
- `pipelines.yml` - Definición del pipeline
- `values.yml` - Configuración de variables
- `docker-compose.yml` - Despliegue dockerizado
- `Dockerfile` - Imagen personalizada
- `ejemplo-proyecto-maven/` - Proyecto de prueba

---

## 🚀 Inicio Rápido

Si quieres probar JFrog de inmediato, sigue estos pasos:

### Paso 1: Requisitos Previos
```bash
# Verificar Docker y Docker Compose instalados
docker --version
docker-compose --version

# Requisitos mínimos:
# - Docker 20.10+
# - Docker Compose 2.0+
# - 4GB RAM disponibles
# - 10GB espacio en disco
```

### Paso 2: Desplegar Artifactory
```bash
# Clonar el repositorio y navegar a la carpeta del trabajo
cd tools/jfrog

# Iniciar los servicios (PostgreSQL + Artifactory)
docker-compose up -d

# Esperar 1-2 minutos a que Artifactory esté listo
docker-compose logs -f artifactory

# Cuando veas "INFO" y servicios corriendo, está listo
```

### Paso 3: Acceder a Artifactory
```
Abrir navegador: http://localhost:8081
Credenciales por defecto: admin / password
```

### Paso 4: Crear Repositorios Maven
Ver sección "Configuración de Repositorios" en [DESPLIEGUE.md](./DESPLIEGUE.md)

### Paso 5: Ejecutar el Pipeline de Prueba
Ver sección "Prueba del Pipeline" en [DESPLIEGUE.md](./DESPLIEGUE.md)

---

## 📖 Estructura de Archivos

```
tools/jfrog/
├── README.md                          # Este archivo
├── INTRODUCCION.md                    # Teoría y conceptos
├── PIPELINE_EJEMPLO.md                # Explicación del pipeline
├── DESPLIEGUE.md                      # Guía de instalación
├── pipelines.yml                      # Pipeline CI/CD en YAML
├── values.yml                         # Variables de configuración
├── docker-compose.yml                 # Despliegue Docker
├── Dockerfile                         # Dockerfile personalizado
└── ejemplo-proyecto-maven/            # Proyecto Maven de prueba
    ├── pom.xml                        # Configuración Maven
    ├── src/
    │   ├── main/java/
    │   │   └── com/ejemplo/
    │   │       └── App.java           # Aplicación simple
    │   └── test/java/
    │       └── com/ejemplo/
    │           └── AppTest.java       # Tests unitarios
    └── .jfrog/
        └── projects/
            └── maven.yaml             # Config integración Maven
```

---

## 🎯 Propósito del Trabajo

Este proyecto demuestra cómo JFrog proporciona una solución integral para implementar prácticas DevOps modernas:

### 1. **Gestión de Artefactos**
- Repositorio centralizado para binarios Maven
- Proxy cacheado de dependencias externas
- Control de versiones y acceso

### 2. **Automatización CI/CD**
- Pipelines declarativos en YAML
- Integración nativa con Maven
- Orquestación de múltiples etapas

### 3. **Seguridad**
- Escaneo de vulnerabilidades con Xray
- Detección de problemas de licencias
- Análisis de composición de software

### 4. **Infraestructura como Código**
- Despliegue automatizado con Docker
- Configuración reproducible
- Ambientes consistentes

---

## 📊 Comparativa de Herramientas

| Característica | JFrog | Jenkins | GitLab CI | Azure Pipelines |
|----------------|-------|---------|-----------|-----------------|
| **Gestión Artefactos** | ⭐⭐⭐⭐⭐ | ⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Tipos de Paquetes** | 30+ | 5+ | 11+ | 10+ |
| **Seguridad Integrada** | ⭐⭐⭐⭐⭐ | ⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Curva Aprendizaje** | ⭐⭐⭐ | ⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| **Escalabilidad** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐⭐ |
| **Precio** | $ | Gratis | $ | $$ |

---

## 🔑 Conceptos Clave

### Artifactory
Repositorio universal que almacena, gestiona y distribuye binarios de software. Soporta Maven, Docker, npm, Python, y muchos más.

### JFrog Pipelines
Solución nativa de CI/CD con pasos predefinidos para Maven, Docker, npm, etc. Integración automática con Artifactory y Xray.

### Xray
Escaneo de seguridad que detecta vulnerabilidades, problemas de licencias y analiza composición de software. Se ejecuta automáticamente en el pipeline.

### Build-Info
Metadatos completos de cada compilación: artefactos producidos, dependencias utilizadas, variables de entorno, etc. Permite trazabilidad total.

### Repositorios Maven
- **Local**: Almacena artefactos construidos internamente
- **Remoto**: Proxy cacheado de Maven Central u otros repositorios
- **Virtual**: Agrupa múltiples repositorios en un solo punto de acceso

---

## 🧪 Pruebas Disponibles

### Prueba 1: Despliegue Básico
Verificar que Artifactory se levanta correctamente con Docker Compose.
**Duración:** 2-3 minutos
**Ubicación:** [DESPLIEGUE.md](./DESPLIEGUE.md#prueba-1-despliegue-básico)

### Prueba 2: Configuración Maven
Crear repositorios y configurar Maven en Artifactory.
**Duración:** 5-10 minutos
**Ubicación:** [DESPLIEGUE.md](./DESPLIEGUE.md#prueba-2-configuración-de-repositorios)

### Prueba 3: Build con JFrog CLI
Ejecutar un build Maven con integración de JFrog CLI.
**Duración:** 5-15 minutos
**Ubicación:** [DESPLIEGUE.md](./DESPLIEGUE.md#prueba-3-ejecutar-build-con-jfrog-cli)

### Prueba 4: Pipeline Completo
Ejecutar el pipeline CI/CD complete en JFrog Pipelines.
**Duración:** 10-20 minutos
**Ubicación:** [DESPLIEGUE.md](./DESPLIEGUE.md#prueba-4-pipeline-completo)

---

## 💡 Puntos Clave para la Presentación

1. **Diferenciador de JFrog**: Gestión universal de artefactos (30+ tipos) vs herramientas genéricas
2. **Ventaja para Maven**: Integración nativa, proxy de dependencias, build-info automático
3. **Seguridad Built-in**: Xray se ejecuta automáticamente sin configuración compleja
4. **Trazabilidad**: Build-info proporciona visibilidad completa de la cadena de suministro
5. **Escalabilidad**: Soporta desde proyectos pequeños hasta empresas Fortune 500

---

## 📝 Referencias y Documentación

- [Documentación oficial de JFrog](https://jfrog.com/help/)
- [JFrog Pipelines Documentation](https://jfrog.com/help/r/jfrog-pipelines-documentation)
- [Maven Integration Guide](https://jfrog.com/help/r/jfrog-applications-and-cli-documentation/managing-maven-with-jfrog-cli)
- [Docker Installation](https://jfrog.com/help/r/jfrog-installation-setup-documentation/install-artifactory-using-docker)

---

## ✅ Lista de Control para la Entrega

- [ ] Todos los archivos están en la carpeta `tools/jfrog/`
- [ ] README.md está en la raíz de la carpeta jfrog
- [ ] INTRODUCCION.md tiene contenido teórico completo
- [ ] PIPELINE_EJEMPLO.md explica el pipeline línea por línea
- [ ] DESPLIEGUE.md tiene instrucciones paso a paso
- [ ] pipelines.yml es válido y comentado
- [ ] values.yml contiene todas las variables necesarias
- [ ] docker-compose.yml despliega correctamente
- [ ] ejemplo-proyecto-maven/ tiene estructura correcta
- [ ] Todos los archivos están en formato Markdown o YAML válido
- [ ] PR final preparado para entrega

---

## 🎤 Presentación (19 de enero)

**Tiempo:** 10 minutos  
**Estructura sugerida:**
1. Introducción a JFrog (2 min)
2. Componentes principales (2 min)
3. Demo del pipeline Maven (3 min)
4. Ventajas vs alternativas (2 min)
5. Preguntas (1 min)

---

## 📧 Contacto

**Alumno:** Antonio González de los Santos  
**Correo:** (proporcionar si es necesario)  
**GitHub:** (proporcionar si es necesario)

---

*Última actualización: 12 de enero de 2026*
