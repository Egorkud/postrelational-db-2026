/// Лаба 7: документне сховище автопарку на DocDB, за діаграмою з П3.
/// Вбудована модель: адреса, історія ТО, зупинки. Нормалізована: депо-машини і всі посилання.
/// Запуск: do ##class(Lab7.Main).Run()
Class Lab7.Main Extends %RegisteredObject
{

/// Пакет, у якому DocDB створить колекції
Parameter PKG = "FleetDoc";

ClassMethod Run()
{
    set oldIO = ##class(%SYS.NLS.Device).SetIO("UTF8")
    try {
        do ..Title("1. Створюємо колекції")
        do ..CreateCollections(.db)
        do ..Title("2. Заповнюємо документами")
        do ..FillDepots(.db, .depot)
        do ..FillVehicles(.db, .depot, .veh)
        do ..FillDrivers(.db, .drv)
        do ..FillRoutes(.db, .route)
        do ..FillTrips(.db, .veh, .drv, .route)
        do ..Title("3. Усі документи колекцій")
        for name = "Depots", "Vehicles", "Drivers", "Routes", "Trips" {
            do ..PrintCollection(name)
        }
        do ..Title("4. Перевірка зв'язків")
        do ..ShowLinks(.db)
    } catch ex {
        write !, "Помилка: ", ex.DisplayString(), !
    }
    do ##class(%SYS.NLS.Device).SetIO(oldIO)
}

ClassMethod CreateCollections(Output db) [ Private ]
{
    for name = "Trips", "Routes", "Drivers", "Vehicles", "Depots" {
        set full = ..#PKG _ "." _ name
        // стару колекцію прибираємо, щоб ID знову йшли з 1
        if ##class(%Dictionary.ClassDefinition).%ExistsId(full) {
            do ##class(%DocDB.Database).%DropDatabase(full)
        }
        set db(name) = ##class(%DocDB.Database).%CreateDatabase(full)
        write full, !
    }

    // Поля, які DocDB витягує з JSON в окремі колонки з індексом. Останній аргумент 1 = унікальне
    do db("Depots").%CreateProperty("name", "%String", "$.name", 1)
    do db("Vehicles").%CreateProperty("plateNumber", "%String", "$.plateNumber", 1)
    do db("Vehicles").%CreateProperty("depotId", "%Integer", "$.depotId", 0)
    do db("Drivers").%CreateProperty("licenseNumber", "%String", "$.licenseNumber", 1)
    do db("Drivers").%CreateProperty("mentorId", "%Integer", "$.mentorId", 0)
    do db("Routes").%CreateProperty("code", "%String", "$.code", 1)
    do db("Trips").%CreateProperty("tripNumber", "%String", "$.tripNumber", 1)
    do db("Trips").%CreateProperty("vehicleId", "%Integer", "$.vehicleId", 0)
    do db("Trips").%CreateProperty("driverId", "%Integer", "$.driverId", 0)
    do db("Trips").%CreateProperty("routeId", "%Integer", "$.routeId", 0)
}

/// Зберігає документ і повертає його ID
ClassMethod Add(ByRef db, name As %String, doc As %DynamicObject) As %Integer [ Private ]
{
    do ..CheckRefs(doc)
    set id = +db(name).%SaveDocument(doc).%DocumentId
    write name, " #", id, !
    quit id
}

/// DocDB посилання не перевіряє, тому робимо це самі
ClassMethod CheckRefs(doc As %DynamicObject) [ Private ]
{
    set target("depotId") = "Depots", target("mentorId") = "Drivers"
    set target("vehicleId") = "Vehicles", target("driverId") = "Drivers", target("routeId") = "Routes"
    set field = ""
    for {
        set field = $order(target(field), 1, coll) quit:field=""
        continue:'doc.%IsDefined(field)
        set id = doc.%Get(field)
        if '$classmethod(..#PKG _ "." _ coll, "%ExistsId", id) {
            throw ##class(%Exception.General).%New("Немає документа " _ coll _ " #" _ id, , , field)
        }
    }
}

