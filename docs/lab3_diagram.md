# Лабораторна 3. Діаграма класів "Автопарк"

Пакет `Fleet`. За цією діаграмою будуються класи в П4 і далі, а в П8 колекції MongoDB.

```mermaid
classDiagram
    direction TB

    class Vehicle {
        <<abstract, Persistent>>
        +PlateNumber : %String [Required, Unique, MINLEN=8, MAXLEN=8]
        +Model : %String [MAXLEN=50]
        +ManufactureYear : %Integer [MINVAL=1990, MAXVAL=2030]
        +Mileage : %Integer [MINVAL=0]
        +Photo : %Stream.GlobalBinary
        +ServiceHistory : list of ServiceRecord
        +KmSinceService : %Integer [Calculated]
        +Depot : Depot [one]
    }

    class Bus {
        <<Persistent>>
        +SeatCount : %Integer [MINVAL=8, MAXVAL=120]
        +IsLowFloor : %Boolean
    }

    class Truck {
        <<Persistent>>
        +MaxLoadTons : %Numeric [MINVAL=0.5, MAXVAL=40]
        +AllowedCargo : list of %String
    }

    class Car {
        <<Persistent>>
        +ComfortClass : %String [VALUELIST: економ, бізнес]
    }

    class Depot {
        <<Persistent>>
        +Name : %String [Required, Unique]
        +Address : Address
        +Contacts : array of %String
        +Vehicles : Vehicle [many]
    }

    class Address {
        <<Serial>>
        +City : %String
        +Street : %String
        +Building : %String
    }

    class ServiceRecord {
        <<Serial>>
        +ServiceDate : %Date
        +AtKm : %Integer
        +Description : %String
    }

    class Driver {
        <<Persistent>>
        +FullName : %String [Required, MINLEN=5, MAXLEN=100]
        +LicenseNumber : %String [Required, Unique]
        +BirthDate : %Date
        +Age : %Integer [Calculated]
        +LicenseCategories : list of %String
        +Mentor : Driver
        +Notes : %Stream.GlobalCharacter
    }

    class Route {
        <<Persistent>>
        +Code : %String [Required, Unique]
        +Name : %String
        +DistanceKm : %Numeric [MINVAL=0.1]
        +Stops : RouteStop [children]
    }

    class RouteStop {
        <<Persistent>>
        +Name : %String [Required]
        +OrderNo : %Integer [MINVAL=1]
        +MinutesFromStart : %Integer [MINVAL=0]
        +Route : Route [parent]
    }

    class Trip {
        <<Persistent>>
        +TripNumber : %String [Required, Unique]
        +TripDate : %Date [Required]
        +Status : %String [VALUELIST: заплановано, виконано, скасовано]
        +ActualKm : %Numeric [MINVAL=0]
        +Vehicle : Vehicle
        +Driver : Driver
        +Route : Route
    }

    Vehicle <|-- Bus
    Vehicle <|-- Truck
    Vehicle <|-- Car

    Depot "1" o-- "0..*" Vehicle : one-many
    Route "1" *-- "0..*" RouteStop : parent-children

    Depot *-- "1" Address : вбудований
    Vehicle *-- "0..*" ServiceRecord : list вбудованих

    Trip --> "1" Vehicle : посилання
    Trip --> "1" Driver : посилання
    Trip --> "1" Route : посилання
    Driver --> "0..1" Driver : Mentor
```

## Позначення

| На діаграмі | Що означає в IRIS |
|---|---|
| `<<abstract>>` | клас `[ Abstract ]`, екземплярів не має, лише нащадки |
| `<<Persistent>>` | `Extends %Persistent`, має власний ID і зберігається в БД сам |
| `<<Serial>>` | `Extends %SerialObject`, зберігається лише всередині об'єкта-власника |
| порожній трикутник | успадкування |
| ромб порожній, `one-many` | `Relationship` з `Cardinality = one / many`, видалити Depot з машинами не можна |
| ромб зафарбований, `parent-children` | `Relationship` з `Cardinality = parent / children`, видалення Route видаляє його зупинки |
| ромб зафарбований до Serial | вбудований об'єкт (або список вбудованих) |
| стрілка | посилання на збережений об'єкт (`Property X As Fleet.Y`) |
| `Required` | обов'язкова властивість, без неї `%Save()` поверне помилку |
| `Unique` | унікальний індекс `Index ... On ... [ Unique ]` |
| `MINVAL/MAXVAL`, `MINLEN/MAXLEN` | параметри типу даних, перевіряються при `%ValidateObject()` і `%Save()` |
| `Calculated` | значення не зберігається, рахується методом `AgeGet()` |

## Відповідність завданню

| Вимога | Де на діаграмі |
|---|---|
| Успадкування від абстрактного класу | `Vehicle` [abstract] → `Bus`, `Truck`, `Car` |
| Атомарні властивості | `Model`, `ManufactureYear`, `SeatCount`, `TripDate` тощо |
| Посилання на інший клас | `Trip.Vehicle`, `Trip.Driver`, `Trip.Route` |
| Посилання на свій клас | `Driver.Mentor` |
| Вбудований об'єкт | `Depot.Address` (`Address` serial) |
| Колекція-список простих типів | `Driver.LicenseCategories`, `Truck.AllowedCargo` |
| Колекція-список об'єктів | `Vehicle.ServiceHistory` (list of `ServiceRecord`) |
| Колекція-масив | `Depot.Contacts` (ключ "phone", "email" → значення) |
| Бінарний потік | `Vehicle.Photo` |
| Символьний потік | `Driver.Notes` |
| One-many | `Depot` ↔ `Vehicle` |
| Parent-children | `Route` ↔ `RouteStop` |
| Обчислювана властивість | `Driver.Age` з `BirthDate`, `Vehicle.KmSinceService` з `Mileage` і `ServiceHistory` (додано в П5) |
| Обов'язкова властивість | `Vehicle.PlateNumber`, `Driver.FullName`, `Route.Code` та ін. |
| Унікальна властивість | `Vehicle.PlateNumber`, `Driver.LicenseNumber`, `Depot.Name` та ін. |
| Обмеження значень | `ManufactureYear` 1990..2030, `SeatCount` 8..120, `FullName` 5..100 символів |
