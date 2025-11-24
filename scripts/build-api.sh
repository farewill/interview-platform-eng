#!/bin/bash

# build-and-deploy-docker.sh
# 
# Description: Builds the hello-world-api Docker image with version management.
#              This script handles:
#              - Semantic versioning (patch, minor, major)
#              - Package.json version update
#              - Docker image build
#              - Docker image tagging with version
#
# Usage:
#   ./scripts/build-and-deploy-docker.sh [--force]
#
# Options:
#   --force    Rebuild without changing the package.json version
#
# Prerequisites:
#   - Docker installed and running
#   - Node.js and npm installed (for version bumping)

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
API_DIR="${REPO_ROOT}/projects/hello-world-api"
PACKAGE_JSON="${API_DIR}/package.json"

# Docker configuration
DOCKER_IMAGE_NAME="hello-world-api"

# Helper functions
log_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

log_success() {
    echo -e "${GREEN}✓${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

log_error() {
    echo -e "${RED}✗${NC} $1" >&2
}

# Check prerequisites
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    local missing_tools=()
    
    if ! command -v docker &> /dev/null; then
        missing_tools+=("docker")
    fi
    
    if ! command -v node &> /dev/null; then
        missing_tools+=("node")
    fi
    
    if ! command -v npm &> /dev/null; then
        missing_tools+=("npm")
    fi
    
    if [ ${#missing_tools[@]} -ne 0 ]; then
        log_error "Missing required tools: ${missing_tools[*]}"
        log_error "Please install the missing tools and try again."
        exit 1
    fi
    
    # Check if Docker daemon is running
    if ! docker info > /dev/null 2>&1; then
        log_error "Docker daemon is not running"
        log_error "Please start Docker and try again"
        exit 1
    fi
    
    # Check if package.json exists
    if [ ! -f "${PACKAGE_JSON}" ]; then
        log_error "package.json not found at ${PACKAGE_JSON}"
        exit 1
    fi
    
    # Check if Dockerfile exists
    if [ ! -f "${API_DIR}/Dockerfile" ]; then
        log_error "Dockerfile not found in ${API_DIR}"
        exit 1
    fi
    
    log_success "All prerequisites are met"
}

# Get current version from package.json
get_current_version() {
    if [ ! -f "${PACKAGE_JSON}" ]; then
        log_error "package.json not found"
        exit 1
    fi
    
    # Extract version using node
    node -p "require('${PACKAGE_JSON}').version"
}

# Bump version based on type (patch, minor, major)
# Uses direct JSON manipulation to avoid npm workspace resolution issues
# Outputs only the new version to stdout, all logs go to stderr
bump_version() {
    local version_type="$1"
    local current_version
    current_version=$(get_current_version)
    
    log_info "Current version: ${current_version}" >&2
    log_info "Bumping ${version_type} version in ${PACKAGE_JSON}..." >&2
    
    if [ ! -f "${PACKAGE_JSON}" ]; then
        log_error "package.json not found at ${PACKAGE_JSON}" >&2
        exit 1
    fi
    
    # Parse current version into parts
    local major minor patch
    IFS='.' read -r major minor patch <<< "${current_version}"
    
    # Remove any pre-release or build metadata
    patch="${patch%%-*}"
    patch="${patch%%+*}"
    
    # Bump version based on type
    case "${version_type}" in
        patch)
            patch=$((patch + 1))
            ;;
        minor)
            minor=$((minor + 1))
            patch=0
            ;;
        major)
            major=$((major + 1))
            minor=0
            patch=0
            ;;
        *)
            log_error "Invalid version type: ${version_type}" >&2
            log_error "Must be one of: patch, minor, major" >&2
            exit 1
            ;;
    esac
    
    local new_version="${major}.${minor}.${patch}"
    
    # Update package.json using node to avoid workspace resolution issues
    # Suppress stdout, allow stderr (errors) to pass through
    node <<EOF >/dev/null
const fs = require('fs');
const path = require('path');

const packageJsonPath = '${PACKAGE_JSON}';
const packageJson = JSON.parse(fs.readFileSync(packageJsonPath, 'utf8'));

packageJson.version = '${new_version}';

