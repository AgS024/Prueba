# Dockerfile para JFrog Artifactory Personalizado
# Este archivo extiende la imagen oficial de JFrog Artifactory OSS con configuraciones personalizadas

FROM releases-docker.jfrog.io/jfrog/artifactory-oss:latest

# ============================================
# Metadata del Contenedor
# ============================================

LABEL maintainer="Antonio González de los Santos"
LABEL description="JFrog Artifactory personalizado para CI/CD Maven"
LABEL version="1.0"

# ============================================
# Variables de Entorno
# ============================================

# Directorio base de Artifactory
ENV ARTIFACTORY_HOME=/opt/jfrog/artifactory

# Configuración de JVM
# Estos valores pueden ser sobrescritos en docker-compose.yml
ENV JAVA_OPTS="-Xms512m -Xmx2g"

# Usuario para ejecutar Artifactory
ENV ARTIFACTORY_USER=artifactory
ENV ARTIFACTORY_UID=1030

# ============================================
# Configuración de Sistema
# ============================================

# Cambiar a usuario root para hacer cambios
USER root

# Actualizar e instalar herramientas útiles
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    git \
    openssh-client \
    && rm -rf /var/lib/apt/lists/*

# Crear directorios necesarios con permisos correctos
RUN mkdir -p ${ARTIFACTORY_HOME}/var/etc && \
    mkdir -p ${ARTIFACTORY_HOME}/data && \
    chown -R ${ARTIFACTORY_USER}:${ARTIFACTORY_USER} ${ARTIFACTORY_HOME}

# ============================================
# Configuración de Artifactory (opcional)
# ============================================

# Si tienes archivos de configuración personalizados, 
# descomenta estas líneas y coloca tus archivos en el build context

# Copiar archivo de configuración personalizado (opcional)
# COPY system.yaml ${ARTIFACTORY_HOME}/var/etc/system.yaml
# RUN chown ${ARTIFACTORY_USER}:${ARTIFACTORY_USER} ${ARTIFACTORY_HOME}/var/etc/system.yaml

# Copiar archivo de licencia (opcional, para versión Enterprise)
# COPY artifactory.lic ${ARTIFACTORY_HOME}/var/etc/artifactory.lic
# RUN chown ${ARTIFACTORY_USER}:${ARTIFACTORY_USER} ${ARTIFACTORY_HOME}/var/etc/artifactory.lic

# ============================================
# Puertos Expuestos
# ============================================

# Puerto 8081: Interfaz Web de Artifactory
EXPOSE 8081

# Puerto 8082: API y Router de Artifactory
EXPOSE 8082

# ============================================
# Health Check
# ============================================

# Verificar que Artifactory esté listo
# Este health check se ejecuta cada 30 segundos
HEALTHCHECK --interval=30s \
            --timeout=10s \
            --retries=3 \
            --start-period=60s \
    CMD curl -f -u admin:password http://localhost:8082/artifactory/api/v1/system/ping \
        || exit 1

# ============================================
# Usuario de Ejecución
# ============================================

# Cambiar al usuario artifactory para seguridad
USER ${ARTIFACTORY_USER}

# ============================================
# Punto de Entrada
# ============================================

# Usar el entrypoint del contenedor base
# No necesitamos sobrescribirlo, la imagen base ya lo define

# ============================================
# Volúmenes
# ============================================

# Aunque se define en docker-compose.yml, es bueno documentarlo aquí
# VOLUME ["${ARTIFACTORY_HOME}"]

# ============================================
# NOTAS DE CONFIGURACIÓN
# ============================================

# 1. PERSONALIZACIÓN:
#    Este Dockerfile puede ser personalizado con:
#    - system.yaml para configuración de Artifactory
#    - Licencias Enterprise
#    - Plugins personalizados
#    - Scripts de inicialización

# 2. CONSTRUCCIÓN:
#    docker build -t mi-artifactory:latest .

# 3. EJECUCIÓN:
#    docker run -d \
#      -p 8081:8081 \
#      -p 8082:8082 \
#      -e JAVA_OPTS="-Xms512m -Xmx2g" \
#      -v artifactory-data:/opt/jfrog/artifactory \
#      mi-artifactory:latest

# 4. VARIABLES DE ENTORNO ÚTILES:
#    JF_SHARED_DATABASE_TYPE=postgresql
#    JF_SHARED_DATABASE_URL=jdbc:postgresql://postgres:5432/artifactorydb
#    JF_SHARED_DATABASE_USERNAME=artifactory
#    JF_SHARED_DATABASE_PASSWORD=password

# 5. SALUD DEL CONTENEDOR:
#    docker exec <container> curl -u admin:password http://localhost:8082/artifactory/api/v1/system/ping