/// Адреса (serial) і контакти (array) лежать прямо в документі
ClassMethod FillDepots(ByRef db, Output id) [ Private ]
{
    set id(1) = ..Add(.db, "Depots", {
        "name": "Автопарк №1 Борщагівка",
        "address": {"city": "Київ", "street": "вул. Борщагівська", "building": "154А"},
        "contacts": {"phone": "+380442223344", "email": "park1@fleet.ua", "dispatcher": "Олена Ковальчук"}
    })
    set id(2) = ..Add(.db, "Depots", {
        "name": "Автопарк №2 Дарниця",
        "address": {"city": "Київ", "street": "вул. Бориспільська", "building": "9"},
        "contacts": {"phone": "+380445556677", "email": "park2@fleet.ua", "dispatcher": "Ігор Мельник"}
    })
    set id(3) = ..Add(.db, "Depots", {
        "name": "Автопарк №3 Бровари",
        "address": {"city": "Бровари", "street": "вул. Київська", "building": "221"},
        "contacts": {"phone": "+380459470011", "email": "park3@fleet.ua"}
    })
    // нове депо, машин ще немає
    set id(4) = ..Add(.db, "Depots", {
        "name": "Автопарк №4 Ірпінь",
        "address": {"city": "Ірпінь", "street": "вул. Соборна", "building": "15"},
        "contacts": {"phone": "+380459760022"}
    })
}

/// Bus, Truck і Car в одній колекції, відрізняються полем type.
/// Історія ТО вбудована, депо за посиланням
ClassMethod FillVehicles(ByRef db, ByRef depot, Output id) [ Private ]
{
    set id("bus1") = ..Add(.db, "Vehicles", {
        "type": "Bus", "plateNumber": "АА1234ВС", "model": "Електрон А185",
        "manufactureYear": 2021, "mileage": 184500, "seatCount": 100, "isLowFloor": true,
        "serviceHistory": [
            {"serviceDate": "2026-03-14", "atKm": 150000, "description": "Планове ТО-2, заміна мастила і фільтрів"},
            {"serviceDate": "2026-09-02", "atKm": 175000, "description": "Заміна гальмівних колодок"}
        ],
        "depotId": (depot(1))
    })
    set id("bus2") = ..Add(.db, "Vehicles", {
        "type": "Bus", "plateNumber": "АА5678КА", "model": "Богдан А092",
        "manufactureYear": 2012, "mileage": 512300, "seatCount": 40, "isLowFloor": false,
        "serviceHistory": [
            {"serviceDate": "2026-05-20", "atKm": 500000, "description": "Капремонт двигуна"}
        ],
        "depotId": (depot(1))
    })
    set id("truck") = ..Add(.db, "Vehicles", {
        "type": "Truck", "plateNumber": "АІ4321ВК", "model": "МАЗ-6312",
        "manufactureYear": 2017, "mileage": 342000, "maxLoadTons": 20,
        "allowedCargo": ["будматеріали", "палети", "сипучі вантажі"],
        "serviceHistory": [
            {"serviceDate": "2026-06-11", "atKm": 330000, "description": "Заміна шин заднього моста"}
        ],
        "depotId": (depot(2))
    })
    set id("car") = ..Add(.db, "Vehicles", {
        "type": "Car", "plateNumber": "АА0001ТК", "model": "Toyota Camry",
        "manufactureYear": 2023, "mileage": 45200, "comfortClass": "бізнес",
        "serviceHistory": [
            {"serviceDate": "2026-10-01", "atKm": 45000, "description": "Сезонна заміна шин"}
        ],
        "depotId": (depot(3))
    })
}

