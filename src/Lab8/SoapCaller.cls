/// Виклики згенерованого SOAP-клієнта Lab8.Client для сторінок
Class Lab8.SoapCaller Extends %RegisteredObject
{

/// дані водія з форми -> об'єкт, який розуміє клієнт
ClassMethod NewDriver(fullName, license, birthDate, categories, mentorId) As Lab8.Client.DriverData
{
    set d = ##class(Lab8.Client.DriverData).%New()
    set d.FullName = fullName, d.LicenseNumber = license, d.MentorId = mentorId
    // незрозуміла дата дасть "", а не помилку
    set d.BirthDate = $zdateh(birthDate, 3,,,,,,, "")
    for i = 1:1:$length(categories, ",") {
        set cat = $zstrip($piece(categories, ",", i), "<>W")
        if cat '= "" do d.LicenseCategories.Insert(cat)
    }
    quit d
}

ClassMethod Get(id, Output driver) As %String
{
    set client = ##class(Lab8.Client.DriverServiceSoap).%New(), error = ""
    try { set driver = client.GetDriver(id) } catch ex { set error = ..Error(client, ex), driver = "" }
    quit error
}

/// Повертає текст помилки або ""
ClassMethod Save(ByRef id, driver As Lab8.Client.DriverData) As %String
{
    set client = ##class(Lab8.Client.DriverServiceSoap).%New(), error = ""
    try {
        if id = "" { set id = client.CreateDriver(driver) } else { do client.UpdateDriver(id, driver) }
    } catch ex { set error = ..Error(client, ex) }
    quit error
}

ClassMethod Delete(id) As %String
{
    set client = ##class(Lab8.Client.DriverServiceSoap).%New(), error = ""
    try { do client.DeleteDriver(id) } catch ex { set error = ..Error(client, ex) }
    quit error
}

/// Текст сервісу лежить у SoapFault. Якщо його немає, то сервіс узагалі не відповів
ClassMethod Error(client, ex As %Exception.AbstractException) As %String [ Private ]
{
    if $isobject(client.SoapFault) quit client.SoapFault.faultstring
    quit $select($get(%objlasterror)'="": $system.Status.GetErrorText(%objlasterror), 1: ex.DisplayString())
}

}
