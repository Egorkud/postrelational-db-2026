# Лаба 5: залити Fleet і Lab5, згенерувати дані (Lab5.Main.Run) і прогнати юніт-тести Lab5.Tests
# Запуск з будь-якого місця: bash scripts/lab5_run.sh

cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1   # інакше Git Bash на Windows перетворює /tmp/... на шлях Windows

docker exec -u root iris rm -rf /tmp/Fleet /tmp/Lab5
docker cp src/Fleet iris:/tmp/Fleet
docker cp src/Lab5 iris:/tmp/Lab5
# корінь для юніт-тестів: RunTest шукає в ньому папку з назвою набору (тут Lab5)
docker exec -u root iris mkdir -p /tmp/unittests/Lab5
docker exec -u root iris chmod -R 777 /tmp/unittests

docker exec -i iris iris session IRIS -U USER <<'IRIS'
do ##class(%SYS.NLS.Device).SetIO("UTF8")
do $system.OBJ.LoadDir("/tmp/Fleet", "ck-d", .err1)
do $system.OBJ.LoadDir("/tmp/Lab5", "ck-d", .err2)
write "Помилок компіляції: ", $get(err1) + $get(err2), !
do ##class(Lab5.Main).Run()
set ^UnitTestRoot = "/tmp/unittests"
// /noload: клас уже скомпільований, /nodelete: не видаляти його після тестів
do ##class(%UnitTest.Manager).RunTest("Lab5:Lab5.Tests", "/noload/norecursive/nodelete")
halt
IRIS

docker exec -u root iris rm -rf /tmp/Fleet /tmp/Lab5
