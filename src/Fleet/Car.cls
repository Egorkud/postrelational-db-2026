Class Fleet.Car Extends Fleet.Vehicle
{

Property ComfortClass As %String(VALUELIST = ",економ,бізнес");

Method ModelName() As %String
{
    quit ##class(Fleet.PopUtils).Pick($listbuild("Toyota Camry", "Renault Logan", "Skoda Octavia", "Hyundai Elantra"))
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
