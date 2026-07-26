@echo off
REM ============================================
REM Flutter 环境配置脚本 - 解决国内网络 + PATH + stamp 问题
REM 用法: flutter_env.bat <flutter命令及参数>
REM 例如: flutter_env.bat --version
REM       flutter_env.bat doctor
REM       flutter_env.bat pub get
REM       flutter_env.bat analyze
REM       flutter_env.bat create --platforms ios --project-name wardrobe_app .
REM ============================================

REM 设置国内镜像 (解决 pub.dev 被墙问题)
set PUB_HOSTED_URL=https://pub.flutter-io.cn
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

REM 设置 PATH (确保 where 命令和 git 可用)
set PATH=C:\flutter\bin;C:\Program Files\Git\cmd;C:\Windows\System32;C:\Windows;C:\Windows\System32\Wbem;%PATH%

REM 修正 stamp 文件 (避免每次触发 pub upgrade 死循环)
for /f "delims=" %%i in ('git -C C:\flutter rev-parse HEAD') do set GIT_HEAD=%%i
echo %GIT_HEAD%:> "C:\flutter\bin\cache\flutter_tools.stamp"

REM 直接用 dart 运行 flutter_tools.snapshot (绕过 flutter.bat 的版本检查)
set DART_EXE=C:\flutter\bin\cache\dart-sdk\bin\dart.exe
set SNAPSHOT=C:\flutter\bin\cache\flutter_tools.snapshot
set PACKAGES=C:\flutter\packages\flutter_tools\.dart_tool\package_config.json

if exist "%SNAPSHOT%" (
    "%DART_EXE%" --packages="%PACKAGES%" "%SNAPSHOT%" %*
) else (
    echo [错误] 找不到 flutter_tools.snapshot，请检查 Flutter SDK 安装
    exit /b 1
)
