Include %soap

/// SOAP-сервіс з тими самими операціями. WSDL: /fleet/Lab8.Soap.cls?WSDL
Class Lab8.Soap Extends %SOAP.WebService
{

Parameter SERVICENAME = "DriverService";

Parameter NAMESPACE = "http://fleet.ua/drivers";

/// Кожен виклик відкриває вебсесію, а вона займає місце в ліцензії Community.
/// Стан між викликами не потрібен, тому сесію одразу закриваємо
Method OnPreWebMethod()
{
    set %session.EndSession = 1
}

Method ListDrivers() As %ListOfObjects(ELEMENTTYPE="Lab8.DriverData") [ WebMethod ]
{
    quit ##class(Lab8.DriverLogic).GetAll()
}

Method GetDriver(id As %Integer(REQUIRED=1)) As Lab8.DriverData [ WebMethod ]
{
    set data = ##class(Lab8.DriverLogic).Get(id)
    if '$isobject(data) do ..Fail($$$ERROR($$$GeneralError, "Водія з ID " _ id _ " немає"))
    quit data
}

/// повертає ID нового водія
Method CreateDriver(driver As Lab8.DriverData(REQUIRED=1)) As %Integer [ WebMethod ]
{
    set id = ""
    set sc = ##class(Lab8.DriverLogic).Save(.id, driver)
    if $$$ISERR(sc) do ..Fail(sc)
    quit id
}

Method UpdateDriver(id As %Integer(REQUIRED=1), driver As Lab8.DriverData(REQUIRED=1)) As %Boolean [ WebMethod ]
{
    // без цієї перевірки порожній id означав би створення
    if '##class(Lab8.DriverLogic).Exists(id) do ..Fail($$$ERROR($$$GeneralError, "Водія з ID " _ id _ " немає"))
    set sc = ##class(Lab8.DriverLogic).Save(.id, driver)
    if $$$ISERR(sc) do ..Fail(sc)
    quit 1
}

Method DeleteDriver(id As %Integer(REQUIRED=1)) As %Boolean [ WebMethod ]
{
    set sc = ##class(Lab8.DriverLogic).Delete(id)
    if $$$ISERR(sc) do ..Fail(sc)
    quit 1
}

/// Помилка в SOAP повертається як Fault, після ReturnFault метод далі не виконується
Method Fail(sc As %Status) [ Private ]
{
    do ..ReturnFault(..MakeFault($$$FAULTServer, ##class(Lab8.DriverLogic).ErrorText(sc)))
}

}
