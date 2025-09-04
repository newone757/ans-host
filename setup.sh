#!/bin/bash

# Multi-Platform Website Hosting Setup Script
# Creates 3 different hosting solutions with distinct signatures

set -e

echo "=============================================="
echo "Multi-Platform Website Hosting Setup Script"
echo "=============================================="

# Create directory structure
create_directory_structure() {
    echo "Creating directory structure..."
    mkdir -p group_vars/all
    mkdir -p host_vars
    mkdir -p roles
    mkdir -p docker/nginx/html
    mkdir -p docker/apache/html
    mkdir -p docker/caddy/html
    mkdir -p docker/configs/nginx
    mkdir -p docker/configs/apache
    mkdir -p docker/configs/caddy
    echo "✓ Directory structure created"
}

# Create sample HTML files
create_sample_sites() {
    echo "Creating sample websites..."
    
    # Nginx site
    cat > docker/nginx/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Nginx Platform - Site A</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 800px; margin: 50px auto; padding: 20px; }
        .header { background: #006400; color: white; padding: 20px; border-radius: 8px; }
        .content { margin: 20px 0; line-height: 1.6; }
        .server-info { background: #f0f8f0; padding: 15px; border-left: 4px solid #006400; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Welcome to Site A</h1>
        <p>Powered by High-Performance Web Server</p>
    </div>
    <div class="content">
        <h2>About This Platform</h2>
        <p>This website is running on a modern, high-performance web server optimized for speed and efficiency.</p>
        <div class="server-info">
            <strong>Platform Features:</strong><br>
            • Lightning-fast static content delivery<br>
            • Advanced caching mechanisms<br>
            • Optimized for high concurrent connections<br>
            • Built-in security features
        </div>
        <p>Replace this file at <code>/docker/nginx/html/index.html</code> to deploy your own content.</p>
    </div>
</body>
</html>
EOF

    # Apache site
    cat > docker/apache/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Apache Platform - Site B</title>
    <style>
        body { font-family: Georgia, serif; max-width: 800px; margin: 50px auto; padding: 20px; }
        .header { background: #DC143C; color: white; padding: 20px; border-radius: 8px; }
        .content { margin: 20px 0; line-height: 1.6; }
        .server-info { background: #fff0f0; padding: 15px; border-left: 4px solid #DC143C; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Welcome to Site B</h1>
        <p>Enterprise Web Server Solution</p>
    </div>
    <div class="content">
        <h2>Enterprise Platform</h2>
        <p>This website runs on a proven, enterprise-grade web server trusted by organizations worldwide.</p>
        <div class="server-info">
            <strong>Platform Capabilities:</strong><br>
            • Robust module system<br>
            • Advanced authentication options<br>
            • Flexible configuration<br>
            • Battle-tested stability
        </div>
        <p>Replace this file at <code>/docker/apache/html/index.html</code> to deploy your own content.</p>
    </div>
</body>
</html>
EOF

    # Caddy site
    cat > docker/caddy/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Modern Platform - Site C</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; max-width: 800px; margin: 50px auto; padding: 20px; }
        .header { background: linear-gradient(45deg, #667eea 0%, #764ba2 100%); color: white; padding: 20px; border-radius: 8px; }
        .content { margin: 20px 0; line-height: 1.6; }
        .server-info { background: #f8f9ff; padding: 15px; border-left: 4px solid #667eea; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="header">
        <h1>Welcome to Site C</h1>
        <p>Next-Generation Web Platform</p>
    </div>
    <div class="content">
        <h2>Modern Web Server</h2>
        <p>This website is powered by a modern, cloud-native web server designed for the future of web hosting.</p>
        <div class="server-info">
            <strong>Modern Features:</strong><br>
            • Automatic HTTPS with Let's Encrypt<br>
            • HTTP/2 and HTTP/3 support<br>
            • Zero-configuration deployment<br>
            • Cloud-native architecture
        </div>
        <p>Replace this file at <code>/docker/caddy/html/index.html</code> to deploy your own content.</p>
    </div>
</body>
</html>
EOF

    echo "✓ Sample websites created"
}

# Check prerequisites
check_prerequisites() {
    echo "Checking prerequisites..."
    
    if ! command -v ansible &> /dev/null; then
        echo "❌ Ansible is not installed. Please install it first."
        exit 1
    fi
    
    echo "✓ Prerequisites met"
}

# Generate deployment files
generate_configs() {
    echo "Generating configuration files..."
    
    # Create Docker Compose file
    cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  nginx-site:
    image: nginx:alpine
    container_name: nginx-site
    restart: unless-stopped
    ports:
      - "8080:80"
    volumes:
      - ./docker/nginx/html:/usr/share/nginx/html:ro
      - ./docker/configs/nginx/nginx.conf:/etc/nginx/nginx.conf:ro
    environment:
      - NGINX_HOST=localhost
    labels:
      - "traefik.enable=false"
    networks:
      - hosting-network
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost/"]
      interval: 30s
      timeout: 10s
      retries: 3

  apache-site:
    image: httpd:alpine
    container_name: apache-site
    restart: unless-stopped
    ports:
      - "8081:80"
    volumes:
      - ./docker/apache/html:/usr/local/apache2/htdocs:ro
      - ./docker/configs/apache/httpd.conf:/usr/local/apache2/conf/httpd.conf:ro
    networks:
      - hosting-network
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost/"]
      interval: 30s
      timeout: 10s
      retries: 3

  caddy-site:
    image: caddy:alpine
    container_name: caddy-site
    restart: unless-stopped
    ports:
      - "8082:80"
    volumes:
      - ./docker/caddy/html:/usr/share/caddy:ro
      - ./docker/configs/caddy/Caddyfile:/etc/caddy/Caddyfile:ro
    networks:
      - hosting-network
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost/"]
      interval: 30s
      timeout: 10s
      retries: 3

networks:
  hosting-network:
    driver: bridge
    name: hosting-network
EOF

    echo "✓ Docker Compose configuration created"
}

# Main menu
main_menu() {
    echo ""
    echo "What would you like to do?"
    echo "1) Initial setup (create directories, configs, sample sites)"
    echo "2) Edit vault file (server credentials)"
    echo "3) Edit inventory file (server IPs)"
    echo "4) Deploy hosting environment to servers"
    echo "5) Test local Docker setup"
    echo "6) Show site deployment instructions"
    echo "7) Check server status"
    echo "8) Exit"
    
    read -p "Enter your choice (1-8): " choice
    
    case $choice in
        1)
            check_prerequisites
            create_directory_structure
            create_sample_sites
            generate_configs
            echo ""
            echo "✓ Initial setup complete!"
            echo ""
            echo "Generated files:"
            echo "- docker-compose.yml (local testing)"
            echo "- docker/*/html/ (website content directories)"
            echo "- hosting-deploy.yml (Ansible playbook)"
            echo ""
            echo "Next steps:"
            echo "1. Edit inventory.ini with your server IPs"
            echo "2. Edit vault file with server credentials"
            echo "3. Deploy to servers with option 4"
            main_menu
            ;;
        2)
            if [ ! -f "group_vars/all/vault.yml" ]; then
                echo "Creating encrypted vault file..."
                EDITOR=nano ansible-vault create group_vars/all/vault.yml
            else
                EDITOR=nano ansible-vault edit group_vars/all/vault.yml
            fi
            main_menu
            ;;
        3)
            ${EDITOR:-nano} inventory.ini
            main_menu
            ;;
        4)
            if [ ! -f "hosting-deploy.yml" ]; then
                echo "❌ hosting-deploy.yml not found. Run initial setup first."
                main_menu
                return
            fi
            echo "Deploying hosting environment..."
            ansible-playbook -i inventory.ini hosting-deploy.yml --ask-vault-pass
            main_menu
            ;;
        5)
            if [ ! -f "docker-compose.yml" ]; then
                echo "❌ docker-compose.yml not found. Run initial setup first."
                main_menu
                return
            fi
            echo "Testing local Docker setup..."
            docker-compose up -d
            echo ""
            echo "Local sites are running at:"
            echo "- Site A (Nginx): http://localhost:8080"
            echo "- Site B (Apache): http://localhost:8081" 
            echo "- Site C (Caddy): http://localhost:8082"
            echo ""
            echo "Note: Local testing uses direct ports."
            echo "Production deployment uses reverse proxy with HTTPS."
            echo ""
            echo "Stop with: docker-compose down"
            main_menu
            ;;
        6)
            echo ""
            echo "Site Deployment Instructions:"
            echo "============================="
            echo ""
            echo "To deploy new websites, replace the HTML files in:"
            echo "- Site A (Nginx): ./docker/nginx/html/"
            echo "- Site B (Apache): ./docker/apache/html/"
            echo "- Site C (Caddy): ./docker/caddy/html/"
            echo ""
            echo "For local testing:"
            echo "1. Replace the index.html file(s)"
            echo "2. Run: docker-compose restart"
            echo ""
            echo "For server deployment:"
            echo "1. Replace the index.html file(s)"
            echo "2. Run: ansible-playbook -i inventory.ini hosting-deploy.yml --ask-vault-pass"
            echo ""
            echo "Each platform will show different server signatures in HTTP headers."
            main_menu
            ;;
        7)
            if [ ! -f "inventory.ini" ]; then
                echo "❌ inventory.ini not found. Run initial setup first."
            else
                echo "Checking server status..."
                ansible all -i inventory.ini -m ping --ask-vault-pass
            fi
            main_menu
            ;;
        8)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo "Invalid choice"
            main_menu
            ;;
    esac
}

# Start the script
echo ""
check_prerequisites
main_menu
