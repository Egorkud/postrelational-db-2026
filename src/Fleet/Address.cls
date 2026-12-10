/// Адреса, зберігається всередині власника (Depot)
Class Fleet.Address Extends (%SerialObject, %Populate)
{

Property City As %String(MAXLEN = 50, POPSPEC = "##class(Fleet.PopUtils).City()");

Property Street As %String(MAXLEN = 100, POPSPEC = "##class(Fleet.PopUtils).Street()");

Property Building As %String(MAXLEN = 10, POPSPEC = "##class(Fleet.PopUtils).Building()");

/// Своєї таблиці в serial-класу немає, тож запит іде по таблиці власника.
/// Скільки депо в кожному місті. Без %EXACT GROUP BY поверне назву великими літерами (КИЇВ)
Query CityStats() As %SQLQuery [ SqlProc ]
{
SELECT %EXACT(Address_City) AS City, COUNT(*) AS Depots
  FROM Fleet.Depot
 GROUP BY %EXACT(Address_City)
 ORDER BY Depots DESC
}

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
