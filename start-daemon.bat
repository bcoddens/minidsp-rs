@echo off
echo Starting MiniDSP Daemon with network access...
echo.

REM Set environment variables for better logging
set RUST_LOG=info
set RUST_BACKTRACE=1

REM Check if the daemon binary exists, if not build it
if not exist "target\release\minidspd.exe" (
    echo Building MiniDSP daemon...
    cargo build --release -p minidsp-daemon
    if errorlevel 1 (
        echo Failed to build the daemon
        pause
        exit /b 1
    )
    echo Build completed successfully!
    echo.
)

REM Check if config file exists
if not exist "flox-config.toml" (
    echo Warning: flox-config.toml not found, using default configuration
    echo.
)

REM Start the daemon with network configuration
echo Starting daemon...
echo HTTP API will be available at: http://localhost:5380
echo TCP Protocol will be available at: localhost:5333
echo.
target\release\minidspd.exe --config flox-config.toml

if errorlevel 1 (
    echo.
    echo Daemon failed to start or stopped unexpectedly
    pause
    exit /b 1
)