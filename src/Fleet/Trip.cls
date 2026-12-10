/// Рейс: яка машина, з яким водієм, яким маршрутом і коли
Class Fleet.Trip Extends %Persistent
{

Property TripNumber As %String(MAXLEN = 20) [ Required ];

Property TripDate As %Date [ Required ];

Property Status As %String(VALUELIST = ",заплановано,виконано,скасовано");

/// фактично проїхали, км
Property ActualKm As %Numeric(MINVAL = 0, SCALE = 1);

/// звичайні посилання: у БД лежить лише ID
Property Vehicle As Fleet.Vehicle;

Property Driver As Fleet.Driver;

Property Route As Fleet.Route;

Index TripNumberIdx On TripNumber [ Unique ];

Storage Default
{
<Data name="TripDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>TripNumber</Value>
</Value>
<Value name="3">
<Value>TripDate</Value>
</Value>
<Value name="4">
<Value>Status</Value>
</Value>
<Value name="5">
<Value>ActualKm</Value>
</Value>
<Value name="6">
<Value>Vehicle</Value>
</Value>
<Value name="7">
<Value>Driver</Value>
</Value>
<Value name="8">
<Value>Route</Value>
</Value>
</Data>
<DataLocation>^Fleet.TripD</DataLocation>
<DefaultData>TripDefaultData</DefaultData>
<IdLocation>^Fleet.TripD</IdLocation>
<IndexLocation>^Fleet.TripI</IndexLocation>
<StreamLocation>^Fleet.TripS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
