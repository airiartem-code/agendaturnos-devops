# Imagen del servicio AgendaTurnos: sitio estático servido por Nginx
FROM nginx:alpine

LABEL org.opencontainers.image.title="agendaturnos-web" \
      org.opencontainers.image.description="Portal de información y solicitud de horas médicas (DevOps IACC, semana 8)" \
      org.opencontainers.image.version="1.0.0"

# Configuración propia de Nginx (log con tiempo de respuesta, cabeceras, 404)
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# Contenido del portal (index.html, verificacion.html, 404.html, estilos y JS)
COPY src/ /usr/share/nginx/html/

EXPOSE 80

# Docker comprueba periódicamente que la ruta de verificación responda
HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/verificacion.html || exit 1
