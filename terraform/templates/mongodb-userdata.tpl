#!/usr/bin/env bash
set -o errexit
set -o nounset
set -o pipefail
set -o xtrace

exec > /var/log/userdata-setup.log 2>&1
echo "userdata start: $(date)"

# Lets wait for the block devices to be attached
while [ ! -b /dev/xvdf ]; do
  echo "Waiting for /dev/xvdf to be attached..."
  sleep 6
done

parted /dev/xvdd mklabel gpt mkpart primary xfs 0% 100% || true
parted /dev/xvde mklabel gpt mkpart primary xfs 0% 100% || true
parted /dev/xvdf mklabel gpt mkpart primary xfs 0% 100% || true

# Creating file system
mkfs -t xfs /dev/xvdd1 || true
mkfs -t xfs /dev/xvde1 || true
mkfs -t xfs /dev/xvdf1 || true

# Add mount point entries to the fstab
echo "$(blkid -o export /dev/xvdd1 | grep ^UUID=) /var/opt/mongodb/data     xfs defaults,noatime" | tee -a /etc/fstab
echo "$(blkid -o export /dev/xvde1 | grep ^UUID=) /var/opt/mongodb/backups  xfs defaults,noatime" | tee -a /etc/fstab
echo "$(blkid -o export /dev/xvdf1 | grep ^UUID=) /var/opt/mongodb/logs     xfs defaults,noatime" | tee -a /etc/fstab

# Create directories for the mount points
mountpoints=(
  "/var/opt/mongodb/data"
  "/var/opt/mongodb/backups"
  "/var/opt/mongodb/logs"
)
for m in "$${mountpoints[@]}"; do
  mkdir -p "$m" || echo "failed to create $m"
done

# Mount the file systems
mount -a

# Set hostname
if [ -n "${INSTANCE_HOSTNAME}" ]; then
  hostnamectl set-hostname "${INSTANCE_HOSTNAME}" || true
  echo "${INSTANCE_HOSTNAME}" > /etc/hostname
  echo 'preserve_hostname: true' >> /etc/cloud/cloud.cfg
  systemctl restart systemd-hostnamed || true
fi

# Add mongod user
useradd mongod || true

# Add gdsuser user and keys
useradd gdsuser || true
mkdir -p /home/gdsuser/.ssh
if [ -n "${DB_KEYS}" ]; then
  echo "${DB_KEYS}" > /tmp/db_keys || true
  base64 -d /tmp/db_keys >> /home/gdsuser/.ssh/authorized_keys || true
  chown -R gdsuser:gdsuser /home/gdsuser/.ssh
  chmod 600 /home/gdsuser/.ssh/authorized_keys
fi

# Sudoers entry (idempotent)
cat >/etc/sudoers.d/dbuser <<'EOF'
%dbuser ALL =(ALL) NOPASSWD: /bin/systemctl status mongod.service, /bin/systemctl stop mongod.service, /bin/systemctl start mongod.service, /bin/su - mongod
EOF
chmod 440 /etc/sudoers.d/dbuser || true

# Postfix config (idempotent appends)
if ! grep -q "canonical_maps" /etc/postfix/main.cf; then
cat >>/etc/postfix/main.cf <<'EOF'
canonical_maps = hash:/etc/postfix/canonical
transport_maps = hash:/etc/postfix/transport
EOF
fi

# Update the canonical and transport files
sudo cat <<EOF | sudo tee -a /etc/postfix/canonical
@cloud.domain
EOF

sudo cat <<EOF | sudo tee -a /etc/postfix/transport
* smtp:smtpout.cloud.domain
EOF

# Postfix configuration reload
echo "Step 10 restarting postfix service"
postmap /etc/postfix/canonical || true
postmap /etc/postfix/transport || true
systemctl restart postfix.service || true

# Create directories
folders=(
  "/var/opt/mongodb/data/bin"
  "/var/opt/mongodb/backups/log"
  "/var/opt/mongodb/logs/log"
  "/var/opt/mongodb/tools"
)
for dir in "$${folders[@]}"; do
  mkdir -p "$dir" || echo "failed to create $dir"
done

# Extract tgz files
mongodb="mongodb-linux-x86_64-amazon2023-X.X.XX.tgz"
mongosh="mongosh-X.X.X-linux-x64-openssl3.tgz"
mongodbtools="mongodb-database-tools-amazon2023-x86_64-XXX.XX.X.tgz"
mongodbdir="$${mongodb%.*}"

archives=("$mongodb" "$mongosh" "$mongodbtools")
for archive in "$${archives[@]}"; do
  if [ -f "/var/tmp/$archive" ]; then
    tar -xzf "/var/tmp/$archive" -C /var/opt/mongodb/data/bin/ || echo "Failed to extract $archive"
  else
    echo "Archive $archive not found in /var/tmp"
  fi
done

# Mongod user bash_profile setup
cat >/home/mongod/.bash_profile <<'EOF'
# .bash_profile
#

# Get the aliases and functions
if [ -f ~/.bashrc ]; then
        . ~/.bashrc
fi

