#!/bin/bash
clear
echo "======================================="
echo "   The script made by lt3playz"
echo "======================================="

menu() {
echo ""
echo "1) Install Pterodactyl Panel"
echo "2) Install Wings (binary only)"
echo "3) Delete Panel"
echo "4) Install Nebula Theme"
echo "5) Exit"
echo ""
read -p "Choose an option: " option

case $option in

1)
    echo "[*] Installing Pterodactyl Panel (Termux Proot Mode)..."

    apt update -y
    apt install -y curl zip unzip git nginx mariadb-server software-properties-common

    add-apt-repository ppa:ondrej/php -y
    apt update -y
    apt install -y php8.2 php8.2-{cli,gd,sqlite3,mbstring,xml,curl,zip,bcmath,intl,fpm}

    # MariaDB workaround for proot
    mkdir -p /run/mysqld
    chown -R mysql:mysql /run/mysqld
    mysqld --skip-grant-tables --skip-networking &
    sleep 3

    mysql -e "CREATE DATABASE panel;"
    mysql -e "CREATE USER 'ptero'@'%' IDENTIFIED BY 'ptero123';"
    mysql -e "GRANT ALL PRIVILEGES ON panel.* TO 'ptero'@'%'; FLUSH PRIVILEGES;"

    mkdir -p /var/www/pterodactyl
    cd /var/www/pterodactyl

    curl -Lo panel.tar.gz https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz
    tar -xzvf panel.tar.gz
    chmod -R 755 storage/* bootstrap/cache/

    cp .env.example .env
    php artisan key:generate --force

    apt install -y composer
    composer install --no-dev --optimize-autoloader

    php artisan p:environment:setup --url="http://localhost" --timezone="UTC" --cache="file" --session="file" --queue="database"

    php artisan p:environment:database --host="127.0.0.1" --port="3306" --database="panel" --username="ptero" --password="ptero123"

    php artisan migrate --seed --force

    php artisan p:user:make --email="admin@localhost" --username="admin" --name-first="Admin" --name-last="User" --password="admin123" --admin=1

    echo "[✔] Pterodactyl Panel Installed Successfully!"
    ;;

2)
    echo "[!] Wings cannot RUN on proot, but installing binary..."
    mkdir -p /etc/pterodactyl
    cd /etc/pterodactyl
    curl -Lo wings https://github.com/pterodactyl/wings/releases/latest/download/wings_linux_amd64
    chmod +x wings
    echo "[✔] Wings binary installed. (Will NOT run on Termux proot)"
    ;;

3)
    echo "[!] Deleting panel..."
    rm -rf /var/www/pterodactyl
    mysql -e "DROP DATABASE panel;"
    mysql -e "DROP USER 'ptero'@'%';"
    echo "[✔] Panel deleted!"
    ;;

4)
    echo "[*] Installing Nebula Theme..."
    cd /var/www/pterodactyl
    curl -Lo nebula.tar.gz https://github.com/TheFonix/Pterodactyl-Themes/archive/refs/heads/master.tar.gz
    tar -xzvf nebula.tar.gz
    cd Pterodactyl-Themes-master/Nebula
    bash install.sh
    echo "[✔] Nebula theme installed!"
    ;;

5)
    exit 0
    ;;

*)
    echo "Invalid option!"
    ;;
esac

menu
}

menu
