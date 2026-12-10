/// Меню для роботи з ^Fleet. Усі дані вводяться з клавіатури.
/// Запуск: do ##class(Lab2.Main).Run()
Class Lab2.Main Extends %RegisteredObject
{

/// друкувати прочитане: потрібно, коли відповіді йдуть з файлу, а не з клавіатури
Property Echo As %Boolean [ InitialExpression = 0 ];

ClassMethod Run(echo As %Boolean = 0)
{
    set oldIO = ##class(%SYS.NLS.Device).SetIO("UTF8")
    set menu = ..%New()
    set menu.Echo = echo
    do menu.Loop()
    do ##class(%SYS.NLS.Device).SetIO(oldIO)
}

Method Loop() [ Private ]
{
    do ..ShowMenu()
    for {
        set choice = ..Ask("Пункт меню (? - меню, 0 - вихід)")
        quit:(choice="0")||(choice="")
        if choice = "?" do ..ShowMenu() continue

        set sc = $$$OK
        if choice = 1 { do ##class(Lab2.FleetGlobal).ShowFleet() }
        elseif choice = 2 { set sc = ..AddDepot() }
        elseif choice = 3 { set sc = ..AddVehicle() }
        elseif choice = 4 { set sc = ..AddTrip() }
        elseif choice = 5 { set sc = ..TripsInPeriod() }
        elseif choice = 6 { set sc = ##class(Lab2.FleetGlobal).VehicleReport(..Ask("Депо"), ..AskPlate()) }
        elseif choice = 7 { do ##class(Lab2.FleetGlobal).DriverTrips(..Ask("ПІБ водія")) }
        elseif choice = 8 { do ..CheckNode() }
        elseif choice = 9 { do ##class(Lab2.FleetGlobal).Dump() }
        elseif choice = 10 { set sc = ..MoveVehicle() }
        elseif choice = 11 { set sc = ..DeleteTrip() }
        elseif choice = 12 { set sc = ..WriteOff() }
        elseif choice = 13 { do ..KillAll() }
        else { write !, "Немає такого пункту" }

        if $$$ISERR(sc) write !, "Помилка: ", $system.Status.GetErrorText(sc)
        write !
    }
}

ClassMethod ShowMenu() [ Private ]
{
    write !, "========== Автопарк (^Fleet) =========="
    write !, " 1 Показати автопарк        8 Перевірити вузол"
    write !, " 2 Додати депо              9 Весь вміст глобалу"
    write !, " 3 Додати машину           10 Перевести машину в інше депо"
    write !, " 4 Додати рейс             11 Видалити рейс"
    write !, " 5 Рейси машини за період  12 Списати машину"
    write !, " 6 Звіт по машині          13 Видалити весь глобал"
    write !, " 7 Рейси водія              0 Вихід"
}

Method AddDepot() As %Status [ Private ]
{
    set depot = ..Ask("Назва депо")
    set city = ..Ask("Місто")
    set address = ..Ask("Адреса")
    set phone = ..Ask("Телефон")
    set sc = ##class(Lab2.FleetGlobal).AddDepot(depot, city, address, phone)
    if $$$ISOK(sc) write !, "Депо ", depot, " додано"
    quit sc
}

Method AddVehicle() As %Status [ Private ]
{
    set depot = ..Ask("Депо")
    set plate = ..AskPlate()
    set type = ..Ask("Тип (Автобус, Вантажівка, Легковик)")
    set model = ..Ask("Модель")
    set year = ..Ask("Рік випуску")
    set rate = ..Ask("Тариф, грн за км")
    set sc = ##class(Lab2.FleetGlobal).AddVehicle(depot, plate, type, model, year, rate)
    if $$$ISOK(sc) write !, "Машину ", plate, " додано в депо ", depot
    quit sc
}

Method AddTrip() As %Status [ Private ]
{
    set depot = ..Ask("Депо")
    set plate = ..AskPlate()
    set date = ..AskDate("Дата (дд.мм.рррр)")
    set driver = ..Ask("ПІБ водія")
    set route = ..Ask("Маршрут")
    set km = ..Ask("Кілометраж")
    set sc = ##class(Lab2.FleetGlobal).AddTrip(depot, plate, date, driver, route, km, .num, .price)
    if $$$ISOK(sc) write !, "Рейс № ", num, " записано, вартість ", $fnumber(price, "", 2), " грн"
    quit sc
}

Method TripsInPeriod() As %Status [ Private ]
{
    set depot = ..Ask("Депо")
    set plate = ..AskPlate()
    set from = ..AskDate("З дати")
    set to = ..AskDate("По дату")
    quit ##class(Lab2.FleetGlobal).TripsInPeriod(depot, plate, from, to)
}

/// Порожня відповідь означає, що глибше не йдемо
Method CheckNode() [ Private ]
{
    set (plate, date) = ""
    set depot = ..Ask("Депо (Enter - корінь глобалу)")
    if depot '= "" set plate = ..AskPlate("Номер машини (Enter - вузол депо)")
    if plate '= "" set date = ..Ask("Дата (Enter - вузол машини)")
    if date '= "" {
        set date = ##class(Lab2.FleetGlobal).DateIn(date)
        if date < 0 write !, "Неправильна дата" quit
    }
    do ##class(Lab2.FleetGlobal).CheckNode(depot, plate, date)
}

Method MoveVehicle() As %Status [ Private ]
{
    set from = ..Ask("З депо")
    set plate = ..AskPlate()
    set to = ..Ask("У депо")
    set sc = ##class(Lab2.FleetGlobal).MoveVehicle(from, plate, to)
    if $$$ISOK(sc) write !, plate, " тепер у депо ", to, " разом з історією рейсів"
    quit sc
}

Method DeleteTrip() As %Status [ Private ]
{
    set depot = ..Ask("Депо")
    set plate = ..AskPlate()
    set date = ..AskDate("Дата рейсу")
    set num = ..Ask("№ рейсу")
    set sc = ##class(Lab2.FleetGlobal).DeleteTrip(depot, plate, date, num)
    if $$$ISOK(sc) write !, "Рейс видалено"
    quit sc
}

Method WriteOff() As %Status [ Private ]
{
    set depot = ..Ask("Депо")
    set plate = ..AskPlate()
    set sc = ##class(Lab2.FleetGlobal).WriteOff(depot, plate)
    if $$$ISOK(sc) write !, plate, " списано, рейси лишились в історії"
    quit sc
}

Method KillAll() [ Private ]
{
    if ..Ask("Точно видалити весь ^Fleet? (так/ні)") '= "так" write !, "Скасовано" quit
    do ##class(Lab2.FleetGlobal).KillAll()
    write !, "Глобал ^Fleet видалено"
}

Method Ask(prompt As %String) As %String [ Private ]
{
    // змінну в read не можна дати як підказку, read її заповнить, тому окремий write
    write !, prompt, ": "
    read answer
    if ..Echo write answer
    quit $zstrip(answer, "<>W")
}

/// Номер завжди великими літерами, щоб "aa1234bh" і "AA1234BH" були однією машиною
Method AskPlate(prompt As %String = "Номер машини") As %String [ Private ]
{
    quit $zconvert(..Ask(prompt), "U")
}

Method AskDate(prompt As %String) As %Integer [ Private ]
{
    quit ##class(Lab2.FleetGlobal).DateIn(..Ask(prompt))
}

}
