/// Вебзастосунки /fleet (сторінки і SOAP) та /fleet/api (REST) і роль для них
Class Lab8.Setup Extends %RegisteredObject
{

Parameter ROLE = "Lab8Fleet";

ClassMethod Run(path As %String) As %Status
{
    set sc = ..Apps(path)
    if $$$ISERR(sc) { do $system.Status.DisplayError(sc) quit sc }
    // об'єктам вистачає доступу до бази, а SQL на сторінках потребує ще й прав на таблиці
    for sql = "GRANT SELECT ON Fleet.Driver TO " _ ..#ROLE, "GRANT SELECT ON Fleet.Trip TO " _ ..#ROLE {
        set rs = ##class(%SQL.Statement).%ExecDirect(, sql)
        if rs.%SQLCODE < 0 write "SQL ", rs.%SQLCODE, " ", rs.%Message, !
    }
    write "Вебзастосунки готові", !
    quit $$$OK
}

/// Безпека налаштовується лише в %SYS
ClassMethod Apps(path As %String) As %Status [ Private ]
{
    set role = ..#ROLE
    new $namespace
    set $namespace = "%SYS"
    if '##class(Security.Roles).Exists(role) {
        set sc = ##class(Security.Roles).Create(role, "ЛР8: доступ до автопарку", "%DB_USER:RW")
        quit:$$$ISERR(sc) sc
    }
    // 64: вхід без пароля. Роль діє лише всередині цих застосунків
    set page("NameSpace") = "USER", page("AutheEnabled") = 64, page("MatchRoles") = ":" _ role
    set page("Path") = path, page("ServeFiles") = 1, page("AutoCompile") = 0
    // сесія сторінок живе 2 хв без запитів, а не 15: у Community мало місць у ліцензії
    set page("Timeout") = 120
    set sc = ..App("/fleet", .page)
    quit:$$$ISERR(sc) sc

    set rest("NameSpace") = "USER", rest("AutheEnabled") = 64, rest("MatchRoles") = ":" _ role
    set rest("DispatchClass") = "Lab8.Rest"
    quit ..App("/fleet/api", .rest)
}

ClassMethod App(name As %String, ByRef props) As %Status [ Private ]
{
    if ##class(Security.Applications).Exists(name) quit ##class(Security.Applications).Modify(name, .props)
    quit ##class(Security.Applications).Create(name, .props)
}

/// Клієнт SOAP генерується з WSDL, як це робить майстер у Studio
ClassMethod MakeClient() As %Status
{
    set reader = ##class(%SOAP.WSDL.Reader).%New()
    set reader.CompileFlags = "ck-d"
    set sc = reader.Process("http://localhost:52773/fleet/Lab8.Soap.cls?WSDL=1", "Lab8.Client")
    if $$$ISERR(sc) { do $system.Status.DisplayError(sc) } else { write "SOAP-клієнт згенеровано", ! }
    quit sc
}

}
