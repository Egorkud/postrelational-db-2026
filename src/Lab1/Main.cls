/// Запуск: do ##class(Lab1.Main).Run()
Class Lab1.Main Extends %RegisteredObject
{

ClassMethod Run()
{
    // термінал за замовчуванням у RAW і замість кирилиці друкує "?"
    set oldIO = ##class(%SYS.NLS.Device).SetIO("UTF8")

    set depot = ..CreateFleet()
    do ..DemoAbstract()
    do ..DemoPolymorphism(depot)
    do ..DemoEncapsulation(depot)
    do ..DemoOverloading(depot)
    do ..DemoTrips(depot)

    do ##class(%SYS.NLS.Device).SetIO(oldIO)
}

/// Створюємо автопарк, машини, водіїв і маршрути
ClassMethod CreateFleet() As Lab1.Depot [ Private ]
{
    do ..Title("1. Створюємо автопарк")

    set addr = ##class(Lab1.Address).%New()
    set addr.City = "Київ"
    set addr.Street = "вул. Борщагівська"
    set addr.Building = "154А"

    set depot = ##class(Lab1.Depot).%New()
    set depot.Name = "Західний"
    set depot.Address = addr
    do depot.SetContact("диспетчер", "+380441112233")
    do depot.SetContact("механік", "+380501234567")
    do depot.SetContact("бухгалтерія", "+380449998877")

    // конструктор з усіма 4 аргументами
    set bus = ##class(Lab1.Bus).%New("AA1234BH", "Богдан А092", 2015, 12)
    set bus.SeatCount = 45
    set bus.IsLowFloor = 1

    set truck = ##class(Lab1.Truck).%New("AI5678KP", "MAN TGS", 2019, 18)
    set truck.MaxLoadTons = 12
    do truck.AllowedCargo.Insert("зерно")
    do truck.AllowedCargo.Insert("будматеріали")
    do truck.AllowedCargo.Insert("меблі")

    set car = ##class(Lab1.Car).%New("KA0777AA", "Toyota Camry", 2022, 9)
    set car.ComfortClass = "бізнес"

    // три машини одним викликом
    do depot.AddVehicles(bus, truck, car)

    set d1 = ##class(Lab1.Driver).%New()
    set d1.FullName = "Петренко Іван"
    set d1.LicenseNumber = "BXO123456"
    set d1.ExperienceYears = 15
    do d1.AddCategories("B", "C", "D")
    do depot.HireDriver(d1)

    set d2 = ##class(Lab1.Driver).%New()
    set d2.FullName = "Коваль Олена"
    set d2.LicenseNumber = "KAO654321"
    set d2.ExperienceYears = 4
    do d2.AddCategories("b")
    do depot.HireDriver(d2)

    set r1 = ##class(Lab1.Route).%New()
    set r1.Code = "R-12"
    set r1.Name = "Київ - Житомир"
    set r1.DistanceKm = 140
    do r1.AddStops("Київ, АС Дачна", "Макарів", "Коростишів", "Житомир, АС")
    do depot.Routes.Insert(r1)

    set r2 = ##class(Lab1.Route).%New()
    set r2.Code = "R-31"
    set r2.Name = "Київ - Біла Церква"
    set r2.DistanceKm = 85
    do r2.AddStops("Київ, Видубичі", "Біла Церква")
    do depot.Routes.Insert(r2)

    write "Машин: ", depot.Vehicles.Count(), ", водіїв: ", depot.Drivers.Count(), !
    write "Контакти:", !
    do depot.PrintContacts()
    write "Водії:", !
    for i = 1:1:depot.Drivers.Count() write "  ", depot.Drivers.GetAt(i).Describe(), !
    write "Маршрути:", !
    for i = 1:1:depot.Routes.Count() write "  ", depot.Routes.GetAt(i).Describe(), !
    quit depot
}

/// Абстрактний клас не можна створити напряму
ClassMethod DemoAbstract() [ Private ]
{
    do ..Title("2. Абстрактний клас")
    try {
        set v = ##class(Lab1.Vehicle).%New("XX0000XX", "Щось")
        write "Несподівано створився об'єкт: ", v, !
    } catch ex {
        write "Lab1.Vehicle створити не вийшло: ", ex.DisplayString(), !
    }
}

/// Той самий виклик, різна поведінка
ClassMethod DemoPolymorphism(depot As Lab1.Depot) [ Private ]
{
    do ..Title("3. Поліморфізм")
    do depot.PrintFleetReport(100)

    write !, "Хто на чому може їздити:", !
    for i = 1:1:depot.Drivers.Count() {
        set d = depot.Drivers.GetAt(i)
        for j = 1:1:depot.Vehicles.Count() {
            set v = depot.Vehicles.GetAt(j)
            write "  ", d.FullName, " -> ", v.Model, ": ", $select(d.CanDrive(v): "так", 1: "ні"), !
        }
    }
}

/// Приватні дані змінюються лише через публічні методи
ClassMethod DemoEncapsulation(depot As Lab1.Depot) [ Private ]
{
    do ..Title("4. Інкапсуляція")
    set car = depot.FindVehicle("KA0777AA")
    write "Знайшли за номером: ", car.Model, ", вік ", car.GetAge(), " р.", !

    do car.AddMileage(6000)
    do car.AddMileage(4500)
    write "Пробіг через GetMileage(): ", car.GetMileage(), " км", !
    write "Історія ТО: ", car.GetServiceHistory(), !

    set sc = car.AddMileage(-300)
    write "AddMileage(-300): ", $system.Status.GetErrorText(sc), !

    try {
        write car.Mileage, !
    } catch ex {
        write "car.Mileage напряму: ", ex.DisplayString(), !
    }
    try {
        do car.LogService("скрутили пробіг")
    } catch ex {
        write "car.LogService() напряму: ", ex.DisplayString(), !
    }

    set d2 = depot.Drivers.GetAt(2)
    do d2.AddPenalty(4)
    write d2.FullName, ": штрафних балів ", d2.GetPenaltyPoints(), ", відсторонена: ", $select(d2.IsSuspended(): "так", 1: "ні"), !
}

/// Один метод, різна кількість аргументів
ClassMethod DemoOverloading(depot As Lab1.Depot) [ Private ]
{
    do ..Title("5. Перевантаження (необов'язкові аргументи і args...)")

    // %New з 2 аргументами: рік поточний, тариф 10 грн/км
    set spare = ##class(Lab1.Car).%New("KA0001KA", "Skoda Fabia")
    write "%New з 2 аргументами: ", spare.Describe(), ", тариф ", spare.BaseRatePerKm, " грн/км", !
    do depot.AddVehicles(spare)
    write "Тепер машин у парку: ", depot.Vehicles.Count(), !

    set d2 = depot.Drivers.GetAt(2)
    do d2.AddCategories("C", "D")
    write "Після AddCategories(""C"",""D""): ", d2.Describe(), !

    set truck = depot.FindVehicle("AI5678KP")
    write "Вантажівка, 10 т зерна: ", $select(truck.CanCarry("зерно", 10): "можна", 1: "не можна"), !
    write "Вантажівка, 10 т пального: ", $select(truck.CanCarry("пальне", 10): "можна", 1: "не можна"), !
    write "Вантажівка, 15 т меблів: ", $select(truck.CanCarry("меблі", 15): "можна", 1: "не можна"), !
}

ClassMethod DemoTrips(depot As Lab1.Depot) [ Private ]
{
    do ..Title("6. Рейси")
    set bus = depot.FindVehicle("AA1234BH")
    set truck = depot.FindVehicle("AI5678KP")
    set car = depot.FindVehicle("KA0777AA")

    // автобус: водія підбирає автопарк, рейс рівно за маршрутом
    set t1 = depot.ScheduleTrip("T-001", bus, depot.FindDriverFor(bus), depot.Routes.GetAt(1))
    do ..Check(t1.Start())
    do ..Check(t1.Complete())
    write t1.Describe(), !
    write "   проїхали ", t1.GetActualKm(), " км, ціна ", t1.CalculatePrice(), " грн", !

    // вантажівка: був об'їзд, тому Complete(км); вночі і з подачею 20 км
    set t2 = depot.ScheduleTrip("T-002", truck, depot.Drivers.GetAt(1), depot.Routes.GetAt(2), +$horolog + 1)
    do ..Check(t2.Start())
    do ..Check(t2.Complete(97))
    write t2.Describe(), !
    write "   проїхали ", t2.GetActualKm(), " км", !
    write "   CalculatePrice() = ", t2.CalculatePrice(), " грн", !
    write "   CalculatePrice(1) = ", t2.CalculatePrice(1), " грн (нічний)", !
    write "   CalculatePrice(1, 20) = ", t2.CalculatePrice(1, 20), " грн (нічний + подача)", !

    // Олена набирає ще балів і її відсторонюють, рейс не стартує
    set olena = depot.Drivers.GetAt(2)
    do olena.AddPenalty(6)
    set t3 = depot.ScheduleTrip("T-003", car, olena, depot.Routes.GetAt(2))
    write "Олена, балів ", olena.GetPenaltyPoints(), ", рейс T-003: "
    do ..Check(t3.Start())
    write t3.Describe(), !

    // завершити рейс, що не стартував, теж не можна
    write "Complete() для T-003: "
    do ..Check(t3.Complete())

    write !, "Усі рейси автопарку:", !
    for i = 1:1:depot.Trips.Count() write "  ", depot.Trips.GetAt(i).Describe(), !
    write "Виручка за завершені рейси: ", depot.TotalRevenue(), " грн", !
    write !, "Стан парку наприкінці дня:", !
    do depot.PrintFleetReport(100)
    write "Історія ТО вантажівки: ", truck.GetServiceHistory(), !

}

ClassMethod Check(sc As %Status) [ Private ]
{
    if $$$ISERR(sc) write "помилка: ", $system.Status.GetErrorText(sc), !
}

ClassMethod Title(text As %String) [ Private ]
{
    write !, "===== ", text, " =====", !
}

}
