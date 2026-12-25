# AlmaLinux 10 amb systemd, com una màquina. Només per a les proves.
FROM almalinux/10-init
RUN dnf install -y -q sudo jq procps-ng tar gzip gnupg2 >/dev/null
CMD ["/sbin/init"]
