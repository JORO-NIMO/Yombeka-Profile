FROM nginx:1.25-alpine

# Remove default nginx static content
RUN rm -rf /usr/share/nginx/html/*

# Copy built static site into nginx www folder
COPY build/new /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
