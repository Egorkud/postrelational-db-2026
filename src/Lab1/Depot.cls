/// Автопарк: машини, водії, рейси
Class Lab1.Depot Extends %RegisteredObject
{

Property Name As %String;

Property Address As Lab1.Address;

/// тут лежать і автобуси, і вантажівки, і легковики
Property Vehicles As list Of Lab1.Vehicle;

Property Drivers As list Of Lab1.Driver;

/// маршрути, які обслуговує парк
Property Routes As list Of Lab1.Route;

Property Trips As list Of Lab1.Trip;

/// телефони за посадою: "диспетчер" -> "+380..."
Property Contacts As array Of %String;

/// приймає будь-яку кількість машин за раз
Method AddVehicles(vehicles... As Lab1.Vehicle)
{
    for i = 1:1:$get(vehicles) {
        set vehicles(i).Depot = $this
        do ..Vehicles.Insert(vehicles(i))
    }
}

Method HireDriver(driver As Lab1.Driver)
{
    do ..Drivers.Insert(driver)
}

Method SetContact(role As %String, phone As %String)
{
    do ..Contacts.SetAt(phone, role)
}

Method FindVehicle(plate As %String) As Lab1.Vehicle
{
    for i = 1:1:..Vehicles.Count() {
        if ..Vehicles.GetAt(i).PlateNumber = plate return ..Vehicles.GetAt(i)
    }
    quit ""
}

/// перший водій, якому можна на цю машину
Method FindDriverFor(vehicle As Lab1.Vehicle) As Lab1.Driver
{
    for i = 1:1:..Drivers.Count() {
        if ..Drivers.GetAt(i).CanDrive(vehicle) return ..Drivers.GetAt(i)
    }
    quit ""
}

Method ScheduleTrip(number As %String, vehicle As Lab1.Vehicle, driver As Lab1.Driver, route As Lab1.Route, date As %Date = {+$horolog}) As Lab1.Trip
{
    set trip = ##class(Lab1.Trip).%New()
    set trip.TripNumber = number
    set trip.Vehicle = vehicle
    set trip.Driver = driver
    set trip.Route = route
    set trip.TripDate = date
    do ..Trips.Insert(trip)
    quit trip
}

/// Один цикл на всі машини: кожна сама знає, як себе описати і скільки коштує
Method PrintFleetReport(distanceKm As %Numeric = 100)
{
    write "Автопарк """, ..Name, """, ", ..Address.ToString(), !
    for i = 1:1:..Vehicles.Count() {
        set v = ..Vehicles.GetAt(i)
        write "  ", v.Describe(), !
        write "     кат. ", v.GetRequiredLicense(), ", ", distanceKm, " км коштують ", v.CalculateTripCost(distanceKm), " грн", !
    }
}

Method PrintContacts()
{
    set role = ""
    for {
        set phone = ..Contacts.GetNext(.role)
        quit:role=""
        write "  ", role, ": ", phone, !
    }
}

/// виручка лише по завершених рейсах
Method TotalRevenue() As %Numeric
{
    set sum = 0
    for i = 1:1:..Trips.Count() {
        set trip = ..Trips.GetAt(i)
        if trip.Status = "завершено" set sum = sum + trip.CalculatePrice()
    }
    quit $fnumber(sum, "", 2)
}

}
