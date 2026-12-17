# linux-fundamentals-project-70182321
This is my Portfolio website project for Linux Fundamentals course  
# Aurora | Hassan Gharshin

A static robotics portfolio for Linux Fundamentals, The University of Lahore.
Four linked pages share one stylesheet. The Projects page links two separate
browser simulations: Robo Raptors and the battery monitor digital twin.

## Build and run

Use a Linux host with Docker Engine, curl and an available HTTP port. From the
repository root, for a first manual launch only:

```bash
docker build -t mysite:1.0 .
docker run -d --name portfolio --restart unless-stopped -p 80:80 mysite:1.0
docker ps
curl -I http://localhost/
curl -fsS http://localhost/health.txt
```

## Deploy to Ubuntu LTS on EC2

Use an eligible Ubuntu LTS instance with public IPv4. Restrict inbound TCP 22 to
your current IP and allow TCP 80 for visitors. Keep the PEM key outside this
repository. Replace PUBLIC_IP with the current EC2 IPv4. Verify the first SSH
host fingerprint against the AWS system log. From the client:

```bash
chmod 400 ~/.ssh/my-portfolio-key.pem
ssh -i ~/.ssh/my-portfolio-key.pem ubuntu@PUBLIC_IP
```

On the server, install Docker Engine using https://docs.docker.com/engine/install/ubuntu/.
Then run:

```bash
sudo apt update
sudo apt install curl cron
sudo systemctl enable --now docker cron
sudo usermod -aG docker ubuntu
mkdir -p ~/portfolio ~/logs ~/backups
exit
```

The Docker group grants root-equivalent access. Use it only for this trusted
course account. From the client repository, upload only the required inputs:

```bash
scp -i ~/.ssh/my-portfolio-key.pem -r site scripts Dockerfile .dockerignore ubuntu@PUBLIC_IP:/home/ubuntu/portfolio/
ssh -i ~/.ssh/my-portfolio-key.pem ubuntu@PUBLIC_IP
```

On EC2, deploy using the script instead of repeating the manual launch:

```bash
cd ~/portfolio
chmod 750 scripts/*.sh
./scripts/deploy.sh 1.1
echo $?
docker images
docker ps
curl -I http://localhost/
./scripts/healthcheck.sh
./scripts/backup.sh
ls -l ~/backups
```

Test http://PUBLIC_IP/ on mobile data. To update, copy changes to EC2 and
redeploy with a new numeric tag. A Git push alone does not update the container.

## Automation

The scripts expect the project under ~/portfolio. Deployment builds before
replacing the old container and calls the health check. It has brief downtime
and no automatic rollback. Status 0 means success. Invalid arguments return 2.
The health check returns 1 if the request fails or does not return HTTP 200;
its log is ~/logs/healthcheck.log. Backups keep the latest three matching
archives under ~/backups. These local archives do not survive loss of the disk.

Use crontab -e as ubuntu, not root. Check the server timezone with date. The
following is 02:00 server time; use Asia/Karachi for Pakistan local time.

```cron
*/5 * * * * /home/ubuntu/portfolio/scripts/healthcheck.sh >> /home/ubuntu/logs/cron-health.log 2>&1
0 2 * * * /home/ubuntu/portfolio/scripts/backup.sh >> /home/ubuntu/logs/backup.log 2>&1
```

Verify crontab -l, log timestamps and the backup count. A stopped server misses
scheduled runs. Test the failure path only during a planned short outage; always
restart the site and confirm recovery.

## Hardening checklist for this deployment

1. Apply Ubuntu updates and verify unattended security upgrades.
2. Test key access in a second session. Validate SSH before reloading; verify
   direct root and password logins are disabled.
3. Permit SSH before enabling UFW. Deny incoming by default and allow outgoing.
4. Check listening sockets and Docker mappings; publish only HTTP port 80.
5. Review services and package dependencies; record justified changes.
6. Review SSH logs and count matching source addresses over a stated time range.
7. Verify key mode 400, script mode 750, ignore rules and absence of secrets.
8. Record the instructor-approved Lynis audit and one applied recommendation.

Keep private logs and unredacted screenshots outside Git. Store only reviewed
evidence in evidence/. The checklist is not a claim that every check passed.
