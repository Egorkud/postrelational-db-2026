/// Лаба 8: створення, редагування і видалення водія через REST та SOAP.
/// Запуск: do ##class(Lab8.Main).Run()
Class Lab8.Main Extends %RegisteredObject
{

ClassMethod Run()
{
    set oldIO = ##class(%SYS.NLS.Device).SetIO("UTF8")
    write "Водіїв до перевірки: ", ..Count(), !
    do ..DemoRest()
    do ..DemoSoap()
    write !, "Водіїв після перевірки: ", ..Count(), !
    write "Сторінка: http://localhost:52773/fleet/drivers.csp", !
    do ##class(%SYS.NLS.Device).SetIO(oldIO)
}

ClassMethod DemoRest() [ Private ]
{
    write !, "=== REST ===", !
    set driver = {"FullName": "Тест Рест Іванович", "LicenseNumber": "ТСТ000001", "BirthDate": "1990-05-17", "LicenseCategories": ["B", "C"], "MentorId": 1}
    set id = ..Rest("POST", "", driver).Id
    quit:id=""
    set driver.FullName = "Тест Рест Петрович", driver.LicenseCategories = ["B", "C", "D"]
    do ..Rest("PUT", "/" _ id, driver)
    do ..Rest("GET", "/" _ id)
    do ..Rest("DELETE", "/" _ id)

    write "-- помилки --", !
    do ..Rest("GET", "/" _ id)
    do ..Rest("POST", "", {"FullName": "Дубль Посвідчення", "LicenseNumber": "ВХА123456"})
    do ..Rest("POST", "", {"LicenseNumber": "ТСТ000002"})
    do ..Rest("DELETE", "/1")
}

/// Друкує запит і відповідь, повертає відповідь як об'єкт
ClassMethod Rest(method, path, body = "") As %DynamicObject [ Private ]
{
    set r = ##class(%Net.HttpRequest).%New()
    set r.Server = "localhost", r.Port = 52773
    set r.ContentType = "application/json", r.ContentCharset = "utf-8"
    if $isobject(body) do r.EntityBody.Write(body.%ToJSON())
    set sc = r.Send(method, "/fleet/api/drivers" _ path)
    if $$$ISERR(sc) { do $system.Status.DisplayError(sc) quit {} }
    set text = ""
    if $isobject(r.HttpResponse.Data) set text = r.HttpResponse.Data.Read()
    write method, " /drivers", path, " -> ", r.HttpResponse.StatusCode, " ", text, !
    quit $select($extract(text) = "{": {}.%FromJSON(text), 1: {})
}

ClassMethod DemoSoap() [ Private ]
{
    write !, "=== SOAP ===", !
    set c = ##class(Lab8.SoapCaller).%New()
    set d = c.NewDriver("Тест Соап Іванович", "ТСТ000003", "1992-11-03", "B, D", 1)
    set id = "", error = c.Save(.id, d)
    write "CreateDriver -> ", $select(error="": "ID " _ id, 1: error), !
    quit:error'=""
    set d.FullName = "Тест Соап Петрович"
    write "UpdateDriver -> ", $select(c.Save(.id, d)="": "OK", 1: "помилка"), !
    set error = c.Get(id, .got)
    write "GetDriver -> ", got.FullName, ", ", $zdate(got.BirthDate, 3), ", ", got.Age, " р., наставник ", got.MentorName, !
    write "DeleteDriver -> ", $select(c.Delete(id)="": "OK", 1: "помилка"), !

    write "-- помилки --", !
    write "GetDriver -> ", c.Get(id, .got), !
    write "DeleteDriver -> ", c.Delete(1), !
    set new = "", d.LicenseNumber = "ВХА123456"
    write "CreateDriver -> ", c.Save(.new, d), !
}

ClassMethod Count() As %Integer [ Private ]
{
    &sql(SELECT COUNT(*) INTO :n FROM Fleet.Driver)
    quit n
}

}
