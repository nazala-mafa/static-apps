# Khusus build Vite: nama file di /assets/ punya hash -> aman di-cache lama
location /assets/ {
    expires 1y;
    add_header Cache-Control "public, immutable";
    try_files $uri =404;
}
