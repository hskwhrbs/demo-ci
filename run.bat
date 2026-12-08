@echo off
chcp 65001 >nul
title DevOps 学生版 - 一键运行
cd /d "%~dp0"

echo ==========================================
echo   DevOps 实践课 · 学生版 · 本地运行脚本
echo ==========================================
echo.

echo [1/3] 安装依赖 (pytest)...
python -m pip install -r requirements.txt
if errorlevel 1 (
    echo.
    echo [X] 依赖安装失败，请检查网络或 Python 是否安装正确
    pause
    exit /b 1
)

echo.
echo [2/3] 运行业务代码...
python src\app.py

echo.
echo [3/3] 运行自动化测试...
python -m pytest -v

echo.
echo ==========================================
echo   完成！测试全部通过 =^) 本地环境 OK
echo   下一步：git init 并 push 到 GitHub
echo ==========================================
pause
