#!/bin/bash

# =============================================================================
# JFROG QUICK START - Script de Inicio Rápido
# =============================================================================
# Este script automatiza el despliegue básico de JFrog Artifactory
# 
# Uso: bash quick-start.sh [opción]
# Opciones:
#   up          - Iniciar servicios
#   down        - Detener servicios
#   logs        - Ver logs
#   reset       - Detener y limpiar todo
#   verify      - Verificar que todo funciona
# =============================================================================

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funciones de utilidad
print_header() {
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC} $1"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

# Verificar requisitos previos
check_requirements() {
    print_header "Verificando Requisitos"
    
    # Verificar Docker
    if ! command -v docker &> /dev/null; then
        print_error "Docker no está instalado"
        exit 1
    fi
    print_success "Docker instalado: $(docker --version)"
    
    # Verificar Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose no está instalado"
        exit 1
    fi
    print_success "Docker Compose instalado: $(docker-compose --version)"
    
    # Verificar espacio
    AVAILABLE_SPACE=$(df . | tail -1 | awk '{print $4}')
    NEEDED_SPACE=10485760  # 10GB en KB
    if [ $AVAILABLE_SPACE -lt $NEEDED_SPACE ]; then
        print_error "Espacio insuficiente. Mínimo 10GB requerido"
        exit 1
    fi
    print_success "Espacio disponible: $(df -h . | tail -1 | awk '{print $4}')"
    
    echo ""
}

# Iniciar servicios
start_services() {
    print_header "Iniciando Servicios"
    
    if docker-compose ps | grep -q "Up"; then
        print_info "Los servicios ya están corriendo"
        return
    fi
    
    print_info "Iniciando Docker Compose..."
    docker-compose up -d
    print_success "Servicios iniciados"
    
    print_info "Esperando a que Artifactory esté listo (2-3 minutos)..."
    
    # Esperar a que Artifactory responda
    for i in {1..60}; do
        if curl -s -u admin:password http://localhost:8081/artifactory/api/v1/system/ping | grep -q "OK"; then
            print_success "Artifactory está listo"
            return
        fi
        echo -ne "."
        sleep 2
    done
    
    print_error "Timeout esperando a Artifactory"
    exit 1
}

# Detener servicios
stop_services() {
    print_header "Deteniendo Servicios"
    
    docker-compose down
    print_success "Servicios detenidos"
}

# Ver logs
show_logs() {
    print_header "Logs de Artifactory"
    docker-compose logs -f artifactory
}

# Reset completo
reset_services() {
    print_header "⚠️  RESET COMPLETO"
    echo -e "${RED}Esto eliminará todos los datos. ¿Estás seguro? (y/N)${NC}"
    read -r response
    
    if [ "$response" != "y" ] && [ "$response" != "Y" ]; then
        print_info "Cancelado"
        return
    fi
    
    print_info "Eliminando contenedores y volúmenes..."
    docker-compose down -v
    print_success "Reset completado"
}

# Verificar sistema
verify_system() {
    print_header "Verificando Sistema"
    
    echo -e "${YELLOW}Verificando Docker...${NC}"
    if docker --version &> /dev/null; then
        print_success "Docker OK"
    else
        print_error "Docker NO OK"
        return 1
    fi
    
    echo ""
    echo -e "${YELLOW}Verificando Docker Compose...${NC}"
    if docker-compose --version &> /dev/null; then
        print_success "Docker Compose OK"
    else
        print_error "Docker Compose NO OK"
        return 1
    fi
    
    echo ""
    echo -e "${YELLOW}Verificando contenedores...${NC}"
    docker-compose ps
    
    echo ""
    echo -e "${YELLOW}Verificando conectividad Artifactory...${NC}"
    if curl -s -u admin:password http://localhost:8081/artifactory/api/v1/system/ping | grep -q "OK"; then
        print_success "Artifactory responde correctamente"
    else
        print_error "Artifactory no responde"
        return 1
    fi
    
    echo ""
    echo -e "${YELLOW}Verificando acceso web...${NC}"
    print_info "Abre en navegador: http://localhost:8081"
    print_info "Credenciales: admin / password"
    
    print_success "TODAS LAS VERIFICACIONES EXITOSAS"
}

# Mostrar estado
show_status() {
    print_header "Estado del Sistema"
    
    echo -e "${YELLOW}Contenedores:${NC}"
    docker-compose ps
    
    echo ""
    echo -e "${YELLOW}URLs de acceso:${NC}"
    echo "  Artifactory Web UI: http://localhost:8081"
    echo "  PostgreSQL: localhost:5432"
    
    echo ""
    echo -e "${YELLOW}Credenciales:${NC}"
    echo "  Usuario: admin"
    echo "  Contraseña: password"
    
    echo ""
    echo -e "${YELLOW}Comandos útiles:${NC}"
    echo "  Ver logs: docker-compose logs -f artifactory"
    echo "  Detener: docker-compose down"
    echo "  Reiniciar: docker-compose restart"
}

# Main
main() {
    check_requirements
    
    case "${1:-up}" in
        up)
            start_services
            show_status
            ;;
        down)
            stop_services
            ;;
        logs)
            show_logs
            ;;
        reset)
            reset_services
            ;;
        verify)
            verify_system
            ;;
        status)
            show_status
            ;;
        *)
            print_header "JFrog Quick Start"
            echo ""
            echo "Uso: $0 [opción]"
            echo ""
            echo "Opciones disponibles:"
            echo "  up       - Iniciar servicios (default)"
            echo "  down     - Detener servicios"
            echo "  logs     - Ver logs de Artifactory"
            echo "  status   - Ver estado del sistema"
            echo "  verify   - Verificar que todo funciona"
            echo "  reset    - Detener y eliminar todo (CUIDADO)"
            echo ""
            echo "Ejemplos:"
            echo "  $0 up         # Iniciar"
            echo "  $0 logs       # Ver logs"
            echo "  $0 verify     # Verificar"
            ;;
    esac
}

# Ejecutar main
main "$@"
