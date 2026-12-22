/// REST-сервіс: ресурс /drivers, дані в JSON
Class Lab8.Rest Extends %CSP.REST
{

Parameter CHARSET = "utf-8";

Parameter CONTENTTYPE = "application/json";

/// тіло запиту приходить в UTF-8, без цього кирилиця зіпсується
Parameter CONVERTINPUTSTREAM = 1;

XData UrlMap [ XMLNamespace = "http://www.intersystems.com/urlmap" ]
{
<Routes>
  <Route Url="/drivers" Method="GET" Call="GetAll"/>
  <Route Url="/drivers" Method="POST" Call="Create"/>
  <Route Url="/drivers/:id" Method="GET" Call="GetOne"/>
  <Route Url="/drivers/:id" Method="PUT" Call="Update"/>
  <Route Url="/drivers/:id" Method="DELETE" Call="Delete"/>
</Routes>
}

ClassMethod GetAll() As %Status
{
    set list = ##class(Lab8.DriverLogic).GetAll()
    write "["
    for i = 1:1:list.Count() {
        write:i>1 ","
        do list.GetAt(i).%JSONExport()
    }
    write "]"
    quit $$$OK
}

ClassMethod GetOne(id As %String) As %Status
{
    set data = ##class(Lab8.DriverLogic).Get(id)
    quit:'$isobject(data) ..Fail(..#HTTP404NOTFOUND, "Водія з ID " _ id _ " немає")
    quit data.%JSONExport()
}

/// 201 і адреса нового ресурсу в Location
ClassMethod Create() As %Status
{
    set sc = ..ReadBody(.data)
    if $$$ISOK(sc) set id = "", sc = ##class(Lab8.DriverLogic).Save(.id, data)
    quit:$$$ISERR(sc) ..Fail(..#HTTP400BADREQUEST, ##class(Lab8.DriverLogic).ErrorText(sc))
    set %response.Status = ..#HTTP201CREATED
    do %response.SetHeader("Location", "/fleet/api/drivers/" _ id)
    quit ..GetOne(id)
}

ClassMethod Update(id As %String) As %Status
{
    quit:'##class(Lab8.DriverLogic).Exists(id) ..Fail(..#HTTP404NOTFOUND, "Водія з ID " _ id _ " немає")
    set sc = ..ReadBody(.data)
    if $$$ISOK(sc) set sc = ##class(Lab8.DriverLogic).Save(.id, data)
    quit:$$$ISERR(sc) ..Fail(..#HTTP400BADREQUEST, ##class(Lab8.DriverLogic).ErrorText(sc))
    quit ..GetOne(id)
}

/// 204: видалено, тіла відповіді немає. 409: на водія ще посилаються
ClassMethod Delete(id As %String) As %Status
{
    quit:'##class(Lab8.DriverLogic).Exists(id) ..Fail(..#HTTP404NOTFOUND, "Водія з ID " _ id _ " немає")
    set sc = ##class(Lab8.DriverLogic).Delete(id)
    quit:$$$ISERR(sc) ..Fail(..#HTTP409CONFLICT, ##class(Lab8.DriverLogic).ErrorText(sc))
    set %response.Status = ..#HTTP204NOCONTENT
    quit $$$OK
}

ClassMethod ReadBody(Output data As Lab8.DriverData) As %Status [ Private ]
{
    set data = ##class(Lab8.DriverData).%New()
    quit:'$isobject(%request.Content) $$$ERROR($$$GeneralError, "Порожнє тіло запиту")
    quit data.%JSONImport(%request.Content)
}

ClassMethod Fail(httpStatus As %String, text As %String) As %Status [ Private ]
{
    set %response.Status = httpStatus
    write {"error": (text)}.%ToJSON()
    quit $$$OK
}

}
