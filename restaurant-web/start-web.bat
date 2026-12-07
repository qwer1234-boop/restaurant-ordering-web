@echo off
chcp 65001 >nul
cd /d "D:\DSH\restaurant-ordering\restaurant-web"
echo 正在启动餐厅 Web 前端：http://localhost:5500
start "餐厅 Web 静态服务器" cmd /k python -m http.server 5500
timeout /t 2 >nul
start "" http://localhost:5500
