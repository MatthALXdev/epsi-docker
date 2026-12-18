FROM wordpress:latest

HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
 CMD curl -fs http://localhost/ > /dev/null || exit 1

 