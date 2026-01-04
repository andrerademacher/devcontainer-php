ARG PHP_VERSION=8.3
ARG OS_FLAVOR=apache-trixie

FROM php:${PHP_VERSION}-${OS_FLAVOR}

ARG USERNAME=vscode
ARG USER_GID=1000
ARG USER_UID=1000

# update OS and install needed packages
RUN apt-get update && \
    apt-get upgrade --yes && \
    apt-get install --yes \
        git \
        mc \
        sudo \
        && \
    apt-get clean autoclean && \
    apt-get autoremove --yes && \
    pecl install xdebug-3.5.0 && \
    docker-php-ext-enable xdebug && \
    docker-php-source delete

# setup user
RUN echo "creating user ${USERNAME} with uid=${USER_UID} and gid=${USER_GID}" && \
    groupadd \
        --gid ${USER_GID} \
        ${USERNAME} && \
    useradd \
        --create-home \
        --gid ${USER_GID} \
        --shell /bin/bash \
        --uid ${USER_UID} \
        ${USERNAME} && \
    mkdir -p /etc/sudoers.d && \
    echo ${USERNAME} ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/${USERNAME} && \
    chmod 0440 /etc/sudoers.d/${USERNAME}

# only work in the user context
USER vscode
WORKDIR /var/www/html
