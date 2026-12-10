Class Fleet.Car Extends Fleet.Vehicle
{

Property ComfortClass As %String(VALUELIST = ",економ,бізнес");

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
