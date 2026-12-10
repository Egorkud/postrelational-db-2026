/// Зупинка маршруту. ID має вигляд "<ID маршруту>||<номер>"
Class Fleet.RouteStop Extends %Persistent
{

Property Name As %String(MAXLEN = 100) [ Required ];

/// порядковий номер на маршруті
Property OrderNo As %Integer(MINVAL = 1);

/// скільки хвилин їхати від першої зупинки
Property MinutesFromStart As %Integer(MINVAL = 0);

Relationship Route As Fleet.Route [ Cardinality = parent, Inverse = Stops ];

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
