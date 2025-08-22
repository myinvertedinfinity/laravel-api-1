FROM nginx:alpine
ARG PROJECT_PREFIX
ARG CI_COMMIT_REF_SLUG

# Copy custom Nginx configuration
# -----------------------------------------------------------
# Replace the default Nginx configuration with our custom one
# that is optimized for serving a Laravel application.
# -----------------------------------------------------------
COPY ./docker/nginx/nginx.conf /etc/nginx/nginx.conf

COPY --from=${PROJECT_PREFIX}_${CI_COMMIT_REF_SLUG}_app:latest /app /app

# Set the working directory to the public folder
WORKDIR /app/public

# Expose port 80 and start Nginx
#EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
