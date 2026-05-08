#!/bin/bash
# Paketleri güncelle
yum update -y
# Apache, PHP ve MySQL istemcisini kur
yum install -y httpd php php-mysqlnd php-gd php-xml mariadb105

# Apache'yi başlat ve otomatik açılışa ekle
systemctl start httpd
systemctl enable httpd

# WordPress'i indir ve kur
wget https://wordpress.org/latest.tar.gz
tar -xzf latest.tar.gz
cp -r wordpress/* /var/www/html/

# İzinleri ayarla
chown -R apache:apache /var/www/html/
chmod -R 755 /var/www/html/

# Apache'yi yeniden başlat
systemctl restart httpd
