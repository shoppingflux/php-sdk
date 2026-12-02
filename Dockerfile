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
        'ed8415d7ec60549b56cb03eedbc38729c71b025e86671dea4479e769c27dab7c749916e63f5df22e91af3e7ac74303c4844a1d5843e54bda4843f5c0072b5f08' \
        '/tmp/composer-setup.php' \
        | sha512sum --check --strict - && \
    php /tmp/composer-setup.php --install-dir=/usr/local/bin --filename=composer && \
    rm /tmp/composer-setup.php && \
    usermod -u 1000 www-data && \
    apt-get autoremove && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /var/www
