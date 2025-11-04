FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive

# Install all dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    apache2 \
    php \
    php-mysql \
    php-cli \
    libapache2-mod-php \
    mysql-server \
    supervisor \
    sudo \
    findutils \
    binutils \
    bsdmainutils \
    less \
    vim-tiny \
    nano \
    coreutils \
    iputils-ping \
    net-tools \
    procps \
    ca-certificates \
    python3 \
    python3-pip \
    python3-venv \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Add non-root user
RUN useradd -m -s /bin/bash haxorman && \
    echo "haxorman:guest" | chpasswd && \
    passwd -l root || true

# Copy website files
COPY src/ /var/www/html/
RUN rm -f /var/www/html/index.html

# Set permissions
RUN chown -R www-data:www-data /var/www/html && \
    chmod -R 755 /var/www/html

# Apache configuration
RUN printf '%s\n' '<IfModule mod_dir.c>' '    DirectoryIndex index.php index.html' '</IfModule>' \
    > /etc/apache2/mods-enabled/dir.conf && \
    printf '%s\n' '<Directory /var/www/html/>' '    Options -Indexes +FollowSymLinks' '    AllowOverride All' '    Require all granted' '</Directory>' \
    > /etc/apache2/conf-available/webapp.conf && \
    a2enconf webapp && a2enmod rewrite

# Copy initial SQL
COPY src/init.sql /docker-entrypoint-initdb.d/init.sql

# Copy MySQL config
COPY mysql-custom.cnf /etc/mysql/conf.d/custom.cnf

# Backup script

COPY backup/ /usr/local/bin/

RUN chmod 0755 /usr/local/bin/backup.sh && chown root:root /usr/local/bin/backup.sh

RUN echo "haxorman ALL=(root) NOPASSWD: /usr/local/bin/backup.sh" > /etc/sudoers.d/haxorman-backup && \
    chmod 440 /etc/sudoers.d/haxorman-backup


# Supervisor configuration
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# Start script
COPY docker-start.sh /usr/local/bin/docker-start.sh
RUN chmod +x /usr/local/bin/docker-start.sh && mkdir -p /var/log/supervisor

EXPOSE 80
ENTRYPOINT ["/usr/local/bin/docker-start.sh"]
