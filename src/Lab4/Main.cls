/// Лаба 4: створюємо об'єкти класів пакета Fleet і зберігаємо їх у БД.
/// Запуск: do ##class(Lab4.Main).Run()
Class Lab4.Main Extends %RegisteredObject
{

ClassMethod Run()
{
    set oldIO = ##class(%SYS.NLS.Device).SetIO("UTF8")

    do ..Clear()
    do ..Title("1. Депо (вбудована адреса, масив контактів)")
    do ..CreateDepots(.depot)
    do ..Title("2. Машини (Bus, Truck, Car, список ТО, фото, one-many з депо)")
    do ..CreateVehicles(.depot, .veh)
    do ..Title("3. Водії (список категорій, наставник, нотатки)")
    do ..CreateDrivers(.drv)
    do ..Title("4. Маршрути із зупинками (parent-children)")
    do ..CreateRoutes(.route)
    do ..Title("5. Рейси (посилання на машину, водія, маршрут)")
    do ..CreateTrips(.veh, .drv, .route)
    do ..Title("6. Порушення обмежень, ці об'єкти не мають зберегтись")
    do ..DemoConstraints()
    // відпускаємо всі oref, інакше %OpenId поверне той самий об'єкт з пам'яті, а не прочитає з БД
    kill depot, veh, drv, route
    do ..Title("7. Читаємо з БД через %OpenId")
    do ..ShowFromDb()
    do ..Title("8. Ті самі дані як SQL-таблиці")
    do ..ShowTables()

    do ##class(%SYS.NLS.Device).SetIO(oldIO)
}

/// Чистимо дані, щоб повторний запуск не впав на Unique, а ID знову йшли з 1.
/// Другий параметр 1, інакше потоки (фото, нотатки) лишаються в БД.
ClassMethod Clear() [ Private ]
{
    for cls = "Trip", "RouteStop", "Route", "Driver", "Vehicle", "Depot" {
        do $classmethod("Fleet." _ cls, "%KillExtent", 1, 1)
    }
    write "Старі дані видалено", !
}

ClassMethod CreateDepots(Output depot) [ Private ]
{
    set d = ##class(Fleet.Depot).%New()
    set d.Name = "Автопарк №1 Борщагівка"
    // вбудований об'єкт заповнюємо каскадною крапкою, %New для Address не потрібен
    set d.Address.City = "Київ"
    set d.Address.Street = "вул. Борщагівська"
    set d.Address.Building = "154А"
    do d.Contacts.SetAt("+380442223344", "phone")
    do d.Contacts.SetAt("park1@fleet.ua", "email")
    do d.Contacts.SetAt("Олена Ковальчук", "dispatcher")
    do ..Save(d, d.Name)
    set depot(1) = d

    // другий спосіб: окремий об'єкт адреси і присвоєння oref
    set addr = ##class(Fleet.Address).%New()
    set addr.City = "Київ"
    set addr.Street = "вул. Бориспільська"
    set addr.Building = "9"
    set d = ##class(Fleet.Depot).%New()
    set d.Name = "Автопарк №2 Дарниця"
    set d.Address = addr
    do d.Contacts.SetAt("+380445556677", "phone")
    do d.Contacts.SetAt("park2@fleet.ua", "email")
    do d.Contacts.SetAt("Ігор Мельник", "dispatcher")
    do ..Save(d, d.Name)
    set depot(2) = d
}

ClassMethod CreateVehicles(ByRef depot, Output veh) [ Private ]
{
    set v = ##class(Fleet.Bus).%New()
    do ..FillVehicle(v, "АА1234ВС", "Електрон А185", 2021, 184500, depot(1))
    set v.SeatCount = 100
    set v.IsLowFloor = 1
    do ..AddService(v, "2026-03-14", 150000, "Планове ТО-2, заміна мастила і фільтрів")
    do ..AddService(v, "2026-09-02", 175000, "Заміна гальмівних колодок")
    do ..Save(v, "автобус " _ v.PlateNumber)
    set veh("bus1") = v

    set v = ##class(Fleet.Bus).%New()
    do ..FillVehicle(v, "АА5678КА", "Богдан А092", 2012, 512300, depot(1))
    set v.SeatCount = 40
    set v.IsLowFloor = 0
    do ..AddService(v, "2026-05-20", 500000, "Капремонт двигуна")
    do ..Save(v, "автобус " _ v.PlateNumber)
    set veh("bus2") = v

    set v = ##class(Fleet.Truck).%New()
    do ..FillVehicle(v, "АІ4321ВК", "МАЗ-6312", 2017, 342000, depot(2))
    set v.MaxLoadTons = 20
    do v.AllowedCargo.Insert("будматеріали")
    do v.AllowedCargo.Insert("палети")
    do v.AllowedCargo.Insert("сипучі вантажі")
    do ..AddService(v, "2026-06-11", 330000, "Заміна шин заднього моста")
    do ..Save(v, "вантажівка " _ v.PlateNumber)
    set veh("truck1") = v

    set v = ##class(Fleet.Truck).%New()
    do ..FillVehicle(v, "АІ8765ОМ", "Iveco Daily", 2020, 128700, depot(2))
    set v.MaxLoadTons = 3.5
    do v.AllowedCargo.Insert("запчастини")
    do v.AllowedCargo.Insert("пошта")
    do ..AddService(v, "2026-08-25", 120000, "ТО-1, діагностика ходової")
    do ..Save(v, "вантажівка " _ v.PlateNumber)
    set veh("truck2") = v

    set v = ##class(Fleet.Car).%New()
    do ..FillVehicle(v, "АА0001ТК", "Toyota Camry", 2023, 45200, depot(1))
    set v.ComfortClass = "бізнес"
    do ..AddService(v, "2026-10-01", 45000, "Сезонна заміна шин")
    do ..Save(v, "легковик " _ v.PlateNumber)
    set veh("car1") = v

    set v = ##class(Fleet.Car).%New()
    do ..FillVehicle(v, "АІ2468ЕН", "Renault Logan", 2018, 236900, depot(2))
    set v.ComfortClass = "економ"
    do ..AddService(v, "2026-07-15", 230000, "Заміна ременя ГРМ")
    do ..Save(v, "легковик " _ v.PlateNumber)
    set veh("car2") = v
}

/// Спільні для всіх машин властивості
ClassMethod FillVehicle(v As Fleet.Vehicle, plate, model, year, km, depot As Fleet.Depot) [ Private ]
{
    set v.PlateNumber = plate
    set v.Model = model
    set v.ManufactureYear = year
    set v.Mileage = km
    // відношення з боку "one" ставимо як звичайне посилання, у depot.Vehicles машина додасться сама
    set v.Depot = depot
    do v.Photo.Write(..PhotoBytes())
}

/// До списку вбудованих об'єктів додаємо oref нового ServiceRecord
ClassMethod AddService(v As Fleet.Vehicle, date, km, text) [ Private ]
{
    set rec = ##class(Fleet.ServiceRecord).%New()
    set rec.ServiceDate = $zdateh(date, 3)
    set rec.AtKm = km
    set rec.Description = text
    do v.ServiceHistory.Insert(rec)
}

/// Справжній PNG 1x1 як заглушка фото, щоб у бінарному потоці лежала картинка, а не текст
ClassMethod PhotoBytes() As %String [ Private ]
{
    quit $system.Encryption.Base64Decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")
}

ClassMethod CreateDrivers(Output drv) [ Private ]
{
    // спершу найдосвідченіший, він наставник для інших, тому без наставника
    set d = ##class(Fleet.Driver).%New()
    set d.FullName = "Шевчук Олег Петрович"
    set d.LicenseNumber = "ВХМ112233"
    set d.BirthDate = $zdateh("1968-01-20", 3)
    do d.LicenseCategories.Insert("B")
    do d.LicenseCategories.Insert("C")
    do d.LicenseCategories.Insert("CE")
    do d.LicenseCategories.Insert("D")
    do d.Notes.WriteLine("Стаж 35 років, жодного ДТП.")
    do d.Notes.WriteLine("Старший водій-наставник автопарку №2.")
    do ..Save(d, d.FullName)
    set drv(1) = d

    set d = ##class(Fleet.Driver).%New()
    set d.FullName = "Петренко Іван Миколайович"
    set d.LicenseNumber = "ВХА123456"
    set d.BirthDate = $zdateh("1985-04-12", 3)
    do d.LicenseCategories.Insert("B")
    do d.LicenseCategories.Insert("D")
    set d.Mentor = drv(1)
    do d.Notes.WriteLine("Працює на міських автобусних маршрутах.")
    do d.Notes.WriteLine("Пройшов курс водіння електробуса.")
    do ..Save(d, d.FullName)
    set drv(2) = d

    // посилання можна поставити і через ID збереженого об'єкта
    set d = ##class(Fleet.Driver).%New()
    set d.FullName = "Коваль Андрій Сергійович"
    set d.LicenseNumber = "ВХК654321"
    set d.BirthDate = $zdateh("2000-09-03", 3)
    do d.LicenseCategories.Insert("B")
    do d.LicenseCategories.Insert("C")
    do d.MentorSetObjectId(drv(2).%Id())
    do d.Notes.WriteLine("Молодий водій, випробувальний термін до 2027-03-01.")
    do ..Save(d, d.FullName)
    set drv(3) = d
}

ClassMethod CreateRoutes(Output route) [ Private ]
{
    set r = ##class(Fleet.Route).%New()
    set r.Code = "А-18"
    set r.Name = "Борщагівка - Вокзальна"
    set r.DistanceKm = 14.6
    do ..AddStop(r, 1, "ст. м. Борщагівська", 0)
    do ..AddStop(r, 2, "вул. Гната Юри", 9)
    do ..AddStop(r, 3, "пл. Галицька", 22)
    do ..AddStop(r, 4, "Залізничний вокзал", 31)
    // разом з маршрутом зберігаються і всі його зупинки
    do ..Save(r, "маршрут " _ r.Code _ ", зупинок: " _ r.Stops.Count())
    set route(1) = r

    set r = ##class(Fleet.Route).%New()
    set r.Code = "В-3"
    set r.Name = "Склад Дарниця - Бровари"
    set r.DistanceKm = 24.3
    do ..AddStop(r, 1, "Склад Дарниця", 0)
    do ..AddStop(r, 2, "Термінал Нова пошта, Бориспільська", 15)
    do ..AddStop(r, 3, "Бровари, Промзона", 40)
    do ..Save(r, "маршрут " _ r.Code _ ", зупинок: " _ r.Stops.Count())
    set route(2) = r
}

/// Children поводяться як список: Insert у Stops сам заповнює stop.Route
ClassMethod AddStop(r As Fleet.Route, no, name, minutes) [ Private ]
{
    set stop = ##class(Fleet.RouteStop).%New()
    set stop.OrderNo = no
    set stop.Name = name
    set stop.MinutesFromStart = minutes
    do r.Stops.Insert(stop)
}

ClassMethod CreateTrips(ByRef veh, ByRef drv, ByRef route) [ Private ]
{
    do ..NewTrip("2026-1201-01", "2026-12-01", "виконано", 14.8, veh("bus1"), drv(2), route(1))
    do ..NewTrip("2026-1201-02", "2026-12-01", "виконано", 24.9, veh("truck1"), drv(1), route(2))
    do ..NewTrip("2026-1209-01", "2026-12-09", "скасовано", 0, veh("truck2"), drv(3), route(2))
    do ..NewTrip("2026-1215-01", "2026-12-15", "заплановано", 0, veh("bus2"), drv(2), route(1))
}

ClassMethod NewTrip(num, date, status, km, v, d, r) [ Private ]
{
    set t = ##class(Fleet.Trip).%New()
    set t.TripNumber = num
    set t.TripDate = $zdateh(date, 3)
    set t.Status = status
    set t.ActualKm = km
    set t.Vehicle = v
    set t.Driver = d
    set t.Route = r
    do ..Save(t, "рейс " _ num _ " (" _ status _ ")")
}

/// Кожен %Save має повернути помилку, тому й ID нових об'єктів не з'являться
ClassMethod DemoConstraints() [ Private ]
{
    write "Unique: легковик з номером автобуса АА1234ВС", !
    set c = ##class(Fleet.Car).%New()
    set c.PlateNumber = "АА1234ВС"
    do ..Save(c, "дубль номера")

    write "Required: водій без ПІБ і посвідчення", !
    set d = ##class(Fleet.Driver).%New()
    set d.BirthDate = $zdateh("1990-01-01", 3)
    do ..Save(d, "водій без ПІБ")

    write "MAXVAL: автобус на 200 місць", !
    set b = ##class(Fleet.Bus).%New()
    set b.PlateNumber = "АА9999ВВ"
    set b.SeatCount = 200
    do ..Save(b, "автобус на 200 місць")

    write "MINLEN: номер з 5 символів", !
    set b = ##class(Fleet.Bus).%New()
    set b.PlateNumber = "АА123"
    do ..Save(b, "короткий номер")

    write "VALUELIST: клас комфорту ""люкс""", !
    set c = ##class(Fleet.Car).%New()
    set c.PlateNumber = "АА7777ВВ"
    set c.ComfortClass = "люкс"
    do ..Save(c, "легковик люкс")
}

/// Відкриваємо об'єкти заново з диска, нічого з пам'яті не беремо
ClassMethod ShowFromDb() [ Private ]
{
    set d = ##class(Fleet.Depot).%OpenId(1)
    write d.Name, ", ", d.Address.City, ", ", d.Address.Street, " ", d.Address.Building, !
    set key = ""
    for {
        set val = d.Contacts.GetNext(.key)
        quit:key=""
        write "   ", key, ": ", val, !
    }
    write "   машин у депо: ", d.Vehicles.Count(), !
    for i = 1:1:d.Vehicles.Count() {
        set v = d.Vehicles.GetAt(i)
        write "   - ", v.%ClassName(), " ", v.PlateNumber, " ", v.Model, ", фото ", v.Photo.Size, " байт", !
    }

    set v = ##class(Fleet.Truck).%OpenId(3)
    write !, v.Model, " вантажі: "
    for i = 1:1:v.AllowedCargo.Count() write v.AllowedCargo.GetAt(i), "; "
    set rec = v.ServiceHistory.GetAt(1)
    write !, "   ТО ", $zdate(rec.ServiceDate, 4), " на ", rec.AtKm, " км: ", rec.Description, !

    set drv = ##class(Fleet.Driver).%OpenId(3)
    write !, drv.FullName, ", ", drv.Age, " р., категорії: "
    for i = 1:1:drv.LicenseCategories.Count() write drv.LicenseCategories.GetAt(i), " "
    write !, "   наставник: ", drv.Mentor.FullName, ", його наставник: ", drv.Mentor.Mentor.FullName, !
    set drv = ##class(Fleet.Driver).%OpenId(1)
    write drv.FullName, ", нотатки:", !
    // у підручнику тут "While stream.AtEnd", без заперечення цикл не виконається
    while 'drv.Notes.AtEnd {
        write "   ", drv.Notes.ReadLine(), !
    }

    set r = ##class(Fleet.Route).%OpenId(1)
    write !, "Маршрут ", r.Code, " ", r.Name, ", ", r.DistanceKm, " км", !
    for i = 1:1:r.Stops.Count() {
        set s = r.Stops.GetAt(i)
        write "   ", s.OrderNo, ". ", s.Name, " (+", s.MinutesFromStart, " хв), ID ", s.%Id(), !
    }

    // з Lab6 номер рейсу це IdKey, тому ID рядковий
    set t = ##class(Fleet.Trip).%OpenId("2026-1201-01")
    write !, "Рейс ", t.TripNumber, " ", $zdate(t.TripDate, 4), ": ", t.Vehicle.Model
    write ", водій ", t.Driver.FullName, ", маршрут ", t.Route.Code, ", ", t.ActualKm, " км", !
}

