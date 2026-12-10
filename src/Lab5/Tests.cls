/// Юніт-тести моделі Fleet: створення, обов'язкові, унікальні й обмежені властивості, відношення, видалення.
/// Тести працюють з власними об'єктами (значення нижче) і прибирають їх за собою,
/// тому згенеровані Lab5.Main дані лишаються в БД.
Class Lab5.Tests Extends %UnitTest.TestCase
{

Parameter DEPOT = "Тестове депо";

Parameter PLATE1 = "ТЕ0001СТ";

Parameter PLATE2 = "ТЕ0002СТ";

Parameter LICENSE1 = "ТСТ000001";

Parameter LICENSE2 = "ТСТ000002";

Parameter ROUTE = "Т-1";

/// на випадок, якщо попередній запуск впав посередині і щось лишилось
Method OnBeforeAllTests() As %Status
{
    do ..Cleanup()
    quit $$$OK
}

Method OnAfterOneTest(testname As %String) As %Status
{
    do ..Cleanup()
    quit $$$OK
}

/// Видаляємо тестові об'єкти через унікальні індекси. Машини раніше за депо, інакше депо не видалиться
Method Cleanup()
{
    for plate = ..#PLATE1, ..#PLATE2 {
        if ##class(Fleet.Vehicle).PlateNumberIdxExists(plate, .id) do ##class(Fleet.Vehicle).%DeleteId(id)
    }
    if ##class(Fleet.Depot).NameIdxExists(..#DEPOT, .id) do ##class(Fleet.Depot).%DeleteId(id)
    for lic = ..#LICENSE1, ..#LICENSE2 {
        if ##class(Fleet.Driver).LicenseNumberIdxExists(lic, .id) do ##class(Fleet.Driver).%DeleteId(id)
    }
    if ##class(Fleet.Route).CodeIdxExists(..#ROUTE, .id) do ##class(Fleet.Route).%DeleteId(id)
}

