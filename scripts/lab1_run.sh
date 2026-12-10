# Лаба 1: залити класи з src/Lab1 в IRIS, скомпілювати і запустити Lab1.Main.Run()
# Запуск з будь-якого місця: bash scripts/lab1_run.sh

cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1   # інакше Git Bash на Windows перетворює /tmp/... на шлях Windows

docker exec -u root iris rm -rf /tmp/Lab1
docker cp src/Lab1 iris:/tmp/Lab1

docker exec -i iris iris session IRIS -U USER <<'EOF'
do ##class(%SYS.NLS.Device).SetIO("UTF8")
do $system.OBJ.LoadDir("/tmp/Lab1", "ck-d", .err)
write "Помилок компіляції: ", +$get(err), !
do ##class(Lab1.Main).Run()
halt
EOF

docker exec -u root iris rm -rf /tmp/Lab1