PATH=$PATH:$HOME/bin:$MONGO_DIR/current/bin:$MONGO_DIR/bin:.
export PATH
# User specific environment and startup programs
#PATH=$PATH:$HOME/bin
#export PATH
# User specific environment and startup programs
BASEDIR=/var/opt
MONGODB_DIR=$BASE_DIR/mongodb
MONGODB_BIN=$MONGO_DIR/bin
PATH=$PATH:$HOME/bin:$MONGO_DIR/bin:.
EOF

# Generate Keyfile
openssl rand -base64 756 >  /var/opt/mongodata/data/keyfile
chmod 400 /var/opt/data/mongodata/keyfile

# Mongod configuration file
cat >/var/opt/mongodata/mongod.conf <<'EOF'
systemLog:
  verbosity: 1
  path: "/var/opt/mongodb/backups/log/mongod.log"
  logAppend: true
  logRotate: reopen
  destination: file
  timeStampFormat: iso8601-local
  component:
    accessControl:
      verbosity: 1
    command:
      verbosity: 1
    control:
      verbosity: 0
    index:
      verbosity: 0
    network:
      verbosity: 0
    query:
      verbosity: 1
    replication:
      verbosity: 0
    storage:
      verbosity: 0
      journal:
        verbosity: 0
    write:
      verbosity: 0

storage:
  dbPath: /var/opt/mongodata
  directoryPerDB: true
  wiredTiger:
    engineConfig:
      directoryForIndexes: true

processManagement:
  fork: true
  pidFilePath: /var/opt/mongodata/data/mongod.pid

setParameter:
  honorSystemUmask: true

net:
  port: 27017
  bindIp: 0.0.0.0

operationProfiling:
  slowOpThresholdMs: 3000

security:
  authorization: enabled
  keyFile: /var/opt/mongodata/data/keyfile

replication:
  replSetName: repl_test
EOF

# Create Mongod Service
cat > /etc/systemd/system/mongod.service <<'EOF'
[Unit]
Description=MongoDB Database Service
Wants=network.target
After=network.target

[Service]
LimitFSIZE=infinity
LimitCPU=infinity
LimitAS=infinity
LimitNOFILE=64000
LimitRSS=infinity
LimitNPROC=64000
LimitMEMLOCK=infinity
Type=forking
PIDFile=/var/opt/mongodata/data/mongod.pid
ExecStart=/var/opt/mongodata/data/bin/mongod -f /var/opt/mongodata/data/mongod.conf
ExecReload=/bin/kill -HUP $MAINPID
Restart=always
User=mongod
Group=mongod
TimeoutStopSec=30
KillMode=process
UMask=027
TasksMax=infinity
TasksAccounting=false

[Install]
WantedBy=multi-user.target
EOF

#Kernel parameters for MongoDB
cat <<EOF | tee -a /etc/sysctl.conf
vm.swappiness = 1
fs.file-max = 98000
kernel.pid_max = 64000
kernel.threads-max = 64000
vm.max_map_count = 102400
EOF

# MongoDB limits for mongod user
cat <<EOF | tee -a /etc/security/limits.conf
mongod	soft	memlock	unlimited
mongod	hard	memlock	unlimited
mongod	soft	nofile	64000
mongod	hard	nofile	64000
mongod	soft	nproc	  64000
mongod	hard	nproc	  64000
EOF

# Set ownerships
folders_to_chown=(
  "/var/opt/mongodb"
)
for d in "$${folders_to_chown[@]}"; do
  chown -R mongod:mongod "$d" || echo "failed to chown $d"
done

# reload daemon and enable Mongod service
systemctl daemon-reload
systemctl enable mongod.service

# Install and configure Prometheus Node Exporter
useradd --no-create-home node-exporter-user
aws s3 cp s3://${S3_BUCKET}/node-exporter/linux_prometheus_node_exporter_X_X_X /tmp/
cp /tmp/linux_prometheus_node_exporter_2_38_0 /usr/local/bin/node_exporter

cat > /etc/systemd/system/node-exporter.service <<'EOF'
[Unit]
Description=Prometheus Node Exporter Service
After=network.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter --collector.systemd

[Install]
WantedBy=multi-user.target
EOF

chmod 750 /usr/local/bin/node_exporter
systemctl daemon-reload
systemctl enable node-exporter

# Install and configure Prometheus Mongodb Exporter
aws s3 cp s3://${S3_BUCKET}/mongodb-exporter/prometheus_mongodb_exporter_X_X_X /tmp/
cp /tmp/prometheus_mongodb_exporter_X_X_X /usr/local/bin/mongodb_exporter

cat > /etc/systemd/system/mongodb-exporter.service <<'EOF'
[Unit]
Description=MongoDB Exporter Service
After=network.target

[Service]
User=root
Group=root
Type=simple
ExecStart=/usr/local/bin/mongodb_exporter --mongodb.uri=mongodb://mongodb_exporter:mongodb_exporter@localhost:11570/admin?ssl=false --mongodb.direct-connect=false --discovering-mode --compatible-mode --mongodb.global-conn-pool --collect-all

[Install]
WantedBy=multi-user.target
EOF

chmod a+x /usr/local/bin/mongodb_exporter
systemctl daemon-reload
systemctl enable mongodb-exporter

echo "userdata finished: $(date)"

# Reboot node
reboot