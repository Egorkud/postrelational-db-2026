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

/// депо в місті, адреса вбудована, тому в SQL її поля виглядають як Address_City
Query ByCity(city As %String) As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT %ID, Name, Address_Street, Address_Building
  FROM Fleet.Depot
 WHERE Address_City = :city
 ORDER BY Name
}

/// скільки машин приписано до депо: простий вбудований SELECT, рядок результату один
Method VehicleCount() As %Integer
{
    set id = ..%Id()
    &sql(SELECT COUNT(*) INTO :cnt FROM Fleet.Vehicle WHERE Depot = :id)
    quit $select(SQLCODE=0: cnt, 1: 0)
}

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
