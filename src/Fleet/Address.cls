/// Адреса, зберігається всередині власника (Depot)
Class Fleet.Address Extends %SerialObject
{

Property City As %String(MAXLEN = 50);

Property Street As %String(MAXLEN = 100);

Property Building As %String(MAXLEN = 10);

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
