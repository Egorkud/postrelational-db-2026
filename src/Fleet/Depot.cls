/// Автопарк (депо), до якого приписані машини
Class Fleet.Depot Extends (%Persistent, %Populate)
{

Property Name As %String(MAXLEN = 100, POPSPEC = "##class(Fleet.PopUtils).DepotName()") [ Required ];

/// вбудований об'єкт, окремої таблиці для адрес немає
Property Address As Fleet.Address;

/// ключ це тип або роль контакту ("phone", "dispatcher"), значення сам контакт.
/// POPSPEC для масиву "значення:скільки максимум:ключ"
Property Contacts As array of %String(MAXLEN = 100, POPSPEC = "##class(Fleet.PopUtils).Phone():3:##class(Fleet.PopUtils).ContactRole()");

/// сторона "many": видалити депо, поки в ньому є машини, не вийде
Relationship Vehicles As Fleet.Vehicle [ Cardinality = many, Inverse = Depot ];

Index NameIdx On Name [ Unique ];

Storage Default
{
<Data name="Contacts">
<Attribute>Contacts</Attribute>
<Structure>subnode</Structure>
<Subscript>"Contacts"</Subscript>
</Data>
<Data name="DepotDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>Name</Value>
</Value>
<Value name="3">
<Value>Address</Value>
</Value>
</Data>
<DataLocation>^Fleet.DepotD</DataLocation>
<DefaultData>DepotDefaultData</DefaultData>
<IdLocation>^Fleet.DepotD</IdLocation>
<IndexLocation>^Fleet.DepotI</IndexLocation>
<StreamLocation>^Fleet.DepotS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
