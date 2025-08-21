FROM nginx:alpine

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
