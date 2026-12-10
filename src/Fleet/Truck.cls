Class Fleet.Truck Extends Fleet.Vehicle
{

/// вантажопідйомність у тоннах
Property MaxLoadTons As %Numeric(MAXVAL = 40, MINVAL = 0.5, SCALE = 1);

/// які вантажі можна возити
Property AllowedCargo As list of %String(POPSPEC = "##class(Fleet.PopUtils).Cargo():3");

Method ModelName() As %String
{
    quit ##class(Fleet.PopUtils).Pick($listbuild("МАЗ-6312", "КрАЗ-65055", "Iveco Daily", "Volvo FH", "DAF XF"))
}

/// вантажівки, які візьмуть вантаж такої ваги
Query ForLoad(tons As %Numeric) As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT %ID, PlateNumber, Model, MaxLoadTons, Depot->Name AS Depot
  FROM Fleet.Truck
 WHERE MaxLoadTons >= :tons
 ORDER BY MaxLoadTons
}

Storage Default
{
<Data name="TruckDefaultData">
<Subscript>"Truck"</Subscript>
<Value name="1">
<Value>MaxLoadTons</Value>
</Value>
<Value name="2">
<Value>AllowedCargo</Value>
</Value>
</Data>
<DefaultData>TruckDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
