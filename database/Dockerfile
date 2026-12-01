# Pin versjon i prod (f.eks. postgres:17.5-bookworm)
FROM postgres:17-bookworm

ENV POSTGRES_INITDB_ARGS="--encoding=UTF8 --auth-host=scram-sha-256"

COPY postgresql.conf /etc/postgresql/postgresql.conf

HEALTHCHECK --interval=10s --timeout=5s --start-period=30s --retries=5 \
  CMD pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" || exit 1

CMD ["postgres", "-c", "config_file=/etc/postgresql/postgresql.conf"]