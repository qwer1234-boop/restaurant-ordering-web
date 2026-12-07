# 餐厅 Web 前端

纯 HTML / CSS / 原生 JavaScript，复用现有 Spring Boot 后端。

## 启动

先确保后端已启动：

```text
http://localhost:8080/api/health
```

再双击：

```text
start-web.bat
```

或者手动：

```powershell
cd D:\DSH\restaurant-ordering\restaurant-web
python -m http.server 5500
```

浏览器打开：

```text
http://localhost:5500
```

## 页面

| 页面 | 功能 | 建议负责人 |
|---|---|---|
| `index.html` | 顾客点餐、搜索、购物车 | A |
| `checkout.html` | 确认订单、选桌、备注 | B |
| `orders.html` | 历史订单 | B |
| `login.html` | 老板登录 | C |
| `register.html` | 老板注册 | C |
| `password.html` | 修改密码 | C |
| `owner.html` | 订单看板、接单/出餐/取消 | C |
| `dishes.html` | 菜品新增/编辑/上下架 | D |
| `stats.html` | 经营统计 | D |

## 共享文件

```text
assets/api.js    统一请求封装、token、菜品图片映射
assets/ui.js     转义、金额、状态样式、toast
assets/style.css 全站样式
assets/dishes/   本地菜品图
```

## 说明

- 后端还是 8080 端口，CORS 已允许本地网页；
- 老板 token 存 `localStorage`，键名 `restaurantOwnerToken`；
- 默认管理员：`admin / 8888`；
- 小程序目录暂时保留，作为备份，不删除。
