/// Журнал рейсів автопарку в глобалі ^Fleet.
///
///   ^Fleet(депо) = "місто ^ адреса ^ телефон"                       рядковий список
///   ^Fleet(депо, номер) = "тип/модель/рік/тариф грн за км"           рядковий список
///   ^Fleet(депо, номер, дата, № рейсу) = $LB(водій, маршрут, км, ціна)  системний список
///
/// Дата лежить в індексі як $HOROLOG (число днів), тому рейси самі
/// відсортовані за часом і вибірка за період робиться через $ORDER.
Class Lab2.FleetGlobal [ Abstract ]
{

Parameter DEPOTSEP = " ^ ";

Parameter VEHSEP = "/";

ClassMethod AddDepot(depot As %String, city As %String, address As %String, phone As %String) As %Status
{
    if depot = "" quit $$$ERROR($$$GeneralError, "Назва депо порожня")
    if $data(^Fleet(depot)) # 2 quit $$$ERROR($$$GeneralError, "Депо "_depot_" вже є")
    if ..HasSep(..#DEPOTSEP, city, address, phone) quit $$$ERROR($$$GeneralError, "У полях не можна писати """_..#DEPOTSEP_"""")
    set ^Fleet(depot) = city_..#DEPOTSEP_address_..#DEPOTSEP_phone
    quit $$$OK
}

ClassMethod AddVehicle(depot As %String, plate As %String, type As %String, model As %String, year As %String, rate As %String) As %Status
{
    if '$data(^Fleet(depot)) quit $$$ERROR($$$GeneralError, "Депо "_depot_" немає")
    if plate = "" quit $$$ERROR($$$GeneralError, "Номер машини порожній")
    if $data(^Fleet(depot, plate)) # 2 quit $$$ERROR($$$GeneralError, "Машина "_plate_" вже є в депо "_depot)
    // "/" всередині моделі зсунув би всі поля списку
    if ..HasSep(..#VEHSEP, type, model) quit $$$ERROR($$$GeneralError, "У типі й моделі не можна писати """_..#VEHSEP_"""")
    if (year '? 4N) || (+rate <= 0) quit $$$ERROR($$$GeneralError, "Рік має бути з 4 цифр, тариф більше 0")
    set ^Fleet(depot, plate) = type_..#VEHSEP_model_..#VEHSEP_year_..#VEHSEP_+rate
    quit $$$OK
}

/// Номер рейсу і ціну повертає через num і price
ClassMethod AddTrip(depot As %String, plate As %String, date As %Integer, driver As %String, route As %String, km As %String, Output num As %Integer, Output price As %Numeric) As %Status
{
    set info = $get(^Fleet(depot, plate))
    if info = "" quit $$$ERROR($$$GeneralError, "Машини "_plate_" в депо "_depot_" немає")
    if date < 0 quit $$$ERROR($$$GeneralError, "Неправильна дата")
    if (driver = "") || (route = "") quit $$$ERROR($$$GeneralError, "Водій і маршрут обов'язкові")
    if +km <= 0 quit $$$ERROR($$$GeneralError, "Кілометраж має бути більше 0")

    // той самий водій, маршрут і км в той самий день, мабуть, ввели двічі
    set num = ""
    for {
        set num = $order(^Fleet(depot, plate, date, num), 1, trip)
        quit:num=""
        quit:$listsame($list(trip, 1, 3), $listbuild(driver, route, +km))
    }
    if num '= "" quit $$$ERROR($$$GeneralError, "Такий рейс уже записаний під № "_num)

    set price = +$fnumber(km * $piece(info, ..#VEHSEP, 4), "", 2)
    // наступний номер за день: останній індекс + 1
    set num = $order(^Fleet(depot, plate, date, ""), -1) + 1
    set ^Fleet(depot, plate, date, num) = $listbuild(driver, route, +km, price)
    quit $$$OK
}

/// Усі депо з машинами
ClassMethod ShowFleet()
{
    set depot = ""
    for {
        set depot = $order(^Fleet(depot), 1, addr)
        quit:depot=""
        write !, depot, ": ", $piece(addr, ..#DEPOTSEP, 1), ", ", $piece(addr, ..#DEPOTSEP, 2), ", тел. ", $piece(addr, ..#DEPOTSEP, 3)
        set plate = ""
        for {
            set plate = $order(^Fleet(depot, plate))
            quit:plate=""
            write !, "   ", plate, "  ", ..VehicleText(depot, plate)
        }
    }
    if '$data(^Fleet) write !, "Глобал ^Fleet порожній"
}

ClassMethod TripsInPeriod(depot As %String, plate As %String, from As %Integer, to As %Integer) As %Status
{
    if '$data(^Fleet(depot, plate)) quit $$$ERROR($$$GeneralError, "Машини "_plate_" в депо "_depot_" немає")
    if (from < 0) || (to < from) quit $$$ERROR($$$GeneralError, "Неправильний період")
    write !, "Рейси ", plate, " з ", ..DateOut(from), " по ", ..DateOut(to), ":"
    set count = 0
    // $order від (from - 1) дає першу дату, не меншу за from
    set date = $order(^Fleet(depot, plate, from - 1))
    while (date '= "") && (date <= to) {
        set num = ""
        for {
            set num = $order(^Fleet(depot, plate, date, num), 1, trip)
            quit:num=""
            set count = count + 1
            write !, "  ", ..DateOut(date), "  № ", num, "  ", ..TripText(trip)
        }
        set date = $order(^Fleet(depot, plate, date))
    }
    if count = 0 write !, "  рейсів немає"
    quit $$$OK
}

/// Скільки рейсів, км і виручки за всю історію машини
ClassMethod VehicleReport(depot As %String, plate As %String) As %Status
{
    if '$data(^Fleet(depot, plate)) quit $$$ERROR($$$GeneralError, "Машини "_plate_" в депо "_depot_" немає")
    set (count, totalKm, revenue) = 0
    set date = ""
    for {
        set date = $order(^Fleet(depot, plate, date))
        quit:date=""
        set num = ""
        for {
            set num = $order(^Fleet(depot, plate, date, num), 1, trip)
            quit:num=""
            set count = count + 1
            set totalKm = totalKm + $list(trip, 3)
            set revenue = revenue + $list(trip, 4)
        }
    }
    write !, plate, "  ", ..VehicleText(depot, plate)
    write !, "  рейсів: ", count, ", пробіг: ", totalKm, " км, виручка: ", $fnumber(revenue, "", 2), " грн"
    if count {
        // крайні індекси: перший і останній день з рейсами
        write !, "  перший рейс ", ..DateOut($order(^Fleet(depot, plate, ""))), ", останній ", ..DateOut($order(^Fleet(depot, plate, ""), -1))
    }
    quit $$$OK
}

/// Обхід усього глобалу через $QUERY, беремо тільки вузли рейсів
ClassMethod DriverTrips(driver As %String)
{
    write !, "Рейси водія ", driver, ":"
    set ref = "^Fleet", count = 0
    for {
        set ref = $query(@ref, 1, trip)
        quit:ref=""
        continue:$qlength(ref)'=4
        // водій стоїть першим у списку рейсу
        continue:$listfind(trip, driver)'=1
        set count = count + 1
        write !, "  ", ..DateOut($qsubscript(ref, 3)), "  ", $qsubscript(ref, 1), ", ", $qsubscript(ref, 2), ", № ", $qsubscript(ref, 4)
        write ", маршрут ", $list(trip, 2), ", ", $list(trip, 3), " км"
    }
    if count = 0 write !, "  рейсів немає"
}

/// Що лежить у вузлі: $DATA, $GET, $QLENGTH
ClassMethod CheckNode(depot As %String, plate As %String, date As %String)
{
    if date '= "" { set ref = $name(^Fleet(depot, plate, date)) }
    elseif plate '= "" { set ref = $name(^Fleet(depot, plate)) }
    elseif depot '= "" { set ref = $name(^Fleet(depot)) }
    else { set ref = $name(^Fleet) }

    set d = $data(@ref)
    write !, ref, $select(date '= "": "  ("_..DateOut(date)_")", 1: "")
    write !, "  $DATA = ", d, ": ", $case(d, 0: "вузла немає", 1: "є значення, нащадків немає", 10: "є нащадки, значення немає", : "є і значення, і нащадки")
    write !, "  $GET = """, $get(@ref, "(порожньо)"), """"
    write !, "  індексів ($QLENGTH): ", $qlength(ref)
}

/// Повний вміст глобалу
ClassMethod Dump()
{
    set ref = "^Fleet"
    for {
        set ref = $query(@ref, 1, value)
        quit:ref=""
        set level = $qlength(ref)
        write !, $justify("", (level - 1) * 2), ref, " = "
        if level = 4 {
            write "$LB(", $listtostring(value, ", "), ")  [", ..DateOut($qsubscript(ref, 3)), "]"
        } else {
            write """", value, """"
        }
    }
    if '$data(^Fleet) write !, "Глобал ^Fleet порожній"
}

/// Машина разом з усіма рейсами переходить в інше депо
ClassMethod MoveVehicle(from As %String, plate As %String, to As %String) As %Status
{
    if '$data(^Fleet(from, plate)) quit $$$ERROR($$$GeneralError, "Машини "_plate_" в депо "_from_" немає")
    if '($data(^Fleet(to)) # 2) quit $$$ERROR($$$GeneralError, "Депо "_to_" немає")
    if $data(^Fleet(to, plate)) quit $$$ERROR($$$GeneralError, "У депо "_to_" вже є "_plate)
    // Merge копіює вузол з усім піддеревом, потім старе місце чистимо
    merge ^Fleet(to, plate) = ^Fleet(from, plate)
    kill ^Fleet(from, plate)
    quit $$$OK
}

ClassMethod DeleteTrip(depot As %String, plate As %String, date As %Integer, num As %String) As %Status
{
    if (date < 0) || (num = "") || '$data(^Fleet(depot, plate, date, num)) quit $$$ERROR($$$GeneralError, "Такого рейсу немає")
    // якщо це був єдиний рейс за день, вузол дати зникне сам
    kill ^Fleet(depot, plate, date, num)
    quit $$$OK
}

/// Машину списали, але історія її рейсів лишається
ClassMethod WriteOff(depot As %String, plate As %String) As %Status
{
    if '($data(^Fleet(depot, plate)) # 2) quit $$$ERROR($$$GeneralError, "Машини "_plate_" в депо "_depot_" немає")
    // ZKill прибирає тільки значення вузла, нащадків (рейси) не чіпає
    zkill ^Fleet(depot, plate)
    quit $$$OK
}

ClassMethod KillAll()
{
    kill ^Fleet
}

/// "10.12.2026" -> $HOROLOG, -1 якщо дата неправильна
ClassMethod DateIn(text As %String) As %Integer
{
    set text = $translate(text, ".-", "//")
    quit $zdateh(text, 4, , , , , , , -1)
}

ClassMethod DateOut(h As %Integer) As %String
{
    quit $translate($zdate(h, 4), "/", ".")
}

ClassMethod VehicleText(depot As %String, plate As %String) As %String [ Private ]
{
    set info = $get(^Fleet(depot, plate))
    if info = "" quit "(списана, лишилась історія рейсів)"
    quit $piece(info, ..#VEHSEP, 1)_" "_$piece(info, ..#VEHSEP, 2)_", "_$piece(info, ..#VEHSEP, 3)_" р., "_$piece(info, ..#VEHSEP, 4)_" грн/км"
}

ClassMethod TripText(trip As %List) As %String [ Private ]
{
    quit $listget(trip, 1)_", маршрут "_$listget(trip, 2)_", "_$listget(trip, 3)_" км, "_$fnumber($listget(trip, 4), "", 2)_" грн"
}

ClassMethod HasSep(sep As %String, fields... As %String) As %Boolean [ Private ]
{
    for i = 1:1:$get(fields) {
        if $length(fields(i), sep) > 1 return 1
    }
    quit 0
}

}