/// Persistent-класи після компіляції одразу стають таблицями
ClassMethod ShowTables() [ Private ]
{
    set q($i(q)) = "SELECT ID, Name, Address_City, Address_Street FROM Fleet.Depot"
    set q($i(q)) = "SELECT Depot, element_key, Contacts FROM Fleet.Depot_Contacts"
    set q($i(q)) = "SELECT ID, PlateNumber, Model, ManufactureYear, Mileage, Depot FROM Fleet.Vehicle"
    set q($i(q)) = "SELECT ID, PlateNumber, SeatCount, IsLowFloor FROM Fleet.Bus"
    set q($i(q)) = "SELECT ID, FullName, BirthDate, Age, Mentor FROM Fleet.Driver"
    set q($i(q)) = "SELECT ID, Route, OrderNo, Name FROM Fleet.RouteStop"
    set q($i(q)) = "SELECT ID, TripNumber, TripDate, Status, ActualKm, Vehicle, Driver, Route FROM Fleet.Trip"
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

ClassMethod Save(obj, what As %String) [ Private ]
{
    set sc = obj.%Save()
    if $$$ISOK(sc) {
        write "   + ", what, ", ID ", obj.%Id(), !
    } else {
        write "   - ", what, ": ", $system.Status.GetErrorText(sc), !
    }
}

ClassMethod Title(text As %String) [ Private ]
{
    write !, "=== ", text, " ===", !
}

}
