# OH 卡探索系统接口契约 V0.1

本文件记录前后端共同遵守的最小约定，第一天只覆盖统一返回、错误码、健康检查三件事。

## 统一返回

所有接口（含异常）统一返回如下结构，`data` 为具体业务数据：

```json
{ "code": 0, "message": "success", "data": {} }
```

- `code`：业务状态码，见下方错误码表
- `message`：提示文案，成功固定为 `success`，失败为可读的错误说明
- `data`：业务数据，失败时为 `null`

## 错误码

| code | 含义 | 说明 |
| --- | --- | --- |
| 0 | 成功 | 业务正常返回 |
| 1 | 业务失败 | 参数不合法、业务规则不满足等 |
| 401 | 未认证 | 缺少/过期 `Authorization: Bearer <accessToken>` |
| 500 | 系统异常 | 服务端未捕获异常，由全局异常处理器兜底返回 |

## 健康检查

`GET /api/health`

- 无需认证、无需入参
- 返回 `data.status = UP`，并附带服务端时间戳

```bash
curl http://localhost:8090/api/health
```

```json
{
  "code": 0,
  "message": "success",
  "data": { "status": "UP", "timestamp": 1735632000000 }
}
```
