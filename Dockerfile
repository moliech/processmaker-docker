FROM debian:11-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=America/Bogota

# Install dependencies, Apache, PHP 7.4 and extensions
RUN apt-get update && apt-get install -y \
    apache2 \
    libapache2-mod-php \
    php7.4 \
    php7.4-cli \
    php7.4-fpm \
    php7.4-mysql \
    php7.4-xml \
    php7.4-gd \
    php7.4-mbstring \
    php7.4-soap \
    php7.4-ldap \
    php7.4-zip \
    php7.4-intl \
    php7.4-curl \
    wget \
    unzip \
    curl \
    mariadb-client \
    cron \
    supervisor \
    nano \
    && rm -rf /var/lib/apt/lists/*

# Configure php.ini
RUN sed -i 's/^memory_limit = .*/memory_limit = 512M/' /etc/php/7.4/apache2/php.ini && \
    sed -i 's/^upload_max_filesize = .*/upload_max_filesize = 32M/' /etc/php/7.4/apache2/php.ini && \
    sed -i 's/^post_max_size = .*/post_max_size = 32M/' /etc/php/7.4/apache2/php.ini && \
    sed -i 's/^max_execution_time = .*/max_execution_time = 300/' /etc/php/7.4/apache2/php.ini && \
    sed -i 's|^;date.timezone =.*|date.timezone = America/Bogota|' /etc/php/7.4/apache2/php.ini

# Download and extract ProcessMaker 3.8.3
RUN cd /opt && \
    wget https://github.com/tomolimo/processmaker-community/archive/refs/tags/3.8.3-community.tar.gz && \
    tar -xzvf 3.8.3-community.tar.gz && \
    mv processmaker-community-3.8.3-community processmaker && \
    rm 3.8.3-community.tar.gz && \
    chown -R www-data:www-data /opt/processmaker && \
    chmod -R 755 /opt/processmaker && \
    cd /opt/processmaker/workflow/engine/ && \
    chmod 770 config content/languages plugins xmlform js/labels

# Apache VirtualHost configuration
RUN a2dissite 000-default.conf && a2enmod rewrite

COPY processmaker.conf /etc/apache2/sites-available/processmaker.conf
RUN a2ensite processmaker.conf

# Entrypoint script to handle cron and start apache
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80

CMD ["/entrypoint.sh"]
