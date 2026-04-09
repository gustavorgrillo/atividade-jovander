FROM cpxgugu/agenda:1.0

ENV DEBIAN_FRONTEND=noninteractive \
    DB_HOST=127.0.0.1 \
    DB_NAME=agenda \
    DB_USER=agendauser \
    DB_PASSWORD=123456

ARG APP_REPO=https://github.com/gustavorgrillo/atividade-jovander.git

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN echo "ServerName localhost" > /etc/apache2/conf-available/servername.conf \
    && a2enconf servername

COPY . /opt/local-repo

RUN rm -rf /tmp/app \
    && if git clone "$APP_REPO" /tmp/app && [ -f /tmp/app/cadastro_contatos.php ] && [ -f /tmp/app/banco_contatos.sql ]; then \
        echo "Repositorio remoto encontrado com os arquivos obrigatorios."; \
    else \
        rm -rf /tmp/app && cp -R /opt/local-repo /tmp/app; \
    fi \
    && rm -f /var/www/html/index.html \
    && cp /tmp/app/cadastro_contatos.php /var/www/html/index.php \
    && cp /tmp/app/cadastro_contatos.php /var/www/html/cadastro_contatos.php \
    && cp /tmp/app/banco_contatos.sql /var/www/html/banco_contatos.sql \
    && rm -rf /tmp/app /opt/local-repo

COPY start.sh /start.sh

RUN dos2unix /start.sh \
    && chmod +x /start.sh

WORKDIR /var/www/html

EXPOSE 80

VOLUME ["/var/lib/mysql"]

CMD ["/bin/bash", "/start.sh"]
