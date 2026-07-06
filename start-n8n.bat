@echo off
REM Starts the local n8n instance for the Job Hunting Bot
set "ROOT=%~dp0"
set "PATH=%ROOT%tools\node;%PATH%"
set "N8N_USER_FOLDER=%ROOT%.n8n"
set "N8N_SECURE_COOKIE=false"
echo Starting n8n... open http://localhost:5678 once it says "Editor is now accessible"
"%ROOT%tools\node\node.exe" "%ROOT%node_modules\n8n\bin\n8n"
