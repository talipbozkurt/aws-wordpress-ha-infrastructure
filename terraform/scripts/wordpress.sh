#!/bin/bash
# Boot script for the Auto Scaling instances (Amazon Linux 2023).
# Filled in by Terraform templatefile: $${...} values come from there.
set -euxo pipefail

dnf install -y tar openssl httpd php php-mysqlnd php-gd php-xml php-mbstring \
  amazon-efs-utils amazon-cloudwatch-agent

# ─── Shared storage ──────────────────────────────────────────────────────
echo "${efs_id}:/ /var/www/html efs _netdev,tls 0 0" >> /etc/fstab
# The EFS DNS record can take a few minutes to propagate.
for i in $(seq 1 30); do
  mount /var/www/html && break
  sleep 10
done
mountpoint -q /var/www/html

# ─── WordPress ────────────────────────────────────────────────────────────────
# The files are shared on EFS, so only the first instance runs the installation.
exec 9> /var/www/html/.install.lock
flock 9

if [ ! -f /var/www/html/wp-config.php ]; then
  curl -fsSL https://wordpress.org/latest.tar.gz | tar -xz --strip-components=1 -C /var/www/html

  set +x # keep the password out of the logs
  DB_PASSWORD=$(aws ssm get-parameter --region "${region}" --name "${db_password_param}" \
    --with-decryption --query Parameter.Value --output text)

  {
    echo "<?php"
    echo "define('DB_NAME', '${db_name}');"
    echo "define('DB_USER', '${db_user}');"
    echo "define('DB_PASSWORD', '$DB_PASSWORD');"
    echo "define('DB_HOST', '${db_host}');"
    echo "define('DB_CHARSET', 'utf8mb4');"
    echo "define('DB_COLLATE', '');"
    for key in AUTH_KEY SECURE_AUTH_KEY LOGGED_IN_KEY NONCE_KEY \
      AUTH_SALT SECURE_AUTH_SALT LOGGED_IN_SALT NONCE_SALT; do
      echo "define('$key', '$(openssl rand -hex 32)');"
    done
    echo "\$table_prefix = 'wp_';"
    echo "define('WP_DEBUG', false);"
    echo "if (!defined('ABSPATH')) { define('ABSPATH', __DIR__ . '/'); }"
    echo "require_once ABSPATH . 'wp-settings.php';"
  } > /var/www/html/wp-config.tmp
  unset DB_PASSWORD
  set -x

  chown -R apache:apache /var/www/html
  chmod 640 /var/www/html/wp-config.tmp
  # Last step: if the installation stops halfway, the next instance starts it again.
  mv /var/www/html/wp-config.tmp /var/www/html/wp-config.php
fi

flock -u 9

# ─── Logs ───────────────────────────────────────────────────────────────────
cat > /opt/aws/amazon-cloudwatch-agent/etc/wordpress.json <<'JSON'
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/httpd/access_log",
            "log_group_name": "${log_group}",
            "log_stream_name": "{instance_id}/access"
          },
          {
            "file_path": "/var/log/httpd/error_log",
            "log_group_name": "${log_group}",
            "log_stream_name": "{instance_id}/error"
          }
        ]
      }
    }
  }
}
JSON
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -s -c file:/opt/aws/amazon-cloudwatch-agent/etc/wordpress.json

systemctl enable --now php-fpm httpd
