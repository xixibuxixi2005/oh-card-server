# oh-card-server

OH 卡潜意识探索系统 · 服务端（Spring Boot 2.7 前后端分离）

安卓客户端仓库：`oh-card-android`（Java + XML）

---

## 一、环境版本

| 组件 | 版本 | 说明 |
| --- | --- | --- |
| JDK | 17（兼容 8） | 与 Spring Boot 2.7 匹配 |
| 构建工具 | Maven 3.8+ | `pom.xml` 管理依赖 |
| 框架 | Spring Boot 2.7.x | `spring-boot-starter-web` |
| ORM | MyBatis-Plus 3.5.x | 单表 CRUD + 分页 |
| 数据库 | MySQL 8.0 | InnoDB，`utf8mb4` |
| 密码哈希 | spring-security-crypto | 仅引入 BCrypt，不引完整 Security |
| 参数校验 | spring-boot-starter-validation | DTO 校验 |
| 认证 | 轻量 JWT 拦截器 | `Authorization: Bearer <accessToken>` |
| AI | DeepSeek（OpenAI 兼容） | 仅服务端调用，8 秒超时后降级 |
| 接口调试 | Postman | — |
| 服务端口 | 8080 | 可在 `application.yml` 修改 |

一期不引入 Redis、MinIO/OSS、消息队列；文件存本地 `uploads/`，通过 `WebMvcConfigurer` 映射为 `/files/**`。

## 二、启动命令

### 1. 准备数据库

```bash
# 创建数据库（utf8mb4）
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS oh_card DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"

# 导入表结构与初始数据（脚本随代码提交在 sql/ 目录）
mysql -u root -p oh_card < sql/schema.sql
mysql -u root -p oh_card < sql/data.sql
```

### 2. 修改配置

编辑 `src/main/resources/application.yml`，按本机实际情况填写数据库账号与密码、JWT 密钥、DeepSeek API Key（Key 不要提交到仓库）。

### 3. 启动服务

```bash
# 开发模式
mvn clean spring-boot:run

# 打包后运行
mvn clean package -DskipTests
java -jar target/oh-card-server-0.0.1-SNAPSHOT.jar
```

### 4. 验证

```bash
curl http://localhost:8080/api/health
```

返回 `{"code":0,"message":"success","data":"ok"}` 即为启动成功。

## 三、账号密码

> 以下均为**本地演示/开发默认值**，仅用于毕设答辩演示。真实环境请改用环境变量注入，公开仓库中不要写入生产密码。

### 数据库

| 项 | 值 |
| --- | --- |
| host / port | `127.0.0.1:3306` |
| 数据库名 | `oh_card` |
| 用户名 | `root` |
| 密码 | `123456` |
| 字符集 | `utf8mb4` |

### 系统登录演示账号

| 项 | 值 |
| --- | --- |
| 用户名 | `admin` |
| 密码 | `OhCard@123` |
| 说明 | 密码以 BCrypt 哈希存库，由 `sql/data.sql` 初始化；也可在客户端注册新账号后登录 |

### 认证令牌

| 项 | 值 |
| --- | --- |
| 请求头 | `Authorization: Bearer <accessToken>` |
| Access Token 有效期 | 2 小时 |
| Refresh Token 有效期 | 7 天（存 MySQL） |

## 四、接口约定

- 统一返回：`{ "code": 0, "message": "success", "data": ... }`，`code = 0` 表示成功
- 认证：除登录/注册/卡池等公开接口外，均需携带 `Authorization: Bearer <accessToken>`
- 文件访问：上传接口返回相对 URL，客户端用 `BASE_URL + /files/...` 拼接
- AI 降级：DeepSeek 超时或异常时返回静态模板问题，接口本身不报错、不阻塞主流程

## 五、目录规划

```
oh-card-server
├── sql/                     # schema.sql / data.sql 初始化脚本
├── uploads/                 # 本地文件存储（card 卡面图、audio 语音，不入库）
├── src/main/java/com/xxx/ohcard/
│   ├── config/              # WebMvcConfigurer、拦截器注册、MyBatis-Plus 配置
│   ├── interceptor/         # JWT 拦截器
│   ├── controller/          # 认证 / 资源 / 会话 / 智能 / 统计 / 公共
│   ├── service/             # 业务层
│   ├── mapper/              # MyBatis-Plus Mapper
│   ├── entity/              # 9 张核心表实体
│   ├── dto/                 # 请求/响应对象 + 校验注解
│   ├── common/              # 统一返回、全局异常、限流、Trie 敏感词
│   └── util/                # JWT、BCrypt 等工具
└── src/main/resources/
    ├── application.yml
    └── mapper/              # 复杂统计 SQL
```

核心表（9 张）：`t_user`、`t_card`、`t_topic`、`t_session`、`t_session_card`、`t_record`、`t_ai_dialog`、`t_summary`、`t_sensitive_word`。

## 六、分支与提交

- 主分支：`main`
- 提交信息：`feat: 新增登录接口` / `fix: 修正抽卡重复` / `docs: 更新 README`
- 不提交：`target/`、`.idea/`、`uploads/` 中的素材、`application-local.yml`、任何 API Key
