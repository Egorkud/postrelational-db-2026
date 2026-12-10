/// Транспортний засіб. Сам по собі не створюється, лише Bus, Truck або Car.
/// Усі нащадки лежать в одному extent, тому номер унікальний серед усіх машин.
Class Fleet.Vehicle Extends %Persistent [ Abstract ]
{

/// держномер, 8 символів: АА1234ВС
Property PlateNumber As %String(MAXLEN = 8, MINLEN = 8) [ Required ];

Property Model As %String(MAXLEN = 50);

Property ManufactureYear As %Integer(MAXVAL = 2030, MINVAL = 1990);

/// пробіг у км
Property Mileage As %Integer(MINVAL = 0);

Property Photo As %Stream.GlobalBinary;

/// історія ТО, записи вбудовані прямо в об'єкт машини
Property ServiceHistory As list of Fleet.ServiceRecord;

/// скільки км проїхали після останнього ТО, не зберігається.
/// У SQL елемент списку виглядає як $lb($lb(дата, км, опис)), звідси подвійний $listget
Property KmSinceService As %Integer [ Calculated, SqlComputed, SqlComputeCode = {set {KmSinceService} = ##class(Fleet.Vehicle).CalcKmSinceService({Mileage}, $listget($listget($listget({ServiceHistory}, -1), 1), 2))} ];

/// сторона "one": машина належить одному депо
Relationship Depot As Fleet.Depot [ Cardinality = one, Inverse = Vehicles ];

Index PlateNumberIdx On PlateNumber [ Unique ];

/// без індексу на стороні one IRIS видає попередження, і пошук машин депо повільний
Index DepotIdx On Depot;

/// записи ТО додаються по черзі, тому останній у списку і є останнім ТО
Method KmSinceServiceGet() As %Integer
{
    set n = ..ServiceHistory.Count()
    quit ..CalcKmSinceService(..Mileage, $select(n:..ServiceHistory.GetAt(n).AtKm, 1:""))
}

/// без жодного ТО рахується весь пробіг
ClassMethod CalcKmSinceService(mileage As %Integer, lastServiceKm As %Integer) As %Integer
{
    quit:mileage="" ""
    quit mileage - lastServiceKm
}

Storage Default
{
<Data name="VehicleDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>PlateNumber</Value>
</Value>
<Value name="3">
<Value>Model</Value>
</Value>
<Value name="4">
<Value>ManufactureYear</Value>
</Value>
<Value name="5">
<Value>Mileage</Value>
</Value>
<Value name="6">
<Value>Photo</Value>
</Value>
<Value name="7">
<Value>ServiceHistory</Value>
</Value>
<Value name="8">
<Value>Depot</Value>
</Value>
</Data>
<DataLocation>^Fleet.VehicleD</DataLocation>
<DefaultData>VehicleDefaultData</DefaultData>
<IdLocation>^Fleet.VehicleD</IdLocation>
<IndexLocation>^Fleet.VehicleI</IndexLocation>
<StreamLocation>^Fleet.VehicleS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
