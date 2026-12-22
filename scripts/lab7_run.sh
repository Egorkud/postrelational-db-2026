# Лаба 7: залити Lab7 у контейнер, скомпілювати і запустити демо
# Запуск з будь-якого місця: bash scripts/lab7_run.sh

cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1   # інакше Git Bash на Windows перетворює /tmp/... на шлях Windows

docker exec -u root iris rm -rf /tmp/Lab7
docker cp src/Lab7 iris:/tmp/Lab7

docker exec -i iris iris session IRIS -U USER <<'IRIS'
do ##class(%SYS.NLS.Device).SetIO("UTF8")
do $system.OBJ.LoadDir("/tmp/Lab7", "ck-d", .err)
write "Помилок компіляції: ", $get(err), !
do ##class(Lab7.Main).Run()
halt
IRIS

docker exec -u root iris rm -rf /tmp/Lab7
