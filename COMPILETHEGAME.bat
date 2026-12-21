@echo off
cd /d "%~dp0"
haxelib run lime test windows -release
@echo on
pause