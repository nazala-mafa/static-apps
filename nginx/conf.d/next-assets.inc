# Khusus Next.js static export: file di /_next/static/ punya hash -> aman di-cache lama
location /_next/static/ {
    expires 1y;
    add_header Cache-Control "public, immutable";
    try_files $uri =404;
}
