Class Fleet.Bus Extends Fleet.Vehicle
{

Property SeatCount As %Integer(MAXVAL = 120, MINVAL = 8);

/// низькопідлоговий (зручно для візків і колясок)
Property IsLowFloor As %Boolean;

Method ModelName() As %String
{
    quit ##class(Fleet.PopUtils).Pick($listbuild("Електрон А185", "Богдан А092", "МАЗ-203", "Isuzu Citiport", "Mercedes Citaro"))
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
