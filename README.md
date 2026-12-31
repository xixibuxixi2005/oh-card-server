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
| 服务端口 | 8090 | 可在 `application.yml` 修改（8080 已被本机 Apache 占用） |

一期不引入 Redis、MinIO/OSS、消息队列；文件存本地 `uploads/`，通过 `WebMvcConfigurer` 映射为 `/files/**`。

## 二、启动命令

### 1. 准备数据库

```bash
# 创建数据库（utf8mb4）
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS ohcard_explore DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# 导入表结构与初始数据（脚本随代码提交在 sql/ 目录）
mysql -u root -p ohcard_explore < sql/schema.sql
mysql -u root -p ohcard_explore < sql/data.sql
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
curl http://localhost:8090/api/health
```

返回 `{"code":0,"message":"success","data":"ok"}` 即为启动成功。

## 三、账号密码

> 以下均为**本地演示/开发默认值**，仅用于毕设答辩演示。真实环境请改用环境变量注入，公开仓库中不要写入生产密码。

### 数据库

| 项 | 值 |
| --- | --- |
| host / port | `127.0.0.1:3306` |
| 数据库名 | `ohcard_explore` |
| 用户名 | `root`（建议改用专用账号 `ohcard`） |
| 密码 | 本机自行配置，写在 `application-local.yml` 或环境变量 `MYSQL_PASSWORD` |
| 字符集 | `utf8mb4` / `utf8mb4_unicode_ci` |

> 数据库密码不写入仓库。建议执行下面这段创建专用账号，权限只到 `ohcard_explore` 库：

```sql
CREATE USER IF NOT EXISTS 'ohcard'@'localhost' IDENTIFIED BY 'OhCard@123';
GRANT ALL PRIVILEGES ON ohcard_explore.* TO 'ohcard'@'localhost';
FLUSH PRIVILEGES;
```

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
├── assets/                  # 种子素材：card 占位图 + seed-data.xlsx
│   └── card/                # img_001.jpg ~ img_030.jpg（720×1080）
├── sql/                     # schema.sql / data.sql 初始化脚本
├── tools/deepseek/          # DeepSeek 冒烟测试脚本 + Postman 集合
├── uploads/                 # 本地文件存储（card 卡面图、audio 语音，不入库）
```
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

## 七、最小素材

答辩演示所需的最小素材已放在 `assets/`，可直接转成 `sql/data.sql` 导入。

| 素材 | 位置 | 数量 | 说明 |
| --- | --- | --- | --- |
| 图卡占位图 | `assets/card/img_001.jpg` ~ `img_030.jpg` | 30 张 | 统一 720×1080（2:3），JPG，命名 `img_序号.jpg` |
| 字卡 | `assets/seed-data.xlsx` → Sheet「字卡」 | 45 条 | 字段：编号 / 词条 / 标签（情绪、人物、关系、隐喻等） |
| 议题 | `assets/seed-data.xlsx` → Sheet「议题」 | 5 个 | 自我认知、情绪压力、人际关系、学业职业、自定义 |
| 静态引导问题 | `assets/seed-data.xlsx` → Sheet「引导问题」 | 19 个 | 每个议题 3~5 个，用于 TOPIC 阶段引导 |
| 敏感词 | Sheet「敏感词」 | 20 条 | 分 TIP（仅标注）/ MID（温和提示）两级 |
| 危机词 | Sheet「危机词」 | 20 条 | 全部 HIGH，命中即阻断分享 + 跳转求助资源页 |

图卡后续替换正式卡面时，保持同名同尺寸即可，客户端与数据库无需改动。危机词仅用于风控命中测试，不参与任何内容生成。

## 八、DeepSeek 接入与联调

### 1. 申请与充值

1. 打开 <https://platform.deepseek.com> 注册并登录。
2. 进入「充值」页面，充值少量额度（如 10 元）即可跑通演示。
3. 进入「API keys」→ 创建 API key，复制 `sk-` 开头的字符串（**只显示一次**）。
4. 写入本机环境变量，不要写进仓库：

```powershell
# PowerShell（当前会话有效）
$env:DEEPSEEK_API_KEY = "sk-你的Key"
```

```bash
# Git Bash
export DEEPSEEK_API_KEY=sk-你的Key
```

### 2. 用脚本验证（等价于 Postman 的一次调用）

```bash
python tools/deepseek/smoke_test.py
```

脚本固定 8 秒超时，正是技术栈约定的降级阈值；判定通过的条件：

- HTTP 200
- `choices[0].message.content` 能被 `json.loads` 解析
- 解析结果是数组，长度 1~3，元素均为非空字符串

通过时输出：

```
[PASS] 返回 JSON 数组，共 3 个问题：
  1. ...
  2. ...
  3. ...
```

### 3. 用 Postman 验证

1. Postman → Import → 选择 `tools/deepseek/oh-card-deepseek.postman_collection.json`。
2. 打开 Collection 变量，把 `api_key` 改成你的 Key（`base_url` 保持 `https://api.deepseek.com`，`model` 保持 `deepseek-chat`）。
3. Send，Tests 面板应全部通过：HTTP 200、耗时 < 8000ms、content 是合法 JSON、是数组、长度 1~3、元素非空字符串。

### 4. Prompt 约定

系统提示固定为「温和提问者」：只输出 1~3 个开放式问题，严格 JSON 字符串数组，不给结论、不诊断、不预测、不加 Markdown。服务端只传议题、卡牌标签与用户文本摘要，不传用户名与手机号。

### 5. 降级策略

任何异常（超时 > 8s、HTTP 非 200、content 非 JSON 数组、命中敏感词）都返回静态模板问题，接口本身仍返回 `code = 0`，保证探索流程不被阻塞；`t_ai_dialog` 记录 prompt 摘要、返回内容、是否降级、耗时与风控标记。
