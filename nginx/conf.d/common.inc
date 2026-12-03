# Dipakai bersama oleh semua landing page
gzip on;
gzip_types text/css application/javascript application/json image/svg+xml;

# Jangan pernah sajikan dotfile (.git, .env, .gitignore, ...)
location ~ /\. {
    deny all;
    return 404;
}

# index.html jangan di-cache supaya deploy baru langsung terlihat
location = /index.html {
    add_header Cache-Control "no-cache";
}

location / {
    try_files $uri $uri/ /index.html;
}
