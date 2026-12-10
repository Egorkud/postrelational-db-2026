/// Лаба 6: запити в класах, динамічний і вбудований SQL, оператор ->, тригер, IdKey.
/// Дані створює Lab4.Main.Run(), тому спершу scripts/lab4_run.sh (lab6_run.sh робить це сам)
Class Lab6.Main Extends %RegisteredObject
{

ClassMethod Run()
{
    set oldIO = ##class(%SYS.NLS.Device).SetIO("UTF8")

    do ..Title("1. IdKey: як рейси лежать у глобалах")
    do ..ShowIdKey()
    do ..Title("2. Запити класів (%SQLQuery і %Query)")
    do ..ShowClassQueries()
    do ..Title("3. Запит класу через %ResultSet")
    do ..ShowResultSet()
    do ..Title("4. Динамічний SQL: Trip.Search()")
    do ..ShowSearch()
    do ..Title("5. Вбудований SQL: простий і курсор")
    do ..ShowEmbedded()
    do ..Title("6. Тригер Trip.LogStatus")
    do ..ShowTrigger()

    do ##class(%SYS.NLS.Device).SetIO(oldIO)
}

ClassMethod ShowIdKey() [ Private ]
{
    write "^Fleet.TripD (ID = номер рейсу):", !
    set id = ""
    for {
        set id = $order(^Fleet.TripD(id)) quit:id=""
        write "   ^Fleet.TripD(""", id, """) = ", $listtostring(^Fleet.TripD(id), ", "), !
    }
    // індекс TripNumberIdx тепер і є ключем даних, окремих вузлів немає
    write "^Fleet.TripI визначений: ", $select($data(^Fleet.TripI): "так", 1: "ні, окремого індексу немає"), !
    set t = ##class(Fleet.Trip).%OpenId("2026-1201-01")
    write "%OpenId(""2026-1201-01""): ", t.Status, ", ", t.ActualKm, " км, ID = ", t.%Id(), !
}

/// %PrepareClassQuery запускає запит класу так само, як звичайний SQL
ClassMethod ShowClassQueries() [ Private ]
{
    do ..RunQuery("Fleet.Depot", "ByCity", "Київ")
    do ..RunQuery("Fleet.Address", "CityStats")
    do ..RunQuery("Fleet.Vehicle", "ByDepot", "Автопарк №1 Борщагівка")
    do ..RunQuery("Fleet.Vehicle", "NeedService", 5000)
    do ..RunQuery("Fleet.Bus", "LowFloor", 50)
    do ..RunQuery("Fleet.Truck", "ForLoad", 5)
    do ..RunQuery("Fleet.Car", "ByComfort", "бізнес")
    do ..RunQuery("Fleet.ServiceRecord", "ByPlate", "АА1234ВС")
    do ..RunQuery("Fleet.Driver", "WithMentor")
    do ..RunQuery("Fleet.Route", "Summary")
    do ..RunQuery("Fleet.RouteStop", "ByRoute", "А-18")
    do ..RunQuery("Fleet.Trip", "ByPeriod", $zdateh("2026-12-01", 3), $zdateh("2026-12-10", 3))
}

ClassMethod RunQuery(class As %String, query As %String, args...) [ Private ]
{
    write !, class, ":", query, "(", $select($get(args): $get(args(1)) _ $select(args>1: ", " _ $get(args(2)), 1: ""), 1: ""), ")", !
    // режим 1 (ODBC): дати як 2026-12-01
    set st = ##class(%SQL.Statement).%New(1)
    set sc = st.%PrepareClassQuery(class, query)
    if $$$ISERR(sc) { do $system.Status.DisplayError(sc) quit }
    do st.%Execute(args...).%Display()
    write !
}

/// старіший спосіб з підручника: %ResultSet з іменем "Клас:Запит", значення через Data("колонка")
ClassMethod ShowResultSet() [ Private ]
{
    set rs = ##class(%ResultSet).%New("Fleet.Vehicle:NeedService")
    set sc = rs.Execute(10000)
    write "Пробіг після ТО від 10000 км, колонок ", rs.GetColumnCount(), ":", !
    while rs.Next() {
        write "   ", rs.Data("Plate"), " ", rs.Data("Model"), ": ", rs.Data("KmSinceService"), " км", !
    }
    do rs.Close()
}

ClassMethod ShowSearch() [ Private ]
{
    write "Усі рейси:", !
    set n = ##class(Fleet.Trip).Search()
    write "   знайдено: ", n, !!
    write "Виконані рейси водія Шевчук:", !
    set n = ##class(Fleet.Trip).Search("виконано", "Шевчук")
    write "   знайдено: ", n, !!
    write "Рейси від 20 км:", !
    set n = ##class(Fleet.Trip).Search(, , 20)
    write "   знайдено: ", n, !
}

ClassMethod ShowEmbedded() [ Private ]
{
    for i = 1, 2 {
        set d = ##class(Fleet.Depot).%OpenId(i)
        write d.Name, ": машин ", d.VehicleCount(), !
    }
    &sql(SELECT ID INTO :drvId FROM Fleet.Driver WHERE LicenseNumber = 'ВХА123456')
    set drv = ##class(Fleet.Driver).%OpenId(drvId)
    write !, "Рейси водія ", drv.FullName, " (курсор):", !
    set total = drv.PrintTrips()
    write "   разом: ", total, " км", !
}

/// Тригер спрацьовує і від SQL UPDATE, і від %Save() об'єкта
ClassMethod ShowTrigger() [ Private ]
{
    kill ^Fleet.TripLog
    set num = "2026-1215-01"
    &sql(SELECT Vehicle, Vehicle->PlateNumber, Vehicle->Mileage INTO :vid, :plate, :before FROM Fleet.Trip WHERE TripNumber = :num)
    write "Рейс ", num, ", машина ", plate, ", пробіг до: ", before, !

    // 1) через SQL: Trip.Complete робить вбудований UPDATE
    write "Trip.Complete(""", num, """, 15.2), SQLCODE = ", ##class(Fleet.Trip).Complete(num, 15.2), !
    &sql(SELECT Mileage INTO :after FROM Fleet.Vehicle WHERE ID = :vid)
    write "Пробіг після: ", after, " (+", after - before, ")", !

    // 2) через об'єкт: скасований рейс знову планується, пробіг не змінюється, але запис у журналі є
    set t = ##class(Fleet.Trip).%OpenId("2026-1209-01")
    set t.Status = "заплановано"
    write "%Save() рейсу 2026-1209-01: ", $select($$$ISOK(t.%Save()): "ок", 1: "помилка"), !

    // 3) номер, якого немає: UPDATE нічого не знайшов, тригер не спрацював
    write "Trip.Complete(""2099-0101-01"", 5), SQLCODE = ", ##class(Fleet.Trip).Complete("2099-0101-01", 5), !

    write !, "Журнал ^Fleet.TripLog:", !
    for i = 1:1:$get(^Fleet.TripLog) {
        set rec = ^Fleet.TripLog(i)
        write "   ", $list(rec, 4), "  ", $list(rec, 1), ": ", $list(rec, 2), " -> ", $list(rec, 3), !
    }
}

ClassMethod Title(text As %String) [ Private ]
{
    write !, "=== ", text, " ===", !
}

}
