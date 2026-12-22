/// Операції з водіями. REST і SOAP викликають ці методи, тому перевірки в одному місці
Class Lab8.DriverLogic Extends %RegisteredObject
{

ClassMethod Exists(id As %String) As %Boolean
{
    quit:id="" 0
    quit ##class(Fleet.Driver).%ExistsId(id)
}

/// Fleet.Driver -> DriverData, порожній рядок, якщо такого водія немає
ClassMethod Get(id As %String) As Lab8.DriverData
{
    quit:'..Exists(id) ""
    set drv = ##class(Fleet.Driver).%OpenId(id)
    set data = ##class(Lab8.DriverData).%New()
    set data.Id = id
    set data.FullName = drv.FullName
    set data.LicenseNumber = drv.LicenseNumber
    set data.BirthDate = drv.BirthDate
    set data.Age = drv.Age
    for i = 1:1:drv.LicenseCategories.Count() do data.LicenseCategories.Insert(drv.LicenseCategories.GetAt(i))
    if $isobject(drv.Mentor) {
        set data.MentorId = drv.Mentor.%Id()
        set data.MentorName = drv.Mentor.FullName
    }
    quit data
}

ClassMethod GetAll() As %ListOfObjects
{
    set list = ##class(%ListOfObjects).%New()
    &sql(DECLARE AllCur CURSOR FOR SELECT %ID INTO :id FROM Fleet.Driver ORDER BY %ID)
    &sql(OPEN AllCur)
    for {
        &sql(FETCH AllCur)
        quit:SQLCODE'=0
        do list.Insert(..Get(id))
    }
    &sql(CLOSE AllCur)
    quit list
}

/// Порожній id: створити, інакше змінити. Після створення id повертається назад
ClassMethod Save(ByRef id As %String, data As Lab8.DriverData) As %Status
{
    if id = "" {
        set drv = ##class(Fleet.Driver).%New()
    } else {
        quit:'..Exists(id) $$$ERROR($$$GeneralError, "Водія з ID " _ id _ " немає")
        set drv = ##class(Fleet.Driver).%OpenId(id)
    }

    set sc = ..CheckMentor(id, data.MentorId)
    quit:$$$ISERR(sc) sc
    set license = $zstrip(data.LicenseNumber, "<>W")
    set sc = ..CheckLicense(id, license)
    quit:$$$ISERR(sc) sc

    set drv.FullName = $zstrip(data.FullName, "<>W")
    set drv.LicenseNumber = license
    set drv.BirthDate = data.BirthDate
    do drv.LicenseCategories.Clear()
    for i = 1:1:data.LicenseCategories.Count() {
        set cat = $zconvert($zstrip(data.LicenseCategories.GetAt(i), "<>W"), "U")
        if (cat '= "") && ('drv.LicenseCategories.Find(cat)) do drv.LicenseCategories.Insert(cat)
    }
    if data.MentorId = "" {
        set drv.Mentor = ""
    } else {
        do drv.MentorSetObjectId(data.MentorId)
    }

    // Required, MINLEN та інші обмеження перевіряє сам Fleet.Driver
    set sc = drv.%Save()
    if $$$ISOK(sc) set id = drv.%Id()
    quit sc
}

/// На водія можуть посилатись рейси та учні. IRIS таке видалення дозволить,
/// але посилання стане висячим, тому відмовляємо самі
ClassMethod Delete(id As %String) As %Status
{
    quit:'..Exists(id) $$$ERROR($$$GeneralError, "Водія з ID " _ id _ " немає")
    &sql(SELECT COUNT(*) INTO :trips FROM Fleet.Trip WHERE Driver = :id)
    &sql(SELECT COUNT(*) INTO :pupils FROM Fleet.Driver WHERE Mentor = :id)
    if trips || pupils {
        quit $$$ERROR($$$GeneralError, "Водія не можна видалити: рейсів " _ trips _ ", учнів " _ pupils)
    }
    quit ##class(Fleet.Driver).%DeleteId(id)
}

/// Текст помилки для клієнта. У власних повідомлень прибираємо службове "ERROR #5001:"
ClassMethod ErrorText(sc As %Status) As %String
{
    set text = $system.Status.GetErrorText(sc)
    if $system.Status.GetErrorCodes(sc) = 5001 set text = $piece(text, ": ", 2, $length(text, ": "))
    quit text
}

/// Unique в класі теж спрацює, але тут зрозуміліший текст для користувача
ClassMethod CheckLicense(id As %String, license As %String) As %Status [ Private ]
{
    quit:license="" $$$OK
    quit:'##class(Fleet.Driver).LicenseNumberIdxExists(license, .found) $$$OK
    quit:found=id $$$OK
    quit $$$ERROR($$$GeneralError, "Посвідчення " _ license _ " вже має інший водій")
}

/// Наставник має існувати, і ланцюжок наставників не може повернутись до цього ж водія
ClassMethod CheckMentor(id As %String, mentorId As %String) As %Status [ Private ]
{
    quit:mentorId="" $$$OK
    quit:'..Exists(mentorId) $$$ERROR($$$GeneralError, "Наставника з ID " _ mentorId _ " немає")
    set sc = $$$OK, cur = mentorId
    while cur '= "" {
        if cur = id { set sc = $$$ERROR($$$GeneralError, "Водій не може бути наставником сам собі, навіть через інших") quit }
        quit:$data(seen(cur))
        set seen(cur) = ""
        set cur = ##class(Fleet.Driver).%OpenId(cur).MentorGetObjectId()
    }
    quit sc
}

}
