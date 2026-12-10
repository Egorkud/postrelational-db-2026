Class Fleet.Bus Extends Fleet.Vehicle
{

Property SeatCount As %Integer(MAXVAL = 120, MINVAL = 8);

/// низькопідлоговий (зручно для візків і колясок)
Property IsLowFloor As %Boolean;

Method ModelName() As %String
{
    quit ##class(Fleet.PopUtils).Pick($listbuild("Електрон А185", "Богдан А092", "МАЗ-203", "Isuzu Citiport", "Mercedes Citaro"))
}

/// низькопідлогові автобуси для маршрутів з пасажирами на візках
Query LowFloor(minSeats As %Integer = 0) As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT %ID, PlateNumber, Model, SeatCount, Depot->Name AS Depot
  FROM Fleet.Bus
 WHERE IsLowFloor = 1 AND SeatCount >= :minSeats
 ORDER BY SeatCount DESC
}

Storage Default
{
<Data name="BusDefaultData">
<Subscript>"Bus"</Subscript>
<Value name="1">
<Value>SeatCount</Value>
</Value>
<Value name="2">
<Value>IsLowFloor</Value>
</Value>
</Data>
<DefaultData>BusDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
