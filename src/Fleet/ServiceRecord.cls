/// Один запис про техобслуговування машини
Class Fleet.ServiceRecord Extends (%SerialObject, %Populate)
{

Property ServiceDate As %Date(POPSPEC = "##class(Fleet.PopUtils).PastDate()");

/// на якому пробігу робили ТО
Property AtKm As %Integer(MINVAL = 0, POPSPEC = "Integer(1000,500000)");

Property Description As %String(MAXLEN = 200, POPSPEC = "##class(Fleet.PopUtils).ServiceWork()");

Storage Default
{
<Data name="ServiceRecordState">
<Value name="1">
<Value>ServiceDate</Value>
</Value>
<Value name="2">
<Value>AtKm</Value>
</Value>
<Value name="3">
<Value>Description</Value>
</Value>
</Data>
<State>ServiceRecordState</State>
<StreamLocation>^Fleet.ServiceRecordS</StreamLocation>
<Type>%Storage.Serial</Type>
}

}
