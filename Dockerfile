
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV COMPOSER_ALLOW_SUPERUSER=1

RUN apt-get update && apt-get install -y \
    apache2 \
    php8.3 \
    libapache2-mod-php8.3 \
    php8.3-cli \
    php8.3-mysql \
    php8.3-imap \
    php8.3-mailparse \
    php8.3-xml \
    php8.3-curl \
    php8.3-mbstring \
    php8.3-intl \
    php8.3-zip \
    php8.3-gd \
    php8.3-bcmath \
    git unzip curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

WORKDIR /var/www/uvdesk

COPY . .

RUN composer install --no-interaction --prefer-dist \
    && mkdir -p var/cache var/log migrations \
    && chown -R www-data:www-data /var/www/uvdesk

RUN a2enmod rewrite headers \
    && sed -i 's|/var/www/html|/var/www/uvdesk/public|g' \
    /etc/apache2/sites-available/000-default.conf \
    && printf '<Directory /var/www/uvdesk/public>\nAllowOverride All\nRequire all granted\nFallbackResource /index.php\n</Directory>\n' \
    > /etc/apache2/conf-available/uvdesk.conf \
    && a2enconf uvdesk

RUN printf 'memory_limit=512M\nupload_max_filesize=30M\npost_max_size=32M\nmax_execution_time=300\n' \
    > /etc/php/8.3/apache2/conf.d/99-uvdesk.ini

EXPOSE 80

CMD ["apache2ctl", "-D", "FOREGROUND"]
