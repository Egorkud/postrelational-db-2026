Class Lab1.Bus Extends Lab1.Vehicle
{

Property SeatCount As %Integer;

/// низька підлога, зручно для візків і колясок
Property IsLowFloor As %Boolean [ InitialExpression = 0 ];

/// чим більше місць, тим дорожче: +1% за кожні 10 місць
Method CalculateTripCost(distanceKm As %Numeric) As %Numeric
{
    quit $fnumber(distanceKm * ..BaseRatePerKm * (1 + (..SeatCount / 1000)), "", 2)
}

Method GetRequiredLicense() As %String
{
    quit "D"
}

Method Describe() As %String
{
    quit "Автобус "_##super()_", місць: "_..SeatCount_$select(..IsLowFloor: ", низькопідлоговий", 1: "")
}

}
