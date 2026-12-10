Class Fleet.Driver Extends (%Persistent, %Populate)
{

/// ПІБ
Property FullName As %String(MAXLEN = 100, MINLEN = 5, POPSPEC = "##class(Fleet.PopUtils).FullName()") [ Required ];

/// номер посвідчення водія
Property LicenseNumber As %String(MAXLEN = 20, POPSPEC = "##class(Fleet.PopUtils).LicenseNumber()") [ Required ];

Property BirthDate As %Date(POPSPEC = "##class(Fleet.PopUtils).BirthDate()");

/// не зберігається, рахується з BirthDate: в об'єкті через AgeGet(), у SQL через SqlComputeCode
Property Age As %Integer [ Calculated, SqlComputed, SqlComputeCode = {set {Age} = ##class(Fleet.Driver).CalcAge({BirthDate})} ];

/// категорії прав: B, C, D ...  POPSPEC для списку "метод:скільки максимум"
Property LicenseCategories As list of %String(MAXLEN = 5, POPSPEC = "##class(Fleet.PopUtils).LicenseCategory():3");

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

/// %Populate викликає перед збереженням кожного згенерованого водія
Method OnPopulate() As %Status [ ServerOnly = 1 ]
{
    // категорії генеруються незалежно і можуть повторитись, лишаємо унікальні.
    // список може вийти й порожнім, а B у водія автопарку є завжди
    set cat("B") = ""
    for i = 1:1:..LicenseCategories.Count() set cat(..LicenseCategories.GetAt(i)) = ""
    do ..LicenseCategories.Clear()
    set c = "" for { set c = $order(cat(c)) quit:c=""  do ..LicenseCategories.Insert(c) }
    // наставник (його %Populate бере випадково з уже збережених) має бути старшим
    if $isobject(..Mentor), ..Mentor.BirthDate >= ..BirthDate set ..Mentor = ""
    // потоки %Populate сам не заповнює
    do ..Notes.WriteLine(##class(Fleet.PopUtils).DriverNote())
    quit $$$OK
}

/// водії-учні разом із наставником: Mentor->FullName це посилання класу на самого себе
Query WithMentor() As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT %ID, FullName, Age, Mentor->FullName AS Mentor, Mentor->Age AS MentorAge
  FROM Fleet.Driver
 WHERE Mentor IS NOT NULL
 ORDER BY FullName
}

/// Друкує рейси водія через вбудований курсор і повертає, скільки км він проїхав
Method PrintTrips() As %Numeric
{
    set id = ..%Id(), total = 0
    &sql(DECLARE TripCur CURSOR FOR
         SELECT TripNumber, TripDate, Status, ActualKm, Route->Code, Vehicle->PlateNumber
           INTO :num, :date, :status, :km, :route, :plate
           FROM Fleet.Trip
          WHERE Driver = :id
          ORDER BY TripDate)
    &sql(OPEN TripCur)
    quit:SQLCODE'=0 0
    for {
        &sql(FETCH TripCur)
        quit:SQLCODE'=0
        write "   ", num, " ", $zdate(date, 3), "  ", route, "  ", plate, "  ", status, ", ", km, " км", !
        set total = total + km
    }
    &sql(CLOSE TripCur)
    quit total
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
