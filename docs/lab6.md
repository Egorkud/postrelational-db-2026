# Лабораторна 6. SQL у класах: запити, динамічний і вбудований SQL, тригер, IdKey

У класи `Fleet` додано запити, методи з SQL і тригер. Демо в `Lab6.Main`.

Запуск: `bash scripts/lab6_run.sh`. Скрипт спершу запускає `lab4_run.sh` (компіляція `Fleet` і створення об'єктів з П4), потім компілює `Lab6` і виконує `Lab6.Main.Run()`.

## Клас як таблиця

| Об'єктне | Реляційне | У нас |
|---|---|---|
| клас | таблиця | `Fleet.Trip` |
| об'єкт | рядок | |
| ID | первинний ключ | `ID` або номер рейсу (IdKey) |
| посилання | зовнішній ключ | `Trip.Vehicle` |
| serial-об'єкт | окремі стовпці | `Address_City`, `Address_Street` |
| список | один стовпець з `$lb` | `ServiceHistory` |
| масив | окрема таблиця | `Fleet.Depot_Contacts` |
| запит | збережена процедура | `Query ... [ SqlProc ]` |

Serial-класи (`Address`, `ServiceRecord`) своєї таблиці не мають, тому їхні запити йдуть по таблиці власника.

## Запити класу

**%SQLQuery**: у тілі звичайний SELECT, аргументи підставляються як `:ім'я`.

```
Query ByRoute(code As %String) As %SQLQuery(CONTAINID = 1) [ SqlProc ]
{
SELECT %ID, Route->Code AS Route, OrderNo, Name, MinutesFromStart
  FROM Fleet.RouteStop
 WHERE Route->Code = :code
 ORDER BY OrderNo
}
```

`CONTAINID = 1` означає, що перша колонка містить ID. `SqlProc` робить запит збереженою процедурою: без нього `%PrepareClassQuery` дає `SQLCODE -428 Stored Procedure not found`.

| Клас | Запит | Що повертає |
|---|---|---|
| Depot | `ByCity(city)` | депо міста |
| Address | `CityStats()` | скільки депо в кожному місті (GROUP BY) |
| Vehicle | `ByDepot(depotName)` | машини депо за назвою |
| Vehicle | `NeedService(limitKm)` **%Query** | машини, яким пора на ТО |
| Bus | `LowFloor(minSeats)` | низькопідлогові автобуси |
| Truck | `ForLoad(tons)` | вантажівки під вагу |
| Car | `ByComfort(comfort)` | легковики класу комфорту |
| ServiceRecord | `ByPlate(plate)` **%Query** | історія ТО машини рядками |
| Driver | `WithMentor()` | учні з наставниками |
| Route | `Summary()` | кількість зупинок і час у дорозі (підзапити) |
| RouteStop | `ByRoute(code)` | розклад маршруту |
| Trip | `ByPeriod(from, to)` | рейси за період |

**%Query (на COS)**: у визначенні лише аргументи і `ROWSPEC` (колонки), а дані дають три методи:

- `<Запит>Execute(ByRef qHandle, аргументи...)`: підготовка, у нас збирає всі рядки в `qHandle`;
- `<Запит>Fetch(ByRef qHandle, ByRef Row, ByRef AtEnd)`: віддає наступний рядок як `$lb`, у кінці `Row = ""`, `AtEnd = 1`;
- `<Запит>Close(ByRef qHandle)`: прибирання.

Префікс методів має збігатися з назвою запиту (у підручнику `ByPrice` і `BPriceExecute`, так не скомпілюється). COS потрібен там, де SQL не впорається: `KmSinceService` рахується з вбудованого списку ТО, а записи `ServiceHistory` у SQL лежать одним стовпцем, і розгорнути їх у рядки простіше кодом.

Запуск запиту класу:

```
set st = ##class(%SQL.Statement).%New(1)
do st.%PrepareClassQuery("Fleet.Trip", "ByPeriod")
do st.%Execute(from, to).%Display()

set rs = ##class(%ResultSet).%New("Fleet.Vehicle:NeedService")   // старіший спосіб
do rs.Execute(10000)
while rs.Next() { write rs.Data("Plate"), ! }
```

## Неявне з'єднання ->

`Поле->Властивість` переходить по посиланню без JOIN. Працює в SELECT, WHERE і ORDER BY, можна ланцюжком:

```
SELECT Vehicle->PlateNumber, Vehicle->Depot->Name, Driver->FullName, Route->Code FROM Fleet.Trip
SELECT FullName, Mentor->FullName FROM Fleet.Driver           -- посилання на свій клас
SELECT Route->Code, Name FROM Fleet.RouteStop                  -- від дочірньої до батьківської
```

Якщо посилання порожнє, `->` дає NULL, рядок не зникає (як LEFT JOIN).

Види з'єднань в IRIS SQL: внутрішнє (INNER), зовнішні (LEFT, RIGHT, FULL), перехресне (CROSS) і неявне (`->`).

## Динамічний SQL

Текст запиту складається під час виконання. `Trip.Search(status, driverName, minKm)` додає умову в WHERE лише для непорожніх аргументів, значення передаються через `?`:

```
set st = ##class(%SQL.Statement).%New()
set sc = st.%Prepare(sql)
set rs = st.%Execute(args...)
while rs.%Next() { write rs.TripNumber, " ", rs.Driver, ! }
```

`%New(режим)`: 0 логічний, 1 ODBC, 2 для відображення. Результат це `%SQL.StatementResult`: `%Next()`, `rs.Колонка` або `%Get("Колонка")`, `%GetData(n)`, `%Display()`, `%ROWCOUNT`. Компілятор такий запит не перевіряє, помилку покаже `%Prepare`.

## Вбудований SQL

`&sql(...)` компілюється разом з методом. Змінні ObjectScript пишуться як `:змінна`. Результат у `SQLCODE`: 0 успіх, 100 нічого не знайдено, < 0 помилка.

**Простий**: INSERT, UPDATE, DELETE, DDL, GRANT/REVOKE і SELECT одного рядка.

```
Method VehicleCount() As %Integer          // Depot
{
    set id = ..%Id()
    &sql(SELECT COUNT(*) INTO :cnt FROM Fleet.Vehicle WHERE Depot = :id)
    quit $select(SQLCODE=0: cnt, 1: 0)
}

ClassMethod Complete(tripNumber, km)       // Trip
{
    &sql(UPDATE Fleet.Trip SET Status = 'виконано', ActualKm = :km WHERE TripNumber = :tripNumber)
    quit SQLCODE
}
```

**Курсор**: для кількох рядків. DECLARE, OPEN, FETCH у циклі до `SQLCODE '= 0`, CLOSE. Приклад `Driver.PrintTrips()`:

```
&sql(DECLARE TripCur CURSOR FOR
     SELECT TripNumber, ActualKm, Route->Code INTO :num, :km, :route
       FROM Fleet.Trip WHERE Driver = :id ORDER BY TripDate)
&sql(OPEN TripCur)
for { &sql(FETCH TripCur) quit:SQLCODE'=0  set total = total + km }
&sql(CLOSE TripCur)
```

Ім'я курсора унікальне в межах класу. Курсор також використано в `Vehicle.NeedServiceExecute`.

## Тригер

```
Trigger LogStatus [ Event = UPDATE, Foreach = row/object, Time = AFTER ]
{
    if {Status*C} {
        set ^Fleet.TripLog($increment(^Fleet.TripLog)) = $listbuild({%%ID}, {Status*O}, {Status*N}, ...)
        if {Status*N} = "виконано" { ... UPDATE Fleet.Vehicle SET Mileage = Mileage + :km ... }
    }
}
```

- `Event`: INSERT, UPDATE, DELETE або кілька через `/`; `Time`: BEFORE або AFTER.
- `Foreach = row/object`: спрацьовує і на SQL, і на `%Save()`/`%DeleteId()`. Просто `row` лише на SQL.
- `{поле*O}` старе значення, `{поле*N}` нове, `{поле*C}` чи змінилось, `{%%ID}` ID рядка, `{%%OPERATION}` операція.
- У BEFORE-тригері `set %ok = 0, %msg = "..."` скасовує операцію.

Демо: `Trip.Complete` (SQL) закриває рейс, і пробіг машини зростає на кілометри рейсу. Зміна статусу через `%Save()` теж потрапляє в журнал. Якщо UPDATE нічого не знайшов (SQLCODE 100), тригер не спрацьовує.

## IdKey замість Unique

```
Index TripNumberIdx On TripNumber [ IdKey, Unique ];
```

IdKey робить значення властивості ідентифікатором об'єкта. Було (`Unique`):

```
^Fleet.TripD(1)=$lb("","2026-1201-01",67905,"виконано",14.8,"1","2","1")
^Fleet.TripI("TripNumberIdx"," 2026-1201-01",1)=""
```

Стало (`IdKey`):

```
^Fleet.TripD("2026-1201-01")=$lb("","2026-1201-01",67905,"виконано",14.8,"1","2","1")
```

- ID тепер номер рейсу, лічильника ID немає, `%OpenId("2026-1201-01")`;
- окремого вузла індексу немає, пошук за номером іде прямо по глобалу даних;
- унікальність гарантується самим ключем;
- властивість IdKey після збереження змінити не можна;
- `%KillExtent` такого класу вже не чистить `^Fleet.TripI`, старий індекс після зміни треба видалити вручну (`kill ^Fleet.TripI`).

Для IdKey обрано `Trip.TripNumber`, бо номер рейсу природний і незмінний, а на рейси ніхто не посилається. У `Lab4.Main` довелось замінити `%OpenId(1)` на `%OpenId("2026-1201-01")`.

## Контрольні запитання

**1. Які є види запитів?**
Запити класу (`Query`) на SQL (`%SQLQuery`) і на ObjectScript (`%Query`), а також довільні SQL-запити: динамічні (`%SQL.Statement`) і вбудовані (`&sql`). У нас `Trip.ByPeriod` на SQL, `Vehicle.NeedService` на COS.

**2. Які є види з'єднань?**
Внутрішнє, ліве/праве/повне зовнішнє, перехресне і неявне (`->`). Неявне буває через посилання (`Trip.Vehicle->PlateNumber`) і через відношення parent-children (`RouteStop.Route->Code`).

**3. Які є види вбудованого SQL?**
Прості вирази і курсори. Простий повертає щонайбільше один рядок (`Depot.VehicleCount`), курсор проходить по багатьох (`Driver.PrintTrips`).

**4. Які є види методів-запитів?**
На базі SQL (`%SQLQuery`, тіло це SELECT) і на базі коду (`%Query` з методами Execute, Fetch, Close). Приклади: `RouteStop.ByRoute` і `ServiceRecord.ByPlate`.

**5. Які класи використовуються для роботи з динамічним SQL?**
`%SQL.Statement` (підготовка і виконання) і `%SQL.StatementResult` (результат). Старіші: `%ResultSet.SQL` і `%Library.ResultSet` з `%DynamicQuery:SQL`.

**6. Який клас використовується для роботи з методом-запитом в класі?**
`%Library.ResultSet`: `%New("Fleet.Vehicle:NeedService")`, потім `Execute`, `Next`, `Data("Plate")`. Або `%SQL.Statement.%PrepareClassQuery`, як у `Lab6.Main.RunQuery`.

**7. Які функції потрібно реалізувати для роботи з вбудованим курсором?**
DECLARE (оголосити з SELECT), OPEN, FETCH у циклі з перевіркою SQLCODE, CLOSE. Для методу-запиту %Query аналогічні методи `Execute`, `Fetch`, `Close`.

**8. Який формат роботи з вбудованими запитами?**
`&sql(SQL-вираз)`, змінні через двокрапку (`:id`, `INTO :cnt`), рядки в одинарних лапках, дати у внутрішньому форматі. Після виконання перевіряється `SQLCODE`.

**9. Які запити можна реалізовувати, використовуючи простий вбудований SQL?**
INSERT, UPDATE, DELETE, DDL, GRANT/REVOKE і SELECT, що повертає один рядок (з кількох береться перший). У нас `UPDATE` у `Trip.Complete` і `SELECT COUNT(*)` у `Depot.VehicleCount`.
