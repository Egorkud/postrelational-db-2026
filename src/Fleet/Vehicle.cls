/// Транспортний засіб. Сам по собі не створюється, лише Bus, Truck або Car.
/// Усі нащадки лежать в одному extent, тому номер унікальний серед усіх машин.
Class Fleet.Vehicle Extends (%Persistent, %Populate) [ Abstract ]
{

/// держномер, 8 символів: АА1234ВС
Property PlateNumber As %String(MAXLEN = 8, MINLEN = 8, POPSPEC = "##class(Fleet.PopUtils).Plate()") [ Required ];

/// крапка в POPSPEC: метод цього ж об'єкта, тож автобус отримає модель автобуса
Property Model As %String(MAXLEN = 50, POPSPEC = ".ModelName()");

Property ManufactureYear As %Integer(MAXVAL = 2030, MINVAL = 1990, POPSPEC = "Integer(2005,2026)");

/// пробіг у км
Property Mileage As %Integer(MINVAL = 0);

Property Photo As %Stream.GlobalBinary;

/// історія ТО, записи вбудовані прямо в об'єкт машини
/// у POPSPEC лише кількість, самі записи генерує Fleet.ServiceRecord
Property ServiceHistory As list of Fleet.ServiceRecord(POPSPEC = ":4");

/// скільки км проїхали після останнього ТО, не зберігається.
/// У SQL елемент списку виглядає як $lb($lb(дата, км, опис)), звідси подвійний $listget
Property KmSinceService As %Integer [ Calculated, SqlComputed, SqlComputeCode = {set {KmSinceService} = ##class(Fleet.Vehicle).CalcKmSinceService({Mileage}, $listget($listget($listget({ServiceHistory}, -1), 1), 2))} ];

/// сторона "one": машина належить одному депо
Relationship Depot As Fleet.Depot [ Cardinality = one, Inverse = Vehicles ];

Index PlateNumberIdx On PlateNumber [ Unique ];

/// без індексу на стороні one IRIS видає попередження, і пошук машин депо повільний
Index DepotIdx On Depot;

/// записи ТО додаються по черзі, тому останній у списку і є останнім ТО
Method KmSinceServiceGet() As %Integer
{
    set n = ..ServiceHistory.Count()
    quit ..CalcKmSinceService(..Mileage, $select(n:..ServiceHistory.GetAt(n).AtKm, 1:""))
}

/// без жодного ТО рахується весь пробіг
ClassMethod CalcKmSinceService(mileage As %Integer, lastServiceKm As %Integer) As %Integer
{
    quit:mileage="" ""
    quit mileage - lastServiceKm
}

/// модель для генерації даних, кожен нащадок підставляє свої марки
Method ModelName() As %String
{
    quit ""
}

/// %Populate генерує властивості незалежно, тут робимо їх узгодженими між собою
Method OnPopulate() As %Status [ ServerOnly = 1 ]
{
    set today = +$horolog
    set start = $zdateh(..ManufactureYear _ "-01-01", 3)
    set days = today - start + 1
    // 10-40 тис. км на рік
    set ..Mileage = days * ($random(31) + 10) * 1000 \ 365
    // дати ТО між випуском і сьогодні, пробіг на момент ТО пропорційний часу.
    // KmSinceService бере останній запис, тому сортуємо за датою
    for i = 1:1:..ServiceHistory.Count() {
        set rec = ..ServiceHistory.GetAt(i)
        set rec.ServiceDate = start + $random(days)
        set rec.AtKm = ..Mileage * (rec.ServiceDate - start) \ days \ 100 * 100
        set sorted(rec.ServiceDate, i) = rec
    }
    do ..ServiceHistory.Clear()
    set d = ""
    for {
        set d = $order(sorted(d)) quit:d=""
        set i = "" for { set i = $order(sorted(d, i)) quit:i=""  do ..ServiceHistory.Insert(sorted(d, i)) }
    }
    do ..Photo.Write(##class(Fleet.PopUtils).PhotoBytes())
    quit $$$OK
}

/// машини депо за його назвою: умова через неявне з'єднання Depot->Name, без JOIN
Query ByDepot(depotName As %String) As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT %ID, PlateNumber, Model, ManufactureYear, Mileage
  FROM Fleet.Vehicle
 WHERE Depot->Name = :depotName
 ORDER BY PlateNumber
}

/// Машини, яким пора на ТО: проїхали після останнього ТО не менше limitKm.
/// Запит на COS (%Query): KmSinceService рахується з вбудованого списку ТО,
/// тож відбір і сортування робимо в коді, а не в SQL
Query NeedService(limitKm As %Integer = 10000) As %Query(ROWSPEC = "Plate:%String,Type:%String,Model:%String,Mileage:%Integer,KmSinceService:%Integer,Depot:%String") [ SqlProc ]
{
}

/// збираємо всі рядки одразу в qHandle, відсортовані за KmSinceService від більшого
ClassMethod NeedServiceExecute(ByRef qHandle As %Binary, limitKm As %Integer = 10000) As %Status
{
    kill qHandle
    // вбудований курсор, а KmSinceService беремо з об'єкта, бо геттер уже знає, як його рахувати
    &sql(DECLARE NeedCur CURSOR FOR SELECT ID INTO :id FROM Fleet.Vehicle)
    &sql(OPEN NeedCur)
    for {
        &sql(FETCH NeedCur)
        quit:SQLCODE'=0
        set v = ##class(Fleet.Vehicle).%OpenId(id)
        set km = v.KmSinceService
        continue:km<limitKm
        set sorted(-km, id) = $listbuild(v.PlateNumber, v.%ClassName(), v.Model, v.Mileage, km, v.Depot.Name)
    }
    &sql(CLOSE NeedCur)
    set n = 0, k = ""
    for {
        set k = $order(sorted(k)) quit:k=""
        set id = "" for { set id = $order(sorted(k, id)) quit:id=""  set qHandle($increment(n)) = sorted(k, id) }
    }
    set qHandle = 0
    quit $$$OK
}

ClassMethod NeedServiceFetch(ByRef qHandle As %Binary, ByRef Row As %List, ByRef AtEnd As %Integer = 0) As %Status [ PlaceAfter = NeedServiceExecute ]
{
    set qHandle = qHandle + 1
    if $data(qHandle(qHandle)) {
        set Row = qHandle(qHandle)
    } else {
        set Row = "", AtEnd = 1
    }
    quit $$$OK
}

ClassMethod NeedServiceClose(ByRef qHandle As %Binary) As %Status [ PlaceAfter = NeedServiceExecute ]
{
    kill qHandle
    quit $$$OK
}

Storage Default
{
<Data name="VehicleDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>PlateNumber</Value>
</Value>
<Value name="3">
<Value>Model</Value>
</Value>
<Value name="4">
<Value>ManufactureYear</Value>
</Value>
<Value name="5">
<Value>Mileage</Value>
</Value>
<Value name="6">
<Value>Photo</Value>
</Value>
<Value name="7">
<Value>ServiceHistory</Value>
</Value>
<Value name="8">
<Value>Depot</Value>
</Value>
</Data>
<DataLocation>^Fleet.VehicleD</DataLocation>
<DefaultData>VehicleDefaultData</DefaultData>
<IdLocation>^Fleet.VehicleD</IdLocation>
<IndexLocation>^Fleet.VehicleI</IndexLocation>
<StreamLocation>^Fleet.VehicleS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
