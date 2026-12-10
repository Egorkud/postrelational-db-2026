# Лаба 4: залити класи Fleet (модель) і Lab4 (заповнення БД), скомпілювати і запустити Lab4.Main.Run()
# Запуск з будь-якого місця: bash scripts/lab4_run.sh

cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1   # інакше Git Bash на Windows перетворює /tmp/... на шлях Windows

docker exec -u root iris rm -rf /tmp/Fleet /tmp/Lab4
docker cp src/Fleet iris:/tmp/Fleet
docker cp src/Lab4 iris:/tmp/Lab4

# Fleet першим, бо Lab4 використовує його класи
docker exec -i iris iris session IRIS -U USER <<'IRIS'
do ##class(%SYS.NLS.Device).SetIO("UTF8")
do $system.OBJ.LoadDir("/tmp/Fleet", "ck-d", .err1)
do $system.OBJ.LoadDir("/tmp/Lab4", "ck-d", .err2)
write "Помилок компіляції: ", $get(err1) + $get(err2), !
do ##class(Lab4.Main).Run()
halt
IRIS

docker exec -u root iris rm -rf /tmp/Fleet /tmp/Lab4
