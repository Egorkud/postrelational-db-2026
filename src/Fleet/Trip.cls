/// Рейс: яка машина, з яким водієм, яким маршрутом і коли
Class Fleet.Trip Extends (%Persistent, %Populate)
{

Property TripNumber As %String(MAXLEN = 20) [ Required ];

Property TripDate As %Date(POPSPEC = "##class(Fleet.PopUtils).TripDate()") [ Required ];

Property Status As %String(VALUELIST = ",заплановано,виконано,скасовано");

/// фактично проїхали, км
Property ActualKm As %Numeric(MINVAL = 0, SCALE = 1);

/// звичайні посилання: у БД лежить лише ID
Property Vehicle As Fleet.Vehicle;

Property Driver As Fleet.Driver;

Property Route As Fleet.Route;

/// IdKey: номер рейсу і є ID об'єкта, тому окремого вузла індексу в ^Fleet.TripI більше немає,
/// а дані лежать як ^Fleet.TripD("2026-1201-01"). Після збереження номер змінити не можна
Index TripNumberIdx On TripNumber [ IdKey, Unique ];

/// рейси за період з даними пов'язаних об'єктів через неявне з'єднання ->,
/// Vehicle->Depot->Name це вже два переходи: рейс -> машина -> депо
Query ByPeriod(from As %Date, to As %Date) As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT %ID, TripDate, Status, ActualKm, Vehicle->PlateNumber AS Plate,
       Vehicle->Depot->Name AS Depot, Driver->FullName AS Driver, Route->Code AS Route
  FROM Fleet.Trip
 WHERE TripDate BETWEEN :from AND :to
 ORDER BY TripDate, TripNumber
}

/// Пошук рейсів за довільним набором умов (динамічний SQL).
/// Порожній аргумент означає "не фільтрувати", тому текст WHERE складається під час виконання,
/// а значення йдуть окремо через ?, щоб не клеїти їх у рядок запиту
ClassMethod Search(status As %String = "", driverName As %String = "", minKm As %Numeric = "") As %Integer
{
    set sql = "SELECT TripNumber, Status, ActualKm, Driver->FullName AS Driver, Route->Code AS Route FROM Fleet.Trip"
    set where = "", n = 0
    if status '= "" set where = where _ " AND Status = ?", n = n + 1, args(n) = status
    // %STARTSWITH: можна шукати лише за прізвищем
    if driverName '= "" set where = where _ " AND Driver->FullName %STARTSWITH ?", n = n + 1, args(n) = driverName
    if minKm '= "" set where = where _ " AND ActualKm >= ?", n = n + 1, args(n) = minKm
    if where '= "" set sql = sql _ " WHERE " _ $extract(where, 6, *)
    set sql = sql _ " ORDER BY TripNumber"
    write "   ", sql, !

    set st = ##class(%SQL.Statement).%New()
    set sc = st.%Prepare(sql)
    if $$$ISERR(sc) { do $system.Status.DisplayError(sc) quit -1 }
    // args... передає масив args(1..n) як окремі аргументи
    set args = n
    set rs = st.%Execute(args...)
    while rs.%Next() {
        write "   ", rs.TripNumber, "  ", rs.Status, "  ", rs.ActualKm, " км  ", rs.Driver, "  ", rs.Route, !
    }
    quit rs.%ROWCOUNT
}

/// Закрити рейс: простий вбудований UPDATE. Він запускає тригер LogStatus,
/// який допише кілометри до пробігу машини. Повертає SQLCODE (100: такого рейсу немає)
ClassMethod Complete(tripNumber As %String, km As %Numeric) As %Integer
{
    &sql(UPDATE Fleet.Trip SET Status = 'виконано', ActualKm = :km WHERE TripNumber = :tripNumber)
    quit SQLCODE
}

/// Після зміни статусу пишемо запис у журнал ^Fleet.TripLog, а коли рейс виконано,
/// додаємо його кілометри до пробігу машини. row/object: спрацьовує і на SQL UPDATE, і на %Save()
Trigger LogStatus [ Event = UPDATE, Foreach = row/object, Time = AFTER ]
{
    if {Status*C} {
        set ^Fleet.TripLog($increment(^Fleet.TripLog)) = $listbuild({%%ID}, {Status*O}, {Status*N}, $zdatetime($horolog, 3))
        if {Status*N} = "виконано" {
            new km, vid, SQLCODE
            // пробіг цілий, тому кілометри рейсу округлюємо
            set km = $normalize({ActualKm*N}, 0), vid = {Vehicle*N}
            &sql(UPDATE Fleet.Vehicle SET Mileage = Mileage + :km WHERE ID = :vid)
        }
    }
}

/// номер, статус і кілометраж залежать від дати й маршруту, тому їх ставимо вже після генерації
Method OnPopulate() As %Status [ ServerOnly = 1 ]
{
    // формат як у Lab4: 2026-1201-01, порядковий номер у межах дня
    set ymd = $zdate(..TripDate, 8)
    set ..TripNumber = $extract(ymd, 1, 4) _ "-" _ $extract(ymd, 5, 8) _ "-" _ $translate($justify($increment(^||Fleet.Pop("trip", ymd)), 2), " ", "0")
    if ..TripDate > +$horolog {
        set ..Status = "заплановано"
        set ..ActualKm = 0
    } elseif $random(10) = 0 {
        set ..Status = "скасовано"
        set ..ActualKm = 0
    } else {
        // фактично трохи більше за довжину маршруту: заправка, об'їзди
        set ..Status = "виконано"
        set ..ActualKm = ..Route.DistanceKm + ($random(16) / 10)
    }
    quit $$$OK
}

Storage Default
{
<Data name="TripDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>TripNumber</Value>
</Value>
<Value name="3">
<Value>TripDate</Value>
</Value>
<Value name="4">
<Value>Status</Value>
</Value>
<Value name="5">
<Value>ActualKm</Value>
</Value>
<Value name="6">
<Value>Vehicle</Value>
</Value>
<Value name="7">
<Value>Driver</Value>
</Value>
<Value name="8">
<Value>Route</Value>
</Value>
</Data>
<DataLocation>^Fleet.TripD</DataLocation>
<DefaultData>TripDefaultData</DefaultData>
<IdLocation>^Fleet.TripD</IdLocation>
<IndexLocation>^Fleet.TripI</IndexLocation>
<StreamLocation>^Fleet.TripS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
