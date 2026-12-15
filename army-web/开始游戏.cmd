@echo off
cd /d "%~dp0"
title Cangye - Local 4v4
echo Keep this window open while playing. Press Ctrl+C to stop.
node serve.mjs --open
if errorlevel 1 pause
