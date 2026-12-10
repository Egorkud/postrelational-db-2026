/// Зупинка маршруту. ID має вигляд "<ID маршруту>||<номер>"
Class Fleet.RouteStop Extends (%Persistent, %Populate)
{

Property Name As %String(MAXLEN = 100, POPSPEC = "##class(Fleet.PopUtils).StopName()") [ Required ];

/// порядковий номер на маршруті
Property OrderNo As %Integer(MINVAL = 1);

/// скільки хвилин їхати від першої зупинки
Property MinutesFromStart As %Integer(MINVAL = 0);

Relationship Route As Fleet.Route [ Cardinality = parent, Inverse = Stops ];

/// маршрут %Populate вибирає випадково, а номер і час рахуємо від останньої зупинки цього маршруту
Method OnPopulate() As %Status [ ServerOnly = 1 ]
{
    set routeId = ..Route.%Id()
    // назву беремо таку, якої ще немає на цьому маршруті (спроб обмежено, бо назв у генераторі небагато)
    for try = 1:1:20 {
        set name = ..Name
        &sql(SELECT COUNT(*) INTO :cnt FROM Fleet.RouteStop WHERE Route = :routeId AND Name = :name)
        quit:cnt=0
        set ..Name = ##class(Fleet.PopUtils).StopName()
    }
    &sql(SELECT MAX(OrderNo), MAX(MinutesFromStart) INTO :lastNo, :lastMin FROM Fleet.RouteStop WHERE Route = :routeId)
    // SQLCODE 100 або NULL означають, що зупинок ще немає
    if (SQLCODE '= 0) || (lastNo = "") {
        set ..OrderNo = 1
        set ..MinutesFromStart = 0
    } else {
        set ..OrderNo = lastNo + 1
        set ..MinutesFromStart = lastMin + 3 + $random(8)
    }
    quit $$$OK
}

/// розклад маршруту: зупинки по порядку, маршрут шукаємо через Route->Code (child -> parent)
Query ByRoute(code As %String) As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT %ID, Route->Code AS Route, OrderNo, Name, MinutesFromStart
  FROM Fleet.RouteStop
 WHERE Route->Code = :code
 ORDER BY OrderNo
}

Storage Default
{
<Data name="RouteStopDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>Name</Value>
</Value>
<Value name="3">
<Value>OrderNo</Value>
</Value>
<Value name="4">
<Value>MinutesFromStart</Value>
</Value>
</Data>
<DataLocation>{%%PARENT}("Stops")</DataLocation>
<DefaultData>RouteStopDefaultData</DefaultData>
<IdLocation>^Fleet.RouteC("Stops")</IdLocation>
<IndexLocation>^Fleet.RouteStopI</IndexLocation>
<StreamLocation>^Fleet.RouteStopS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
