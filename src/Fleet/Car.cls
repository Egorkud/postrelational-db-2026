Class Fleet.Car Extends Fleet.Vehicle
{

Property ComfortClass As %String(VALUELIST = ",економ,бізнес");

Method ModelName() As %String
{
    quit ##class(Fleet.PopUtils).Pick($listbuild("Toyota Camry", "Renault Logan", "Skoda Octavia", "Hyundai Elantra"))
}

/// легковики потрібного класу комфорту
Query ByComfort(comfort As %String) As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT %ID, PlateNumber, Model, ManufactureYear, Depot->Name AS Depot
  FROM Fleet.Car
 WHERE ComfortClass = :comfort
}

Storage Default
{
<Data name="CarDefaultData">
<Subscript>"Car"</Subscript>
<Value name="1">
<Value>ComfortClass</Value>
</Value>
</Data>
<DefaultData>CarDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
