ARG UBUNTU_VERSION=resolute

FROM ubuntu:$UBUNTU_VERSION

ENV DEBIAN_FRONTEND=noninteractive

RUN apt -qqq update --allow-releaseinfo-change

RUN apt -qqq install curl ca-certificates

RUN /usr/sbin/update-ca-certificates

#
# it's not very Dockerish but this is the supported way to install the repo
#
RUN curl -fsSL https://packages.sury.org/php/README.txt | bash

ARG PHP_VERSION=8.5

RUN apt -qqq install php${PHP_VERSION}

RUN <<END bash

set -euo pipefail

PKGS=""

for MOD in bcmath bz2 cli curl dev gmp intl mbstring mysql sqlite3 xml yaml ; do
    PKGS="$(printf "%s php%.1f-%s" "\${PKGS}" "${PHP_VERSION}" "\${MOD}")"
done

apt -qqq install \${PKGS}

END

#
# the "memcache" extension appears to have been deprecated/removed for
# PHP v8.5, so install "memcached" instead when "memcache" isn't available.
#
RUN apt -qqq install php$PHP_VERSION-memcache || apt -qqq install php$PHP_VERSION-memcached

RUN apt -qqq install php-pear composer libcurl4-openssl-dev g++ make

RUN pecl channel-update pecl.php.net

ARG SWOOLE_OPTS='enable-sockets="yes" enable-openssl="yes" enable-http2="yes" enable-mysqlnd="yes" enable-hook-curl="yes" with-postgres="no"'
ARG SWOOLE_VERSION='26.11.1'

RUN pecl install --configureoptions $SWOOLE_OPTS openswoole-${SWOOLE_VERSION}

RUN echo extension=openswoole.so > /etc/php/${PHP_VERSION}/cli/conf.d/99-openswoole.ini
