FROM cr.selcloud.ru/gitlab-adnm-registry/nginx:1.27-alpine

# Copy custom Nginx configuration
# -----------------------------------------------------------
# Replace the default Nginx configuration with our custom one
# that is optimized for serving a Laravel application.
# -----------------------------------------------------------
COPY ./docker/nginx/nginx.conf /etc/nginx/nginx.conf

COPY --from=builder /app /app

# Set the working directory to the public folder
WORKDIR /app/public

# Expose port 80 and start Nginx
#EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
