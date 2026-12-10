Class Fleet.Route Extends (%Persistent, %Populate)
{

/// код маршруту, наприклад "А-18"
Property Code As %String(MAXLEN = 10, POPSPEC = "##class(Fleet.PopUtils).RouteCode()") [ Required ];

Property Name As %String(MAXLEN = 100, POPSPEC = "##class(Fleet.PopUtils).RouteName()");

Property DistanceKm As %Numeric(MINVAL = 0.1, SCALE = 1, POPSPEC = "Float(3,40,1)");

/// зупинки живуть лише разом з маршрутом, видалиш маршрут і зникнуть зупинки
Relationship Stops As Fleet.RouteStop [ Cardinality = children, Inverse = Route ];

Index CodeIdx On Code [ Unique ];

/// маршрути з кількістю зупинок і тривалістю (час до останньої зупинки)
Query Summary() As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT r.%ID, r.Code, r.Name, r.DistanceKm,
       (SELECT COUNT(*) FROM Fleet.RouteStop s WHERE s.Route = r.%ID) AS Stops,
       (SELECT MAX(MinutesFromStart) FROM Fleet.RouteStop s WHERE s.Route = r.%ID) AS Minutes
  FROM Fleet.Route r
 ORDER BY r.Code
}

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
