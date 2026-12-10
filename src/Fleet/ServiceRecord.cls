/// Один запис про техобслуговування машини
Class Fleet.ServiceRecord Extends (%SerialObject, %Populate)
{

Property ServiceDate As %Date(POPSPEC = "##class(Fleet.PopUtils).PastDate()");

/// на якому пробігу робили ТО
Property AtKm As %Integer(MINVAL = 0, POPSPEC = "Integer(1000,500000)");

Property Description As %String(MAXLEN = 200, POPSPEC = "##class(Fleet.PopUtils).ServiceWork()");

/// Історія ТО машини за держномером. Записи лежать списком усередині Vehicle,
/// в SQL це один стовпець-$lb, тому розгортаємо його в рядки кодом (%Query)
Query ByPlate(plate As %String) As %Query(ROWSPEC = "No:%Integer,ServiceDate:%String,AtKm:%Integer,Description:%String") [ SqlProc ]
{
}

ClassMethod ByPlateExecute(ByRef qHandle As %Binary, plate As %String) As %Status
{
    kill qHandle
    set qHandle = 0
    // простий вбудований SELECT: знайти ID машини за номером
    &sql(SELECT ID INTO :id FROM Fleet.Vehicle WHERE PlateNumber = :plate)
    quit:SQLCODE'=0 $$$OK
    set qHandle("veh") = ##class(Fleet.Vehicle).%OpenId(id)
    quit $$$OK
}

ClassMethod ByPlateFetch(ByRef qHandle As %Binary, ByRef Row As %List, ByRef AtEnd As %Integer = 0) As %Status [ PlaceAfter = ByPlateExecute ]
{
    set v = $get(qHandle("veh"))
    if '$isobject(v) || (qHandle >= v.ServiceHistory.Count()) {
        set Row = "", AtEnd = 1
        quit $$$OK
    }
    set qHandle = qHandle + 1
    set rec = v.ServiceHistory.GetAt(qHandle)
    set Row = $listbuild(qHandle, $zdate(rec.ServiceDate, 3), rec.AtKm, rec.Description)
    quit $$$OK
}

ClassMethod ByPlateClose(ByRef qHandle As %Binary) As %Status [ PlaceAfter = ByPlateExecute ]
{
    kill qHandle
    quit $$$OK
}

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
