
## Запускаем docker с clickhous'ом

```commandline
docker run -p 18123:8123 -p 19000:9000 -e CLICKHOUSE_SKIP_USER_SETUP=1 --name clickhouse-server clickhouse/clickhouse-server
```







