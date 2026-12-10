/// Адреса, зберігається всередині власника (Depot)
Class Fleet.Address Extends (%SerialObject, %Populate)
{

Property City As %String(MAXLEN = 50, POPSPEC = "##class(Fleet.PopUtils).City()");

Property Street As %String(MAXLEN = 100, POPSPEC = "##class(Fleet.PopUtils).Street()");

Property Building As %String(MAXLEN = 10, POPSPEC = "##class(Fleet.PopUtils).Building()");

Storage Default
{
<Data name="AddressState">
<Value name="1">
<Value>City</Value>
</Value>
<Value name="2">
<Value>Street</Value>
</Value>
<Value name="3">
<Value>Building</Value>
</Value>
</Data>
<State>AddressState</State>
<StreamLocation>^Fleet.AddressS</StreamLocation>
<Type>%Storage.Serial</Type>
}

}
