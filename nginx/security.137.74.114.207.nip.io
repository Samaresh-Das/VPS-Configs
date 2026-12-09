server {
    listen 80;
    server_name security.137.74.114.207.nip.io;

    location / {
        auth_basic "Restricted Security Dashboard";
        auth_basic_user_file /etc/nginx/.htpasswd-security;

        proxy_pass http://127.0.0.1:8096;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
