#!/bin/bash 
set -e 

curl -fsSL https://get.docker.com | sh

git clone https://github.com/neizih/guestbook.git /opt/guestbook 
cd /opt/guestbook 

docker build -t guestbook . 

docker run -d --restart unless-stopped -p 8000:5000 -e SECRET_KEY="$(openssl rand -hex 32)" guestbook
