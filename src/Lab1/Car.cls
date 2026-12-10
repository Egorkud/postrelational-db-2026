/// Легковик (службове авто чи таксі)
Class Lab1.Car Extends Lab1.Vehicle
{

/// економ, комфорт або бізнес
Property ComfortClass As %String [ InitialExpression = "економ" ];

Method CalculateTripCost(distanceKm As %Numeric) As %Numeric
{
    quit $fnumber(distanceKm * ..BaseRatePerKm * ..GetComfortMultiplier(), "", 2)
}

Method GetRequiredLicense() As %String
{
    quit "B"
}

Method Describe() As %String
{
    quit "Легковик "_##super()_", клас: "_..ComfortClass
}

/// націнка за клас, ззовні нікому не потрібна
Method GetComfortMultiplier() As %Numeric [ Private ]
{
    quit $case(..ComfortClass, "бізнес": 1.8, "комфорт": 1.3, : 1)
}

}
