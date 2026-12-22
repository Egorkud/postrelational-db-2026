# Лаба 8: залити класи і сторінки, створити вебзастосунки, згенерувати SOAP-клієнта і перевірити REST та SOAP
# Дані Lab4 не перезаповнює: тестовий водій створюється і сам видаляється
# Запуск з будь-якого місця: bash scripts/lab8_run.sh

cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1   # інакше Git Bash на Windows перетворює /tmp/... на шлях Windows

WEB=/usr/irissys/csp/fleet
docker exec -u root iris rm -rf /tmp/Lab8 $WEB
docker cp src/Lab8 iris:/tmp/Lab8
docker cp src/Lab8/csp iris:$WEB
docker exec -u root iris chmod -R a+rX $WEB

docker exec -i iris iris session IRIS -U USER <<'IRIS'
do ##class(%SYS.NLS.Device).SetIO("UTF8")
do $system.OBJ.LoadDir("/tmp/Lab8", "ck-d", .err)
write "Помилок компіляції: ", $get(err), !
do ##class(Lab8.Setup).Run("/usr/irissys/csp/fleet/")
set sc = $system.CSP.LoadPageDir("/fleet", "ck-d")
write "Сторінки: ", $select(sc: "скомпільовано", 1: $system.Status.GetErrorText(sc)), !
do ##class(Lab8.Setup).MakeClient()
do ##class(Lab8.Main).Run()
halt
IRIS

docker exec -u root iris rm -rf /tmp/Lab8
