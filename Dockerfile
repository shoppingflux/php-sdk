FROM php:8.0-fpm

RUN apt-get update && \
    apt-get install --no-install-recommends -y \
    libcurl4-openssl-dev \
    libxml2-dev \
    libzip-dev \
    curl \
    git \
    zip

RUN pecl install xdebug && \
    docker-php-ext-enable xdebug

RUN docker-php-ext-install curl \
    && docker-php-ext-install opcache \
    && docker-php-ext-install zip \
    && docker-php-ext-install xml

RUN rm -R /usr/src && rm -R /usr/local/src

# Installer updates require a reviewed checksum update.
RUN curl -fsSL --proto '=https' --proto-redir '=https' https://getcomposer.org/installer -o /tmp/composer-setup.php && \
    printf '%s  %s\n' \
        'b95b03227ae0aa291af8aa2799382fe2924e326099dabc60eb9df6d9d8c5a68c9f706df49c15e378281011b677fc10e2c6a9dd371cedf5d8f3aaf0ba250eac57' \
        '/tmp/composer-setup.php' \
        | sha512sum --check --strict - && \
    php /tmp/composer-setup.php --install-dir=/usr/local/bin --filename=composer && \
    rm /tmp/composer-setup.php && \
    usermod -u 1000 www-data && \
    apt-get autoremove && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /var/www
