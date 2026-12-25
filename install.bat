@echo off
setlocal

where wsl.exe >nul 2>nul
if errorlevel 1 (
    echo WSL is required but wasn't found.
    exit /b 1
)

wsl.exe bash -lc "set -e; ^
cd ~; ^
git clone https://github.com/AuthTrevor/TrevVM; ^
cd TrevVM; ^
python3 -m pip install --upgrade pip; ^
python3 -m pip install --upgrade -r requirements.txt; ^
sleep 2; ^
python3 installer.py; ^
docker build -t trevvm . --no-cache; ^
apt list --upgradeable; ^
cd ..; ^
sudo apt update; ^
sudo apt install -y jq; ^
mkdir -p Save; ^
cp -r TrevVM/root/config/* Save/; ^
TREVVM_PASSWORD=$(python3 -c 'import secrets; print(secrets.token_urlsafe(18))'); ^
if [ -z \"$TREVVM_PASSWORD\" ]; then echo Failed to generate TrevVM password.; exit 1; fi; ^
if jq -e '.enablekvm == true' TrevVM/options.json >/dev/null; then ^
  docker run -d --name=TrevVM -e PUID=1000 -e PGID=1000 --device=/dev/kvm -e PASSWORD=$TREVVM_PASSWORD -e TZ=Etc/UTC -e SUBFOLDER=/ -e TITLE=TrevVM -p 127.0.0.1:3000:3000 --shm-size=2gb -v $PWD/Save:/config --restart unless-stopped trevvm; ^
else ^
  docker run -d --name=TrevVM -e PUID=1000 -e PGID=1000 -e PASSWORD=$TREVVM_PASSWORD -e TZ=Etc/UTC -e SUBFOLDER=/ -e TITLE=TrevVM -p 127.0.0.1:3000:3000 --shm-size=2gb -v $PWD/Save:/config --restart unless-stopped trevvm; ^
fi; ^
echo Installation finished. Check the Ports tab next to the terminal.; ^
echo TrevVM desktop password: $TREVVM_PASSWORD"

if errorlevel 1 (
    echo Installation failed. Check the output above.
    exit /b 1
)

endlocal
