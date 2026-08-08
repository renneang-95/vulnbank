# Dockerfile - VulnBank

FROM debian:stretch

LABEL maintainer="Mikhail Golovanov <migolovanov@ptsecurity.com>"

COPY /sources/www /var/www
COPY /sources/evil /var/evil
COPY /nginx.config /etc/nginx/sites-enabled/default
COPY /start.sh /

# stretch is EOL: repoint apt at Debian's archive and stop failing on the
# expired Valid-Until signatures before doing anything else.
RUN printf 'deb http://archive.debian.org/debian stretch main\ndeb http://archive.debian.org/debian-security stretch/updates main\n' > /etc/apt/sources.list \
    && printf 'Acquire::Check-Valid-Until "false";\n' > /etc/apt/apt.conf.d/10-no-check-valid-until \
    && DEBIAN_FRONTEND=noninteractive apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        software-properties-common \
        gnupg2 \
        dirmngr \
        nginx \
        curl \
        php-fpm \
        php-mysql \
        php-curl \
        wget \
        ca-certificates \
        libgomp1 \
    && mkdir /run/php \
    && chown www-data:www-data -R /var/www \
    && chown www-data:www-data -R /var/evil \
    # MariaDB 10.2's old DigitalOcean mirror is gone; use the MariaDB archive.
    # [trusted=yes] avoids the flaky keyserver fetch on this EOL repo.
    && echo 'deb [trusted=yes arch=amd64] http://archive.mariadb.org/mariadb-10.2/repo/debian stretch main' > /etc/apt/sources.list.d/mariadb.list \
    && DEBIAN_FRONTEND=noninteractive apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y mariadb-server \
    && wget -q https://www.dropbox.com/s/ngtbe7onhdur9ns/imagemagick_6.8.9-1_amd64.deb?dl=1 -O imagemagick_6.8.9-1_amd64.deb \
    && dpkg -i imagemagick_6.8.9-1_amd64.deb \
    && rm imagemagick_6.8.9-1_amd64.deb \
    && ldconfig /usr/local/lib \
    && rm -fr /var/cache/apt/archives/* \
    && chmod +x /start.sh

CMD ["/start.sh"]
