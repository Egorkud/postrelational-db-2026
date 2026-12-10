/// Лаба 5: автогенерація даних для всіх класів Fleet і обчислювані властивості.
/// Запуск: do ##class(Lab5.Main).Run()
Class Lab5.Main Extends %RegisteredObject
{

ClassMethod Run()
{
    set oldIO = ##class(%SYS.NLS.Device).SetIO("UTF8")

    do ..Clear()
    do ..Title("1. Генерація даних через %Populate")
    do ..PopulateAll()
    do ..Title("2. Що згенерувалось")
    do ..ShowTables()
    do ..Title("3. Обчислювані властивості: геттер об'єкта і SQL дають те саме")
    do ..ShowCalculated()

    do ##class(%SYS.NLS.Device).SetIO(oldIO)
}

/// Як у Lab4: без цього повторний запуск дав би інші ID і зайві рядки.
/// Лічильники генератора теж скидаємо, щоб назви депо й коди маршрутів знову йшли з 1
ClassMethod Clear() [ Private ]
{
    for cls = "Trip", "RouteStop", "Route", "Driver", "Vehicle", "Depot" {
        do $classmethod("Fleet." _ cls, "%KillExtent", 1, 1)
    }
    kill ^||Fleet.Pop
    write "Старі дані видалено", !
}

/// Порядок важливий: посилання й відношення %Populate заповнює випадковими ID з уже існуючих об'єктів.
/// Тому спочатку те, на що посилаються (депо, водії, маршрути), потім машини, зупинки і рейси.
/// Vehicle абстрактний, генеруємо його нащадків. Address і ServiceRecord окремо не генеруються,
/// вони створюються всередині власника, бо самі успадковують %Populate.
/// Водіїв двічі: ID для посилань Populate збирає на старті, тож у першій партії наставника ще нема з кого взяти
ClassMethod PopulateAll() [ Private ]
{
    for item = "Depot:3", "Driver:4", "Driver:6", "Route:4", "Bus:6", "Truck:5", "Car:4", "RouteStop:20", "Trip:25" {
        set cls = "Fleet." _ $piece(item, ":"), want = $piece(item, ":", 2)
        // Populate повертає скільки реально збереглось, частина може не пройти валідацію
        set got = $classmethod(cls, "Populate", want)
        write "   ", $justify(cls, 15), ": ", got, " з ", want, !
    }
}

ClassMethod ShowTables() [ Private ]
{
    set q($i(q)) = "SELECT ID, Name, Address_City, Address_Street, Address_Building FROM Fleet.Depot"
    set q($i(q)) = "SELECT Depot, element_key, Contacts FROM Fleet.Depot_Contacts"
    set q($i(q)) = "SELECT ID, PlateNumber, Model, ManufactureYear, Mileage, Depot, KmSinceService FROM Fleet.Vehicle"
    set q($i(q)) = "SELECT ID, FullName, LicenseNumber, BirthDate, Age, LicenseCategories, Mentor FROM Fleet.Driver"
    set q($i(q)) = "SELECT ID, Code, Name, DistanceKm FROM Fleet.Route"
    set q($i(q)) = "SELECT ID, Route, OrderNo, Name, MinutesFromStart FROM Fleet.RouteStop ORDER BY Route, OrderNo"
    set q($i(q)) = "SELECT TOP 10 TripNumber, TripDate, Status, ActualKm, Vehicle, Driver, Route FROM Fleet.Trip ORDER BY TripDate"
    for i = 1:1:q {
        write !, q(i), !
        // режим 1 (ODBC): дати як 2026-12-01, а не числа $horolog
        set st = ##class(%SQL.Statement).%New(1)
        set sc = st.%Prepare(q(i))
        if $$$ISERR(sc) { do $system.Status.DisplayError(sc) continue }
        do st.%Execute().%Display()
        write !
    }
}

/// Для кожної машини рахуємо KmSinceService двома шляхами: KmSinceServiceGet() і SqlComputeCode
ClassMethod ShowCalculated() [ Private ]
{
    set rs = ##class(%SQL.Statement).%ExecDirect(, "SELECT ID, KmSinceService FROM Fleet.Vehicle")
    while rs.%Next() {
        set v = ##class(Fleet.Vehicle).%OpenId(rs.ID)
        set n = v.ServiceHistory.Count()
        write "   ", v.PlateNumber, ": пробіг ", v.Mileage, ", ТО ", n, " раз"
        if n write ", останнє ", $zdate(v.ServiceHistory.GetAt(n).ServiceDate, 3), " на ", v.ServiceHistory.GetAt(n).AtKm, " км"
        write " => після ТО ", v.KmSinceService, " (SQL ", rs.KmSinceService, ")", !
    }

    // вік водія рахується від сьогоднішньої дати, тому щодня може бути інший
    set drv = ##class(Fleet.Driver).%OpenId(1)
    write !, "   ", drv.FullName, ", нар. ", $zdate(drv.BirthDate, 3), " => Age ", drv.Age, !
    write "   нотатки: ", drv.Notes.Read(), !
}

ClassMethod Title(text As %String) [ Private ]
{
    write !, "=== ", text, " ===", !
}

}
