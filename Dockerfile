# Basis-Image wird vom GitHub-Workflow gesetzt, fest auf einen Digest,
# z. B. docker.io/library/php:8.5-apache@sha256:...
# Lokal ohne Angabe gebaut wird das aktuelle 8er-Image verwendet.
ARG BASE_IMAGE=php:8-apache
FROM ${BASE_IMAGE}

ARG BASE_IMAGE
ARG BASE_DIGEST=""
ARG PHP_VERSION=""

LABEL base.image="${BASE_IMAGE}"
LABEL dockerfile.version="2"
LABEL software="Apache PHP8"
LABEL software.version="${PHP_VERSION}"
LABEL description="Apache Webserver with PHP8"
LABEL website="https://github.com/NightMeer/ApachePHP8"
LABEL license=""
LABEL maintainer="NightMeer"
LABEL maintainer.email="git@nightmeer.de"
#Github Related
LABEL org.opencontainers.image.source="https://github.com/NightMeer/ApachePHP8"
LABEL org.opencontainers.image.version="${PHP_VERSION}"
LABEL org.opencontainers.image.base.name="${BASE_IMAGE}"
LABEL org.opencontainers.image.base.digest="${BASE_DIGEST}"

VOLUME ["/config"]
VOLUME ["/var/www/html"]

EXPOSE 80

WORKDIR /var/www/html

RUN apt-get update && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
        rsync sendmail zip \
        libfreetype-dev libjpeg62-turbo-dev libpng-dev \
        libicu-dev libzip-dev libpq-dev libgmp-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        intl pcntl mysqli pdo_mysql pgsql pdo_pgsql gd zip gmp \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

COPY ./startup.sh /startup.sh
RUN chmod 777 /startup.sh

ENTRYPOINT ["/bin/sh"]
CMD ["-c","/startup.sh"]
