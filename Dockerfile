FROM php:7.4-apache
# Original maintainer was : Christian Simon <simon@illucit.com>
LABEL maintainer="Théo Gaillard <theo.gayar@gmail.com>"

# Set Squirrelmail version to lts
# latest would be 1.5.2 as of October 29th, 2025
ENV SQUIRRELMAIL_VERSION=1.4.22

ENV SQUIRRELMAIL_URL "https://sourceforge.net/projects/squirrelmail/files/stable/${SQUIRRELMAIL_VERSION}/squirrelmail-webmail-${SQUIRRELMAIL_VERSION}.tar.gz/download?use_mirror=heanet"

# Install required PHP extensions and system dependencies
RUN apt-get update \
  && apt-get upgrade -y \
  && apt-get install -y --no-install-recommends \
    libcurl4-gnutls-dev \
    libpng-dev \
    libssl-dev \
    libc-client2007e-dev \
    libkrb5-dev \
    unzip \
    cron \
    re2c \
    #python is now deprecated, using python3 instead
    python3 \
    tree \
    libjpeg-dev \
    libpng-dev \
    wget \
  # && apt-get install -y libcurl4-gnutls-dev libpng-dev libssl-dev libc-client2007e-dev libkrb5-dev unzip cron re2c python tree libjpeg-dev libpng-dev wget \
  && docker-php-ext-configure imap --with-imap-ssl --with-kerberos \
  && docker-php-ext-configure gd --with-png-dir=/usr --with-jpeg-dir=/usr \
  && docker-php-ext-install mysqli curl gd zip mbstring imap iconv \
  && rm -rf /var/lib/apt/lists/* \

# Configure PHP 
RUN echo 'register_globals = Off' > /usr/local/etc/php/conf.d/squirrelmail.ini \
  && echo 'magic_quotes_runtime = Off' >> /usr/local/etc/php/conf.d/squirrelmail.ini \
  && echo 'magic_quotes_gpc = Off' >> /usr/local/etc/php/conf.d/squirrelmail.ini \
  && echo 'file_upload = On' >> /usr/local/etc/php/conf.d/squirrelmail.ini \
  && echo 'error_reporting = E_ERROR' >> /usr/local/etc/php/conf.d/squirrelmail.ini

# Install Squirrelmail
RUN cd /var/www/html \
  && wget "${SUIRRELMAIL_URL}" -O squirrelmail-webmail-${SQUIRRELMAIL_VERSION}.tar.gz \
  && tar -xvzf squirrelmail-webmail-${SQUIRRELMAIL_VERSION}.tar.gz --strip-components=1 \
  && rm squirrelmail-webmail-${SQUIRRELMAIL_VERSION}.tar.gz \
  && chown -R www-data:www-data .

VOLUME /var/squirrelmail
