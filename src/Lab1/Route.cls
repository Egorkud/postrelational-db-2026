Class Lab1.Route Extends %RegisteredObject
{

/// номер маршруту, напр. "R-12"
Property Code As %String;

Property Name As %String;

Property DistanceKm As %Numeric;

/// зупинки по порядку
Property Stops As list Of %String;

Method AddStops(stops... As %String)
{
    for i = 1:1:$get(stops) do ..Stops.Insert(stops(i))
}

Method GetStopsText() As %String
{
    set text = ""
    for i = 1:1:..Stops.Count() {
        set text = text_$select(i > 1: " -> ", 1: "")_..Stops.GetAt(i)
    }
    quit text
}

Method Describe() As %String
{
    quit ..Code_" """_..Name_""", "_..DistanceKm_" км: "_..GetStopsText()
}

}