/// Наставник це посилання на документ тієї ж колекції, тому він має бути збережений першим
ClassMethod FillDrivers(ByRef db, Output id) [ Private ]
{
    set id(1) = ..Add(.db, "Drivers", {
        "fullName": "Шевчук Олег Петрович", "licenseNumber": "ВХМ112233", "birthDate": "1968-01-20",
        "licenseCategories": ["B", "C", "CE", "D"],
        "notes": "Стаж 35 років, жодного ДТП."
    })
    set id(2) = ..Add(.db, "Drivers", {
        "fullName": "Петренко Іван Миколайович", "licenseNumber": "ВХА123456", "birthDate": "1985-04-12",
        "licenseCategories": ["B", "D"],
        "notes": "Працює на міських автобусних маршрутах.",
        "mentorId": (id(1))
    })
    set id(3) = ..Add(.db, "Drivers", {
        "fullName": "Коваль Андрій Сергійович", "licenseNumber": "ВХК654321", "birthDate": "2000-09-03",
        "licenseCategories": ["B", "D"],
        "notes": "Молодий водій, випробувальний термін до 2027-03-01.",
        "mentorId": (id(2))
    })
    set id(4) = ..Add(.db, "Drivers", {
        "fullName": "Бондар Марія Іванівна", "licenseNumber": "ВХС778899", "birthDate": "1992-11-08",
        "licenseCategories": ["B"],
        "mentorId": (id(1))
    })
}

/// Зупинки (children) вбудовані масивом, порядок задає позиція в масиві
ClassMethod FillRoutes(ByRef db, Output id) [ Private ]
{
    set id(1) = ..Add(.db, "Routes", {
        "code": "А-18", "name": "Борщагівка - Вокзальна", "distanceKm": 14.6,
        "stops": [
            {"name": "ст. м. Борщагівська", "minutesFromStart": 0},
            {"name": "вул. Гната Юри", "minutesFromStart": 9},
            {"name": "пл. Галицька", "minutesFromStart": 22},
            {"name": "Залізничний вокзал", "minutesFromStart": 31}
        ]
    })
    set id(2) = ..Add(.db, "Routes", {
        "code": "В-3", "name": "Склад Дарниця - Бровари", "distanceKm": 24.3,
        "stops": [
            {"name": "Склад Дарниця", "minutesFromStart": 0},
            {"name": "Термінал Нова пошта, Бориспільська", "minutesFromStart": 15},
            {"name": "Бровари, Промзона", "minutesFromStart": 40}
        ]
    })
    set id(3) = ..Add(.db, "Routes", {
        "code": "Л-1", "name": "Бровари - Аеропорт Бориспіль", "distanceKm": 38.5,
        "stops": [
            {"name": "Бровари, вул. Київська", "minutesFromStart": 0},
            {"name": "Аеропорт Бориспіль, термінал D", "minutesFromStart": 45}
        ]
    })
    set id(4) = ..Add(.db, "Routes", {
        "code": "А-7", "name": "Борщагівка - Святошин", "distanceKm": 8.2,
        "stops": [
            {"name": "ст. м. Борщагівська", "minutesFromStart": 0},
            {"name": "вул. Зодчих", "minutesFromStart": 11},
            {"name": "ст. м. Святошин", "minutesFromStart": 24}
        ]
    })
}

/// Рейс тримає лише ID. actualKm є тільки у виконаних рейсів
ClassMethod FillTrips(ByRef db, ByRef veh, ByRef drv, ByRef route) [ Private ]
{
    do ..Add(.db, "Trips", {
        "tripNumber": "2026-1201-01", "tripDate": "2026-12-01", "status": "виконано", "actualKm": 14.8,
        "vehicleId": (veh("bus1")), "driverId": (drv(2)), "routeId": (route(1))
    })
    do ..Add(.db, "Trips", {
        "tripNumber": "2026-1201-02", "tripDate": "2026-12-01", "status": "виконано", "actualKm": 24.9,
        "vehicleId": (veh("truck")), "driverId": (drv(1)), "routeId": (route(2))
    })
    do ..Add(.db, "Trips", {
        "tripNumber": "2026-1209-01", "tripDate": "2026-12-09", "status": "скасовано",
        "vehicleId": (veh("car")), "driverId": (drv(4)), "routeId": (route(3))
    })
    do ..Add(.db, "Trips", {
        "tripNumber": "2026-1228-01", "tripDate": "2026-12-28", "status": "заплановано",
        "vehicleId": (veh("bus2")), "driverId": (drv(3)), "routeId": (route(4))
    })
}

