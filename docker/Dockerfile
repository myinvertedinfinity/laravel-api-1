# Stage 1: Build environment and Composer dependencies
FROM cr.selcloud.ru/gitlab-adnm-registry/php:8.3.8-fpm AS builder

# Install system dependencies and PHP extensions required for Laravel + MySQL/PostgreSQL support
# Some dependencies are required for PHP extensions only in the build stage
# We don't need to install Node.js or build assets, as it was done in the Nginx image
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    libpng-dev  \
    zlib1g-dev  \
    libzip-dev \
    libonig-dev  \
    libjpeg62-turbo-dev  \
    cron  \
    nano \
    libfreetype6-dev  \
    fonts-freefont-ttf  \
    fontconfig \
    unzip \
    libpq-dev \
    libonig-dev \
    libssl-dev \
    libxml2-dev \
    libcurl4-openssl-dev \
    libicu-dev \
    libzip-dev \
    && docker-php-ext-install -j$(nproc) \
    pdo_mysql \
    pdo_pgsql \
    pgsql \
    opcache \
    intl \
    zip \
    bcmath \
    soap \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*


# Set the working directory inside the container
WORKDIR /app

# Copy the entire Laravel application code into the container
# -----------------------------------------------------------
# In Laravel, the `composer install` command often triggers
# scripts that need access to the entire application code.
# For example, the `post-autoload-dump` event might execute
# Artisan commands like `php artisan package:discover`. If the
# application code (including the `artisan` file) is not
# present, these commands will fail, leading to build errors.
#
# By copying the entire application code before running
# `composer install`, we ensure that all necessary files are
# available, allowing these scripts to run successfully.
# In other cases, it would be possible to copy composer files
# first, to leverage Docker's layer caching mechanism.
# -----------------------------------------------------------
COPY . /app

# Install Composer and dependencies
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer \
    && composer install --no-dev --optimize-autoloader --no-interaction --no-progress --prefer-dist



RUN ls -l /usr/local/bin/composer


# Stage 2: Production environment
FROM cr.selcloud.ru/gitlab-adnm-registry/php:8.3.8-fpm AS app

# Install only runtime libraries needed in production
# libfcgi-bin and procps are required for the php-fpm-healthcheck script
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev \
    libicu-dev \
    libzip-dev \
    libfcgi-bin \
    procps \
    && apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

## Download and install php-fpm health check script
#RUN curl -o /usr/local/bin/php-fpm-healthcheck \
#    https://raw.githubusercontent.com/renatomefi/php-fpm-healthcheck/master/php-fpm-healthcheck \
#    && chmod +x /usr/local/bin/php-fpm-healthcheck

# Copy the initialization script
COPY ./docker/php-fpm/entrypoint.sh /usr/local/bin/entrypoint.sh
COPY ./docker/wait-for-it.sh /usr/local/bin/wait-for-it.sh


# Copy the initial storage structure
#COPY ./storage /app/storage-init

# Copy PHP extensions and libraries from the builder stage
COPY --from=builder /usr/local/lib/php/extensions/ /usr/local/lib/php/extensions/
COPY --from=builder /usr/local/etc/php/conf.d/ /usr/local/etc/php/conf.d/
COPY --from=builder /usr/local/bin/ /usr/local/bin/
COPY --from=builder /usr/local/bin/composer /usr/local/bin/composer
COPY --from=builder /app /app

# Use the recommended production PHP configuration
# -----------------------------------------------------------
# PHP provides development and production configurations.
# Here, we replace the default php.ini with the production
# version to apply settings optimized for performance and
# security in a live environment.
# -----------------------------------------------------------
RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"

# Enable PHP-FPM status page by modifying zz-docker.conf with sed
RUN sed -i '/\[www\]/a pm.status_path = /status' /usr/local/etc/php-fpm.d/zz-docker.conf
# Update the variables_order to include E (for ENV)
#RUN sed -i 's/variables_order = "GPCS"/variables_order = "EGPCS"/' "$PHP_INI_DIR/php.ini"

# Copy the application code and dependencies from the build stage
COPY --from=builder /app /app

# Set working directory
WORKDIR /app

# Ensure correct permissions
RUN chown -R www-data:www-data /app \
    && chown www-data:www-data /usr/local/bin/composer \
    && chmod +x /usr/local/bin/entrypoint.sh \
    && chmod +x /usr/local/bin/composer

#
COPY ./docker/wait-for-it.sh /usr/local/bin/wait-for-it.sh
RUN chmod +x /usr/local/bin/wait-for-it.sh

# Switch to the non-privileged user to run the application
USER www-data

# Change the default command to run the entrypoint script
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

## Expose port 9000 and start php-fpm server
#EXPOSE 9000
CMD ["php-fpm"]


#ENTRYPOINT ["/usr/local/bin/wait-for-it.sh", "mariadb:3306", "--"]
#CMD ["php-fpm"]


FROM cr.selcloud.ru/gitlab-adnm-registry/nginx:1.27-alpine as nginx
COPY --from=app /app /app


# Copy custom Nginx configuration
# -----------------------------------------------------------
# Replace the default Nginx configuration with our custom one
# that is optimized for serving a Laravel application.
# -----------------------------------------------------------
COPY ./docker/nginx/nginx.conf /etc/nginx/nginx.conf

# Set the working directory to the public folder
WORKDIR /app/public

# Expose port 80 and start Nginx
#EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]


FROM cr.selcloud.ru/gitlab-adnm-registry/redis:7.2.1 as redis

COPY ./docker/redis/redis.conf /etc/redis/redis.conf


FROM mariadb:12 as mariadb

COPY ./docker/mariadb/my.cnf /etc/mysql/my.cnf
