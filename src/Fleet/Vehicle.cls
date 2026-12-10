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

/// сторона "one": машина належить одному депо
Relationship Depot As Fleet.Depot [ Cardinality = one, Inverse = Vehicles ];

Index PlateNumberIdx On PlateNumber [ Unique ];

/// без індексу на стороні one IRIS видає попередження, і пошук машин депо повільний
Index DepotIdx On Depot;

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
