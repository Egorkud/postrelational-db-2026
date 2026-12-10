Class Fleet.Driver Extends %Persistent
{

/// ПІБ
Property FullName As %String(MAXLEN = 100, MINLEN = 5) [ Required ];

/// номер посвідчення водія
Property LicenseNumber As %String(MAXLEN = 20) [ Required ];

Property BirthDate As %Date;

/// не зберігається, рахується з BirthDate: в об'єкті через AgeGet(), у SQL через SqlComputeCode
Property Age As %Integer [ Calculated, SqlComputed, SqlComputeCode = {set {Age} = ##class(Fleet.Driver).CalcAge({BirthDate})} ];

/// категорії прав: B, C, D ...
Property LicenseCategories As list of %String(MAXLEN = 5);

/// досвідчений водій, який навчає цього (посилання на свій же клас)
Property Mentor As Fleet.Driver;

Property Notes As %Stream.GlobalCharacter;

Index LicenseNumberIdx On LicenseNumber [ Unique ];

/// метод-вираз: при компіляції виклик Age просто підміняється цим виразом
Method AgeGet() As %Integer [ CodeMode = expression, ServerOnly = 1 ]
{
..CalcAge(..BirthDate)
}

/// повних років на сьогодні; дати як YYYYMMDD, тоді різниця \ 10000 дає вік
ClassMethod CalcAge(birthDate As %Date) As %Integer
{
    quit:birthDate="" ""
    quit ($zdate(+$horolog, 8) - $zdate(birthDate, 8)) \ 10000
}

Storage Default
{
<Data name="DriverDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>FullName</Value>
</Value>
<Value name="3">
<Value>LicenseNumber</Value>
</Value>
<Value name="4">
<Value>BirthDate</Value>
</Value>
<Value name="5">
<Value>LicenseCategories</Value>
</Value>
<Value name="6">
<Value>Mentor</Value>
</Value>
<Value name="7">
<Value>Notes</Value>
</Value>
</Data>
<DataLocation>^Fleet.DriverD</DataLocation>
<DefaultData>DriverDefaultData</DefaultData>
<IdLocation>^Fleet.DriverD</IdLocation>
<IndexLocation>^Fleet.DriverI</IndexLocation>
<StreamLocation>^Fleet.DriverS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