/// 1. Створення об'єктів і читання їх назад з БД
Method TestCreateObjects()
{
    set depot = ..NewDepot()
    do $$$AssertTrue($isobject(depot), "Створено об'єкт депо")
    do $$$AssertStatusOK(depot.%Save(), "Депо з адресою і контактами збережено")
    set depotId = depot.%Id()
    do $$$AssertNotEquals(depotId, "", "Депо отримало ID")

    set bus = ..NewBus(..#PLATE1, depot)
    do ..AddService(bus, "2025-05-10", 30000)
    do $$$AssertStatusOK(bus.%Save(), "Автобус зі списком ТО і фото збережено")
    set busId = bus.%Id()

    set drv = ..NewDriver(..#LICENSE1)
    do drv.LicenseCategories.Insert("D")
    do drv.Notes.WriteLine("Тестовий водій")
    do $$$AssertStatusOK(drv.%Save(), "Водій зі списком категорій і нотатками збережено")
    set drvId = drv.%Id()

    // відпускаємо oref, щоб %OpenId прочитав з диска, а не повернув об'єкт з пам'яті
    kill depot, bus, drv
    set bus = ##class(Fleet.Bus).%OpenId(busId)
    do $$$AssertTrue($isobject(bus), "Автобус відкрито з БД")
    do $$$AssertEquals(bus.PlateNumber, ..#PLATE1, "Номер прочитано правильно")
    do $$$AssertEquals(bus.SeatCount, 40, "Власна властивість нащадка прочитана")
    do $$$AssertEquals(bus.Depot.Address.City, "Київ", "Вбудована адреса депо доступна через посилання")
    do $$$AssertEquals(bus.Depot.Contacts.GetAt("phone"), "+380440000000", "Масив контактів прочитано")
    do $$$AssertEquals(bus.ServiceHistory.Count(), 1, "Список ТО прочитано")
    do $$$AssertTrue(bus.Photo.Size > 0, "Фото (бінарний потік) збережено")
    set drv = ##class(Fleet.Driver).%OpenId(drvId)
    do $$$AssertEquals(drv.LicenseCategories.Count(), 2, "Список категорій прочитано")
    do $$$AssertEquals(drv.Notes.ReadLine(), "Тестовий водій", "Текстовий потік прочитано")
}

/// Обчислювані властивості: значення з геттера і з SQL однакові
Method TestCalculatedProperties()
{
    set bus = ..NewBus(..#PLATE1, "")
    set bus.Mileage = 50000
    do $$$AssertEquals(bus.KmSinceService, 50000, "Без ТО після обслуговування рахується весь пробіг")
    do ..AddService(bus, "2025-01-15", 30000)
    do ..AddService(bus, "2026-06-01", 42000)
    do $$$AssertEquals(bus.KmSinceService, 8000, "Рахується від останнього ТО: 50000 - 42000")
    do $$$AssertStatusOK(bus.%Save(), "Автобус збережено")
    do $$$AssertEquals(..SqlValue("SELECT KmSinceService FROM Fleet.Vehicle WHERE ID = ?", bus.%Id()), 8000, "SQL рахує так само")

    // день народження 1 січня, тож на будь-який день року рівно 30 повних років
    set drv = ..NewDriver(..#LICENSE1)
    set drv.BirthDate = $zdateh(($piece($zdate(+$horolog, 3), "-") - 30) _ "-01-01", 3)
    do $$$AssertEquals(drv.Age, 30, "Age рахується з дати народження")
    do $$$AssertStatusOK(drv.%Save(), "Водія збережено")
    do $$$AssertEquals(..SqlValue("SELECT Age FROM Fleet.Driver WHERE ID = ?", drv.%Id()), 30, "SQL рахує вік так само")
}

/// 2. Required: без обов'язкових властивостей об'єкт не зберігається
Method TestRequired()
{
    set depot = ##class(Fleet.Depot).%New()
    do $$$AssertStatusNotOK(depot.%Save(), "Депо без назви не зберігається")
    set depot.Name = ..#DEPOT
    do $$$AssertStatusOK(depot.%Save(), "З назвою зберігається")

    set car = ##class(Fleet.Car).%New()
    set car.Model = "Toyota Camry"
    do $$$AssertStatusNotOK(car.%Save(), "Машина без номера не зберігається")

    set drv = ##class(Fleet.Driver).%New()
    set drv.FullName = "Тестовий Водій Іванович"
    do $$$AssertStatusNotOK(drv.%Save(), "Водій без посвідчення не зберігається")
    set drv.LicenseNumber = ..#LICENSE1
    do $$$AssertStatusOK(drv.%Save(), "З посвідченням зберігається")

    set trip = ##class(Fleet.Trip).%New()
    set trip.TripNumber = "ТЕСТ-1"
    do $$$AssertStatusNotOK(trip.%Save(), "Рейс без дати не зберігається")
    do $$$AssertEquals(trip.%Id(), "", "І ID у нього не з'явився")
}

/// 2. Unique: другий об'єкт з тим самим значенням не зберігається
Method TestUnique()
{
    set depot = ..NewDepot()
    do $$$AssertStatusOK(depot.%Save(), "Перше депо збережено")
    set dup = ##class(Fleet.Depot).%New()
    set dup.Name = ..#DEPOT
    do $$$AssertStatusNotOK(dup.%Save(), "Друге депо з тією ж назвою не зберігається")

    set bus = ..NewBus(..#PLATE1, depot)
    do $$$AssertStatusOK(bus.%Save(), "Автобус збережено")
    // індекс у Vehicle, а всі нащадки в одному extent: номер унікальний серед усіх машин
    set car = ##class(Fleet.Car).%New()
    set car.PlateNumber = ..#PLATE1
    do $$$AssertStatusNotOK(car.%Save(), "Легковик з номером автобуса не зберігається")
    set car.PlateNumber = ..#PLATE2
    do $$$AssertStatusOK(car.%Save(), "З іншим номером зберігається")

    do $$$AssertStatusOK(..NewDriver(..#LICENSE1).%Save(), "Водія збережено")
    do $$$AssertStatusNotOK(..NewDriver(..#LICENSE1).%Save(), "Другий водій з тим самим посвідченням не зберігається")

    set route = ##class(Fleet.Route).%New()
    set route.Code = ..#ROUTE
    do $$$AssertStatusOK(route.%Save(), "Маршрут збережено")
    set route = ##class(Fleet.Route).%New()
    set route.Code = ..#ROUTE
    do $$$AssertStatusNotOK(route.%Save(), "Другий маршрут з тим самим кодом не зберігається")
}

/// 2. Обмеження параметрами типів: MINLEN, MAXVAL, MINVAL, VALUELIST
Method TestConstraints()
{
    set bus = ..NewBus("ТЕ001", "")
    do $$$AssertStatusNotOK(bus.%Save(), "Номер з 5 символів (MINLEN = 8)")
    set bus.PlateNumber = ..#PLATE1
    set bus.SeatCount = 200
    do $$$AssertStatusNotOK(bus.%Save(), "Автобус на 200 місць (MAXVAL = 120)")
    set bus.SeatCount = 120
    set bus.ManufactureYear = 1985
    do $$$AssertStatusNotOK(bus.%Save(), "Рік випуску 1985 (MINVAL = 1990)")
    set bus.ManufactureYear = 1990
    do $$$AssertStatusOK(bus.%Save(), "Граничні значення 120 місць і 1990 рік допустимі")

    set car = ##class(Fleet.Car).%New()
    set car.PlateNumber = ..#PLATE2
    set car.ComfortClass = "люкс"
    do $$$AssertStatusNotOK(car.%Save(), "Клас комфорту ""люкс"" (VALUELIST)")
    set car.ComfortClass = "бізнес"
    do $$$AssertStatusOK(car.%Save(), "Клас ""бізнес"" є у списку")

    set drv = ..NewDriver(..#LICENSE1)
    set drv.FullName = "Іван"
    do $$$AssertStatusNotOK(drv.%Save(), "ПІБ з 4 символів (MINLEN = 5)")

    set route = ##class(Fleet.Route).%New()
    set route.Code = ..#ROUTE
    set route.DistanceKm = 0
    do $$$AssertStatusNotOK(route.%Save(), "Маршрут довжиною 0 км (MINVAL = 0.1)")
}

/// 3. Заповнення відношень: другу сторону IRIS заповнює сама
Method TestRelationships()
{
    set depot = ..NewDepot()
    set bus1 = ..NewBus(..#PLATE1, depot)
    set bus2 = ..NewBus(..#PLATE2, depot)
    do $$$AssertEquals(depot.Vehicles.Count(), 2, "Після set bus.Depot машини самі з'явились у depot.Vehicles")
    // зберігаємо лише депо: %Save глибокий і запише обидві машини
    do $$$AssertStatusOK(depot.%Save(), "Депо разом з машинами збережено")
    do $$$AssertNotEquals(bus1.%Id(), "", "Машина отримала ID без окремого %Save")
    set depotId = depot.%Id()

    set route = ##class(Fleet.Route).%New()
    set route.Code = ..#ROUTE
    for i = 1:1:3 do route.Stops.Insert(..NewStop(i))
    do $$$AssertTrue(route.Stops.GetAt(1).Route = route, "Insert у children сам заповнив stop.Route")
    do $$$AssertStatusOK(route.%Save(), "Маршрут разом із зупинками збережено")
    set routeId = route.%Id()
    set stopId = route.Stops.GetAt(1).%Id()
    do $$$AssertEquals($piece(stopId, "||"), routeId, "ID зупинки починається з ID маршруту: " _ stopId)

    kill depot, bus1, bus2, route
    set depot = ##class(Fleet.Depot).%OpenId(depotId)
    do $$$AssertEquals(depot.Vehicles.Count(), 2, "З БД у депо 2 машини")
    do $$$AssertEquals(depot.Vehicles.GetAt(1).Depot.%Id(), depotId, "Машина посилається назад на своє депо")
    set route = ##class(Fleet.Route).%OpenId(routeId)
    do $$$AssertEquals(route.Stops.Count(), 3, "З БД у маршруту 3 зупинки")
}

/// 4. One-many: депо з машинами видалити не можна, спершу треба прибрати машини
Method TestDeleteWithMany()
{
    set depot = ..NewDepot()
    set bus1 = ..NewBus(..#PLATE1, depot)
    set bus2 = ..NewBus(..#PLATE2, depot)
    do $$$AssertStatusOK(depot.%Save(), "Депо з 2 машинами збережено")
    set depotId = depot.%Id(), id1 = bus1.%Id(), id2 = bus2.%Id()
    kill depot, bus1, bus2

    set sc = ##class(Fleet.Depot).%DeleteId(depotId)
    do $$$AssertStatusNotOK(sc, "Депо з машинами не видаляється: " _ $system.Status.GetErrorText(sc))
    do $$$AssertTrue(##class(Fleet.Depot).%ExistsId(depotId), "Депо лишилось у БД")
    do $$$AssertTrue(##class(Fleet.Vehicle).%ExistsId(id1), "Машини теж на місці")

    do $$$AssertStatusOK(##class(Fleet.Vehicle).%DeleteId(id1), "Першу машину видалено")
    do $$$AssertStatusOK(##class(Fleet.Vehicle).%DeleteId(id2), "Другу машину видалено")
    do $$$AssertStatusOK(##class(Fleet.Depot).%DeleteId(depotId), "Порожнє депо видаляється")
    do $$$AssertNotTrue(##class(Fleet.Depot).%ExistsId(depotId), "Депо більше немає")
}

/// 4. Parent-children: разом з маршрутом зникають усі його зупинки
Method TestDeleteWithChildren()
{
    set route = ##class(Fleet.Route).%New()
    set route.Code = ..#ROUTE
    for i = 1:1:3 do route.Stops.Insert(..NewStop(i))
    do $$$AssertStatusOK(route.%Save(), "Маршрут з 3 зупинками збережено")
    set routeId = route.%Id()
    for i = 1:1:3 set stopId(i) = route.Stops.GetAt(i).%Id()
    kill route

    do $$$AssertStatusOK(##class(Fleet.Route).%DeleteId(routeId), "Маршрут видалено")
    do $$$AssertNotTrue(##class(Fleet.Route).%ExistsId(routeId), "Маршруту немає")
    for i = 1:1:3 {
        do $$$AssertNotTrue(##class(Fleet.RouteStop).%ExistsId(stopId(i)), "Зупинку " _ stopId(i) _ " видалено каскадом")
    }
}

/// 5. Видалення звичайного об'єкта
Method TestDelete()
{
    set mentor = ..NewDriver(..#LICENSE1)
    do $$$AssertStatusOK(mentor.%Save(), "Наставника збережено")
    set student = ..NewDriver(..#LICENSE2)
    set student.Mentor = mentor
    do $$$AssertStatusOK(student.%Save(), "Учня з посиланням на наставника збережено")
    set mentorId = mentor.%Id(), studentId = student.%Id()
    kill mentor, student

    do $$$AssertStatusOK(##class(Fleet.Driver).%DeleteId(mentorId), "Наставника видалено")
    do $$$AssertNotTrue(##class(Fleet.Driver).%ExistsId(mentorId), "У БД його немає")
    do $$$AssertEquals(##class(Fleet.Driver).%OpenId(mentorId), "", "%OpenId повертає порожній oref")
    do $$$AssertStatusNotOK(##class(Fleet.Driver).%DeleteId(mentorId), "Повторно видалити не можна")
    do $$$AssertNotTrue(##class(Fleet.Driver).LicenseNumberIdxExists(..#LICENSE1), "Запис з унікального індексу теж прибрано")

    // на відміну від відношення, звичайне посилання видаленню не заважає: у учня лишився ID неіснуючого водія
    set student = ##class(Fleet.Driver).%OpenId(studentId)
    do $$$AssertEquals(student.MentorGetObjectId(), mentorId, "В учня лишився старий ID наставника")
    do $$$AssertNotTrue($isobject(student.Mentor), "Але відкрити наставника вже не можна")
}

Method NewDepot() As Fleet.Depot
{
    set d = ##class(Fleet.Depot).%New()
    set d.Name = ..#DEPOT
    set d.Address.City = "Київ"
    set d.Address.Street = "вул. Тестова"
    do d.Contacts.SetAt("+380440000000", "phone")
    quit d
}

Method NewBus(plate As %String, depot As Fleet.Depot) As Fleet.Bus
{
    set b = ##class(Fleet.Bus).%New()
    set b.PlateNumber = plate
    set b.Model = "Електрон А185"
    set b.SeatCount = 40
    set b.Depot = depot
    do b.Photo.Write(##class(Fleet.PopUtils).PhotoBytes())
    quit b
}

Method NewDriver(license As %String) As Fleet.Driver
{
    set d = ##class(Fleet.Driver).%New()
    set d.FullName = "Тестовий Водій " _ license
    set d.LicenseNumber = license
    set d.BirthDate = $zdateh("1990-05-05", 3)
    do d.LicenseCategories.Insert("B")
    quit d
}

Method NewStop(no As %Integer) As Fleet.RouteStop
{
    set s = ##class(Fleet.RouteStop).%New()
    set s.Name = "Тестова зупинка " _ no
    set s.OrderNo = no
    quit s
}

Method AddService(v As Fleet.Vehicle, date As %String, km As %Integer)
{
    set rec = ##class(Fleet.ServiceRecord).%New()
    set rec.ServiceDate = $zdateh(date, 3)
    set rec.AtKm = km
    set rec.Description = "Тестове ТО"
    do v.ServiceHistory.Insert(rec)
}

/// одне значення першої колонки запиту з одним параметром
Method SqlValue(sql As %String, param) As %String
{
    set rs = ##class(%SQL.Statement).%ExecDirect(, sql, param)
    quit:'rs.%Next() ""
    quit rs.%GetData(1)
}

}