fs.writeFileSync(
    packageJsonPath,
    JSON.stringify(packageJson, null, 2) + '\n',
    'utf8'
);
EOF
    
    if [ $? -ne 0 ]; then
        log_error "Failed to update package.json" >&2
        exit 1
    fi
    
    # Verify the update
    local verified_version
    verified_version=$(get_current_version)
    
    if [ "${verified_version}" != "${new_version}" ]; then
        log_error "Version update verification failed. Expected ${new_version}, got ${verified_version}" >&2
        exit 1
    fi
    
    log_success "Version updated in package.json: ${current_version} -> ${new_version}" >&2
    
    # Only output the version number to stdout (for command substitution)
    echo "${new_version}"
}

# Prompt user for version type
# Sets the result in the variable name passed as argument
prompt_version_type() {
    local result_var="$1"
    local choice
    
    echo ""
    log_info "Select version bump type:"
    echo "  1) patch  - Bug fixes and minor changes (1.0.0 -> 1.0.1)"
    echo "  2) minor  - New features, backwards compatible (1.0.0 -> 1.1.0)"
    echo "  3) major  - Breaking changes (1.0.0 -> 2.0.0)"
    echo ""
    
    while true; do
        printf "Enter choice [1-3]: "
        read -r choice
        case "${choice}" in
            1)
                eval "${result_var}='patch'"
                return 0
                ;;
            2)
                eval "${result_var}='minor'"
                return 0
                ;;
            3)
                eval "${result_var}='major'"
                return 0
                ;;
            *)
                log_warning "Invalid choice. Please enter 1, 2, or 3."
                ;;
        esac
    done
}

# Build Docker image
build_docker_image() {
    local version="$1"
    local image_tag="${DOCKER_IMAGE_NAME}:${version}"
    
    log_info "Building Docker image: ${image_tag}"
    
    cd "${API_DIR}"
    
    # Build with detailed error output
    if docker build -t "${image_tag}" . 2>&1 | tee /tmp/docker-build.log; then
        log_success "Docker image built successfully: ${image_tag}"
        rm -f /tmp/docker-build.log
        
        # Also tag as latest
        docker tag "${image_tag}" "${DOCKER_IMAGE_NAME}:latest"
        log_success "Image also tagged as: ${DOCKER_IMAGE_NAME}:latest"
    else
        log_error "Docker image build failed"
        log_error ""
        log_error "Build error details:"
        tail -20 /tmp/docker-build.log | while IFS= read -r line; do
            log_error "  $line"
        done
        log_error ""
        log_error "Troubleshooting steps:"
        log_error "  1. Check Dockerfile syntax"
        log_error "  2. Verify all dependencies are available"
        log_error "  3. Check disk space: df -h"
        log_error "  4. Review full build log: cat /tmp/docker-build.log"
        rm -f /tmp/docker-build.log
        exit 1
    fi
}

# Display summary
display_summary() {
    local version="$1"
    local image_tag="${DOCKER_IMAGE_NAME}:${version}"
    
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    log_success "Build completed successfully!"
    echo ""
    log_info "Version: ${version}"
    log_info "Docker Image: ${image_tag}"
    log_info "Docker Image (latest): ${DOCKER_IMAGE_NAME}:latest"
    echo ""
    log_info "To push to a registry:"
    echo "  docker tag ${image_tag} <registry>/${image_tag}"
    echo "  docker push <registry>/${image_tag}"
    echo ""
    log_info "To run the container:"
    echo "  docker run -d --name ${DOCKER_IMAGE_NAME} -p 3000:3000 ${image_tag}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

# Parse command-line arguments
parse_arguments() {
    FORCE_REBUILD=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --force)
                FORCE_REBUILD=true
                shift
                ;;
            -h|--help)
                echo "Usage: $0 [--force]"
                echo ""
                echo "Options:"
                echo "  --force    Rebuild without changing the package.json version"
                echo "  -h, --help Show this help message"
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                log_error "Use --help for usage information"
                exit 1
                ;;
        esac
    done
}

# Main workflow
main() {
    echo ""
    log_info "Starting build workflow..."
    echo ""
    
    # Parse command-line arguments
    parse_arguments "$@"
    
    check_prerequisites
    
    local new_version
    
    if [ "${FORCE_REBUILD}" = true ]; then
        log_info "Force flag detected - skipping version bump"
        new_version=$(get_current_version)
        log_info "Using current version: ${new_version}"
    else
        # Prompt for version type
        local version_type
        prompt_version_type version_type
        
        # Bump version
        new_version=$(bump_version "${version_type}")
    fi
    
    # Build Docker image
    build_docker_image "${new_version}"
    
    # Display summary
    display_summary "${new_version}"
}

# Run main function
main "$@"

