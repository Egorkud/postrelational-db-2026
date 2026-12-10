/// Рейс: яка машина, з яким водієм, яким маршрутом і коли
Class Fleet.Trip Extends (%Persistent, %Populate)
{

Property TripNumber As %String(MAXLEN = 20) [ Required ];

Property TripDate As %Date(POPSPEC = "##class(Fleet.PopUtils).TripDate()") [ Required ];

Property Status As %String(VALUELIST = ",заплановано,виконано,скасовано");

/// фактично проїхали, км
Property ActualKm As %Numeric(MINVAL = 0, SCALE = 1);

/// звичайні посилання: у БД лежить лише ID
Property Vehicle As Fleet.Vehicle;

Property Driver As Fleet.Driver;

Property Route As Fleet.Route;

Index TripNumberIdx On TripNumber [ Unique ];

/// номер, статус і кілометраж залежать від дати й маршруту, тому їх ставимо вже після генерації
Method OnPopulate() As %Status [ ServerOnly = 1 ]
{
    // формат як у Lab4: 2026-1201-01, порядковий номер у межах дня
    set ymd = $zdate(..TripDate, 8)
    set ..TripNumber = $extract(ymd, 1, 4) _ "-" _ $extract(ymd, 5, 8) _ "-" _ $translate($justify($increment(^||Fleet.Pop("trip", ymd)), 2), " ", "0")
    if ..TripDate > +$horolog {
        set ..Status = "заплановано"
        set ..ActualKm = 0
    } elseif $random(10) = 0 {
        set ..Status = "скасовано"
        set ..ActualKm = 0
    } else {
        // фактично трохи більше за довжину маршруту: заправка, об'їзди
        set ..Status = "виконано"
        set ..ActualKm = ..Route.DistanceKm + ($random(16) / 10)
    }
    quit $$$OK
}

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