/// Читаємо документи з БД. Колекція для SQL це таблиця з колонками %DocumentId і %Doc
ClassMethod PrintCollection(name As %String) [ Private ]
{
    set rs = ..Query("SELECT %DocumentId AS id, %Doc AS doc FROM " _ ..#PKG _ "." _ name _ " ORDER BY %DocumentId")
    write !, "=== ", name, " ===", !
    set count = 0
    while rs.%Next() {
        set count = count + 1
        write "#", rs.id, !
        do ..PrintDoc(##class(%DynamicAbstractObject).%FromJSON(rs.doc))
    }
    write "Документів: ", count, !
}

/// Поле на рядок, масив об'єктів по елементу на рядок
ClassMethod PrintDoc(doc As %DynamicObject) [ Private ]
{
    set iter = doc.%GetIterator()
    while iter.%GetNext(.key, .value, .type) {
        write "   ", key, ": "
        if type = "array", $isobject(value.%Get(0)) {
            write !
            for i = 0:1:value.%Size() - 1 { write "      ", value.%Get(i).%ToJSON(), ! }
        } elseif $isobject(value) {
            write value.%ToJSON(), !
        } elseif type = "boolean" {
            write $select(value: "true", 1: "false"), !
        } else {
            write value, !
        }
    }
}

ClassMethod ShowLinks(ByRef db) [ Private ]
{
    write "Рейс #1, по посиланнях дістаємо пов'язані документи:", !
    set trip = db("Trips").%GetDocument(1)
    set vehicle = db("Vehicles").%GetDocument(trip.vehicleId)
    set driver = db("Drivers").%GetDocument(trip.driverId)
    set route = db("Routes").%GetDocument(trip.routeId)
    write "   ", trip.tripNumber, ": ", vehicle.model, " ", vehicle.plateNumber
    write ", ", driver.fullName, ", маршрут ", route.code, " (зупинок: ", route.stops.%Size(), ")", !
    write "   депо машини: ", db("Depots").%GetDocument(vehicle.depotId).name, !
    write "   наставник водія: ", db("Drivers").%GetDocument(driver.mentorId).fullName, !

    write !, "One-many, машини кожного депо:", !
    set rs = ..Query("SELECT d.name AS depot, LIST(v.plateNumber) AS plates FROM " _ ..#PKG _ ".Depots d LEFT JOIN "
        _ ..#PKG _ ".Vehicles v ON v.depotId = d.%DocumentId GROUP BY d.%DocumentId ORDER BY d.%DocumentId")
    while rs.%Next() {
        write "   ", rs.depot, ": ", $select(rs.plates = "": "машин немає", 1: rs.plates), !
    }

    write !, "Машина з посиланням на неіснуюче депо #99:", !
    try {
        do ..Add(.db, "Vehicles", {"type": "Car", "plateNumber": "АА9999ВВ", "depotId": 99})
    } catch ex {
        write "   не збережено: ", ex.Name, " (поле ", ex.Data, ")", !
    }
}

ClassMethod Query(sql As %String) As %SQL.StatementResult [ Private ]
{
    set rs = ##class(%SQL.Statement).%ExecDirect(, sql)
    if rs.%SQLCODE < 0 throw ##class(%Exception.SQL).CreateFromSQLCODE(rs.%SQLCODE, rs.%Message)
    quit rs
}

ClassMethod Title(text As %String) [ Private ]
{
    write !, "----- ", text, " -----", !
}

}
