Class Lab1.Truck Extends Lab1.Vehicle
{

/// вантажівки ходять на ТО рідше
Parameter SERVICEINTERVAL = 15000;

Property MaxLoadTons As %Numeric;

/// що їй дозволено возити
Property AllowedCargo As list Of %String;

/// важча машина, дорожча поїздка: +5% за кожну тонну
Method CalculateTripCost(distanceKm As %Numeric) As %Numeric
{
    quit $fnumber(distanceKm * ..BaseRatePerKm * (1 + (..MaxLoadTons / 20)), "", 2)
}

Method GetRequiredLicense() As %String
{
    quit "C"
}

Method Describe() As %String
{
    quit "Вантажівка "_##super()_", до "_..MaxLoadTons_" т"
}

Method CanCarry(cargo As %String, tons As %Numeric) As %Boolean
{
    quit (tons <= ..MaxLoadTons) && (..AllowedCargo.Find(cargo) '= "")
}

}
