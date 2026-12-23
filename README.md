# 模拟餐厅点餐系统 · Web 版

这是餐厅项目的**电脑网页前端 + Spring Boot 后端**独立仓库。

原微信小程序版本保留在原仓库，不在本仓库中，也没有被覆盖。

## 目录

```text
restaurant-java/    Spring Boot + MyBatis + MySQL 后端
restaurant-web/     纯 HTML / CSS / JavaScript 前端
```

## 环境

```text
JDK 21
Maven 3.9+
MySQL 8.x（本项目本机使用 3307）
Python 3（只用于启动静态网页）
```

## 启动顺序

### 1. 启动 MySQL

本机 MySQL 数据目录和配置按你的环境为准。项目默认端口是 `3307`。

首次使用先建表、导数据：

```cmd
cd restaurant-java
mysql --host=127.0.0.1 --port=3307 --user=root --password=123456 < sql\schema.sql
mysql --host=127.0.0.1 --port=3307 --user=root --password=123456 restaurant < sql\seed.sql
```

如果数据库已经存在，只需要补账号表：

```cmd
mysql --host=127.0.0.1 --port=3307 --user=root --password=123456 restaurant < sql\migration-owner-account.sql
```

### 2. 启动后端

```powershell
cd restaurant-java
$env:JAVA_HOME='C:\Program Files\Zulu\zulu-21'
& 'C:\Users\syxlw\maven\apache-maven-3.9.9\bin\mvn.cmd' spring-boot:run
```

或者运行打好的 jar：

```powershell
java -jar target\restaurant-java-1.0.0.jar
```

验证：

```text
http://localhost:8080/api/health
```

返回 `code: 0` 即正常。

### 3. 启动网页

```powershell
cd restaurant-web
python -m http.server 5500
```

或者：

```powershell
cd restaurant-web
python -m http.server 5500
```

浏览器打开：

```text
http://localhost:5500
```

## 页面

| 页面 | 功能 |
|---|---|
| `index.html` | 顾客点餐、搜索、购物车 |
| `checkout.html` | 确认订单、选桌、备注 |
| `orders.html` | 历史订单 |
| `login.html` | 老板登录 |
| `register.html` | 老板注册 |
| `password.html` | 修改密码 |
| `owner.html` | 今日订单按桌查看、营业额、热销菜品 |
| `dishes.html` | 菜品新增/编辑/上下架（保留，不放入主导航） |

## 默认账号

```text
用户名：admin
密码：8888
```

首次启动且 `owner_account` 表为空时自动创建，数据库中只保存 BCrypt 哈希。

## 说明

- 前端通过 `assets/api.js` 调 `http://localhost:8080/api`；
- 后端 CORS 已允许本地网页；
- 老板 token 存在浏览器 `localStorage`；
- 本仓库不包含微信小程序，避免覆盖原版本。
