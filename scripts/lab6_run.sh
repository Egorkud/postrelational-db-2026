# Лаба 6: перестворити дані скриптом Lab4 (вже з IdKey для Trip), потім залити Lab6 і запустити демо
# Запуск з будь-якого місця: bash scripts/lab6_run.sh

cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1   # інакше Git Bash на Windows перетворює /tmp/... на шлях Windows

# компілює Fleet (з новими запитами і тригером) і створює об'єкти з П4
bash scripts/lab4_run.sh > /dev/null
echo "Дані Lab4 створено"

docker exec -u root iris rm -rf /tmp/Lab6
docker cp src/Lab6 iris:/tmp/Lab6

docker exec -i iris iris session IRIS -U USER <<'IRIS'
do ##class(%SYS.NLS.Device).SetIO("UTF8")
do $system.OBJ.LoadDir("/tmp/Lab6", "ck-d", .err)
write "Помилок компіляції: ", $get(err), !
do ##class(Lab6.Main).Run()
halt
IRIS

docker exec -u root iris rm -rf /tmp/Lab6
