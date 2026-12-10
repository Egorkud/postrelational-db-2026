/// Рейс: яка машина, хто за кермом, яким маршрутом
Class Lab1.Trip Extends %RegisteredObject
{

Property TripNumber As %String;

Property Vehicle As Lab1.Vehicle;

Property Driver As Lab1.Driver;

Property Route As Lab1.Route;

/// дата у форматі $horolog
Property TripDate As %Date;

/// заплановано / в дорозі / завершено
Property Status As %String [ InitialExpression = "заплановано" ];

/// скільки реально проїхали, відомо тільки після Complete
Property ActualKm As %Numeric [ Private ];

Method Start() As %Status
{
    set sc = ..Validate()
    if $$$ISERR(sc) quit sc
    set ..Status = "в дорозі"
    quit $$$OK
}

/// Complete() - проїхали рівно маршрут, Complete(км) - якщо був об'їзд
Method Complete(actualKm As %Numeric = "") As %Status
{
    if ..Status '= "в дорозі" quit $$$ERROR($$$GeneralError, "Рейс "_..TripNumber_" ще не стартував")
    if actualKm = "" set actualKm = ..Route.DistanceKm
    set sc = ..Vehicle.AddMileage(actualKm)
    if $$$ISERR(sc) quit sc
    set ..ActualKm = actualKm
    set ..Status = "завершено"
    quit $$$OK
}

/// Ціна для замовника. Нічний рейс +25%, extraKm - подача машини тощо.
Method CalculatePrice(isNight As %Boolean = 0, extraKm As %Numeric = 0) As %Numeric
{
    set km = $select(..ActualKm '= "": ..ActualKm, 1: ..Route.DistanceKm) + extraKm
    set price = ..Vehicle.CalculateTripCost(km)
    if isNight set price = price * 1.25
    quit $fnumber(price, "", 2)
}

Method GetActualKm() As %Numeric
{
    quit ..ActualKm
}

Method Describe() As %String
{
    quit "Рейс "_..TripNumber_" ("_$zdate(..TripDate, 4)_"), "_..Route.Code_", "_..Vehicle.PlateNumber_", водій "_..Driver.FullName_": "_..Status
}

/// перед виїздом: все заповнено і водій має право на цю машину
Method Validate() As %Status [ Private ]
{
    if '$isobject(..Vehicle) || '$isobject(..Driver) || '$isobject(..Route) {
        quit $$$ERROR($$$GeneralError, "Рейс "_..TripNumber_": не вказано машину, водія або маршрут")
    }
    if ..Driver.IsSuspended() {
        quit $$$ERROR($$$GeneralError, ..Driver.FullName_" відсторонена/ий від рейсів ("_..Driver.GetPenaltyPoints()_" штрафних балів)")
    }
    if '..Driver.CanDrive(..Vehicle) {
        quit $$$ERROR($$$GeneralError, ..Driver.FullName_" не може керувати "_..Vehicle.Model_" (потрібна кат. "_..Vehicle.GetRequiredLicense()_")")
    }
    quit $$$OK
}

}
