/// Транспортний засіб автопарку. Сам по собі не створюється,
/// тільки конкретні нащадки: Bus, Truck, Car.
Class Lab1.Vehicle Extends %RegisteredObject [ Abstract ]
{

/// раз на скільки км треба ТО (вантажівка перевизначає)
Parameter SERVICEINTERVAL = 10000;

Property PlateNumber As %String;

Property Model As %String;

Property ManufactureYear As %Integer;

/// базовий тариф, грн за км
Property BaseRatePerKm As %Numeric;

/// до якого автопарку приписана машина
Property Depot As Lab1.Depot;

/// пробіг міняємо тільки через AddMileage, напряму не можна
Property Mileage As %Integer [ InitialExpression = 0, Private ];

/// на якому пробігу було останнє ТО
Property LastServiceKm As %Integer [ InitialExpression = 0, Private ];

Property ServiceLog As list Of %String [ Private ];

/// Можна викликати %New з 2, 3 або 4 аргументами.
/// Якщо рік не вказали, ставимо поточний, тариф за замовчуванням 10 грн/км.
Method %OnNew(plate As %String = "", model As %String = "", year As %Integer = "", rate As %Numeric = 10) As %Status [ Private, ServerOnly = 1 ]
{
    set ..PlateNumber = plate
    set ..Model = model
    set ..ManufactureYear = $select(year = "": ..CurrentYear(), 1: year)
    set ..BaseRatePerKm = rate
    quit $$$OK
}

/// Вартість поїздки на distanceKm. У кожного типу своя формула.
Method CalculateTripCost(distanceKm As %Numeric) As %Numeric [ Abstract ]
{
}

/// Яка категорія посвідчення потрібна водію
Method GetRequiredLicense() As %String [ Abstract ]
{
}

/// Загальний опис, нащадки дописують свої деталі через ##super()
Method Describe() As %String
{
    quit ..Model_" ["_..PlateNumber_"], "_..ManufactureYear_" р. (вік "_..GetAge()_"), пробіг "_..Mileage_" км"
}

/// Вік рахується однаково для всіх, тому Final
Method GetAge() As %Integer [ Final ]
{
    quit ..CurrentYear() - ..ManufactureYear
}

Method AddMileage(km As %Integer) As %Status
{
    if km <= 0 quit $$$ERROR($$$GeneralError, "Пробіг не може бути "_km_" км")
    set ..Mileage = ..Mileage + km
    if ..NeedsService() do ..LogService("ТО на пробігу "_..Mileage_" км")
    quit $$$OK
}

Method GetMileage() As %Integer
{
    quit ..Mileage
}

Method GetServiceHistory() As %String
{
    if ..ServiceLog.Count() = 0 quit "ТО ще не було"
    set text = ""
    for i = 1:1:..ServiceLog.Count() {
        set text = text_$select(i > 1: "; ", 1: "")_..ServiceLog.GetAt(i)
    }
    quit text
}

/// у вантажівки ..#SERVICEINTERVAL буде 15000, бо вона перевизначає параметр
Method NeedsService() As %Boolean [ Private ]
{
    quit (..Mileage - ..LastServiceKm) >= ..#SERVICEINTERVAL
}

Method LogService(note As %String) [ Private ]
{
    do ..ServiceLog.Insert($zdate($horolog, 4)_" "_note)
    set ..LastServiceKm = ..Mileage
}

ClassMethod CurrentYear() As %Integer [ Private ]
{
    quit +$zdate($horolog, 3)
}

}
