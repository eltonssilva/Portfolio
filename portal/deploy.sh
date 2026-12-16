#!/usr/bin/env bash
# Publica a pasta portal/ em https://www.autodomo.com.br/portifolio/
#
# Uso (Git Bash, na pasta Portfolio):   bash portal/deploy.sh
# Requer: aws CLI logado na conta da Autodomo, ssh, scp, tar.
#
# Acesso ao servidor: EC2 Instance Connect com chave RSA temporária
# (a AWS aceita a chave por 60 s; ed25519 não funciona nessa instância).
set -euo pipefail

INSTANCE=i-0fa3bacec60f7c369          # EC2 "AutoDomo", us-east-1
REGION=us-east-1
HOST=44.193.74.73
DEST=/DATA/AppData/siteAutodomo/portifolio   # montado nos containers AutoDomo e AutoDomo2 (httpd)

here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "> empacotando portal/"
tar -czf "$tmp/portal.tar.gz" -C "$here" \
  --exclude=deploy.sh --exclude=EDITAR.md .

echo "> chave temporaria"
ssh-keygen -q -t rsa -b 4096 -N "" -f "$tmp/k" -C portal-deploy
az="$(aws ec2 describe-instances --region "$REGION" --instance-ids "$INSTANCE" \
  --query 'Reservations[0].Instances[0].Placement.AvailabilityZone' --output text)"
pub="$(cygpath -m "$tmp/k.pub" 2>/dev/null || echo "$tmp/k.pub")"
aws ec2-instance-connect send-ssh-public-key --region "$REGION" \
  --instance-id "$INSTANCE" --availability-zone "$az" \
  --instance-os-user ubuntu --ssh-public-key "file://$pub" >/dev/null

opts=(-i "$tmp/k" -o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes)
echo "> enviando"
scp "${opts[@]}" "$tmp/portal.tar.gz" "ubuntu@$HOST:/tmp/portal.tar.gz"
ssh "${opts[@]}" "ubuntu@$HOST" "set -e
  sudo rm -rf $DEST.new && sudo mkdir -p $DEST.new
  sudo tar -xzf /tmp/portal.tar.gz -C $DEST.new && rm -f /tmp/portal.tar.gz
  sudo chown -R --reference=/DATA/AppData/siteAutodomo/index.html $DEST.new
  sudo find $DEST.new -type d -exec chmod 755 {} +
  sudo find $DEST.new -type f -exec chmod 644 {} +
  sudo rm -rf $DEST.old; [ -d $DEST ] && sudo mv $DEST $DEST.old
  sudo mv $DEST.new $DEST && sudo rm -rf $DEST.old"

echo "> conferindo"
curl -s https://www.autodomo.com.br/portifolio/ | grep -o '<title>[^<]*</title>'
echo "pronto: https://www.autodomo.com.br/portifolio/"
