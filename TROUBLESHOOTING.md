# TROUBLESHOOTING — Diagnostic Checklist (Lesson 09)

Use these diagnostic commands to gather evidence BEFORE proposing any fix:

## 1. SQL Server Container Diagnostics
```bash
docker ps -a --filter name=ticketflow-sql
docker logs --tail=50 ticketflow-sql
docker stats --no-stream ticketflow-sql
```
Check applied EF migrations and recent orders:
```bash
docker exec ticketflow-sql /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -d TicketFlowDb -U tf_migrator -P "$TF_MIGRATOR_PASSWORD" -C -b \
  -Q "SELECT MigrationId FROM __EFMigrationsHistory; SELECT COUNT(*) AS OrderCount FROM Orders;"
```

## 2. Blue-Green Slot & Nginx Diagnostics
```bash
readlink -f /etc/nginx/ticketflow/active-upstream.conf
sudo nginx -t
curl -i http://127.0.0.1:5001/health/ready
curl -i http://127.0.0.1:5002/health/ready
docker compose -p ticketflow-blue logs --tail=30 api
docker compose -p ticketflow-green logs --tail=30 api
```

## 3. Live Write/Read Evidence
```bash
curl -s http://<VPS_IP>/api/version
curl -s http://<VPS_IP>/api/orders/count
tail -n 20 /opt/ticketflow/logs/deployments.log
```
