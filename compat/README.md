# Ristretto compat lab

`custom` 分支自带的最小兼容测试集; 默认面向 headless 后端服务.

## 范围

- Java Hello / Scala 2.12;
- Spring Boot 3.3.4 Web (classpath + fat jar) 和 Spring Data JPA + PostgreSQL 17;
- Quarkus 3.15.1 / Ktor 3.0.3 / Play 3.0.5;
- Flink 1.20.0 no-Hadoop / Spark 3.5.4 local;
- headless glibc 构建: `--no-default-features --features tls-rustls-aws-lc-rs`.

完整矩阵只在 GitHub Actions 手动或 push `custom` 时跑, 不进入上游默认 CI.

## 本地运行

```sh
export JDK_HOME=/path/to/jdk-21
export MVN=mvn
./compat/scripts/build-cli.sh

bash compat/ci/backend.sh
```

JPA 需要 PostgreSQL 17:

```sh
export DB_URL=jdbc:postgresql://127.0.0.1:5432/postgres
export DB_USER=postgres
export DB_PASSWORD=postgres
bash compat/ci/jpa.sh
```

Play 需要 `sbt` 或 `SBT_LAUNCH` 指向 sbt launcher jar; Flink/Spark 以 JDK 21 运行, Maven 编译 release 17.

## 构建说明

- `compat/scripts/build-cli.sh` 默认使用本仓库源码构建 headless glibc CLI 到 `compat/bin/java`;
- CI 使用独立 build job 构建同一 feature 组合, 检查 `ldd` 无 `libasound.so.2`, 再把二进制传给测试 job;
- `compat/logs/` 是运行日志, 不入库.
