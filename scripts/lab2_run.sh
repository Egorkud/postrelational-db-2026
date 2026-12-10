# Лаба 2: залити класи з src/Lab2 в IRIS, скомпілювати і запустити меню Lab2.Main.Run()
#   bash scripts/lab2_run.sh          демо: відповіді на меню беруться з scripts/lab2_input.txt,
#                                     Run(1) друкує їх, бо з файлу вони на екран не потрапляють
#   bash scripts/lab2_run.sh manual   тільки компіляція, далі вводите самі:
#       docker exec -it iris iris session IRIS -U USER
#       do ##class(Lab2.Main).Run()

cd "$(dirname "$0")/.."
export MSYS_NO_PATHCONV=1   # інакше Git Bash на Windows перетворює /tmp/... на шлях Windows

docker exec -u root iris rm -rf /tmp/Lab2
docker cp src/Lab2 iris:/tmp/Lab2

compile='do ##class(%SYS.NLS.Device).SetIO("UTF8")
do $system.OBJ.LoadDir("/tmp/Lab2", "ck-d", .err)
write "Помилок компіляції: ", +$get(err), !'

if [ "$1" = "manual" ]; then
    printf '%s\nhalt\n' "$compile" | docker exec -i iris iris session IRIS -U USER
else
    # програма читає рядки з stdin так само, як з клавіатури
    { printf '%s\ndo ##class(Lab2.Main).Run(1)\n' "$compile"; cat scripts/lab2_input.txt; echo halt; } \
        | docker exec -i iris iris session IRIS -U USER
fi

docker exec -u root iris rm -rf /tmp/Lab2
