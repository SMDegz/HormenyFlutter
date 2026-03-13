for /f "delims=" %i in ('where flutter') do @cd /d "%~dpi" && git pull
timeout /t 10