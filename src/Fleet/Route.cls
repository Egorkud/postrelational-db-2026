Class Fleet.Route Extends %Persistent
{

/// код маршруту, наприклад "А-18"
Property Code As %String(MAXLEN = 10) [ Required ];

Property Name As %String(MAXLEN = 100);

Property DistanceKm As %Numeric(MINVAL = 0.1, SCALE = 1);

/// зупинки живуть лише разом з маршрутом, видалиш маршрут і зникнуть зупинки
Relationship Stops As Fleet.RouteStop [ Cardinality = children, Inverse = Route ];

Index CodeIdx On Code [ Unique ];

Storage Default
{
<Data name="RouteDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>Code</Value>
</Value>
<Value name="3">
<Value>Name</Value>
</Value>
<Value name="4">
<Value>DistanceKm</Value>
</Value>
</Data>
<DataLocation>^Fleet.RouteD</DataLocation>
<DefaultData>RouteDefaultData</DefaultData>
<IdLocation>^Fleet.RouteD</IdLocation>
<IndexLocation>^Fleet.RouteI</IndexLocation>
<StreamLocation>^Fleet.RouteS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
