/// Генератори тестових даних для %Populate. Стандартні з %PopulateUtils дають англійські імена й міста,
/// тому для автопарку свої. Підключаються так: POPSPEC = "##class(Fleet.PopUtils).Plate()".
/// Лічильники для унікальних значень лежать у ^||Fleet.Pop (глобал процесу, зникає сам).
Class Fleet.PopUtils
{

/// випадковий елемент зі списку $lb
ClassMethod Pick(list As %List) As %String
{
    quit $listget(list, $random($listlength(list)) + 1)
}

/// n випадкових цифр з ведучими нулями
ClassMethod Digits(n As %Integer) As %String
{
    quit $translate($justify($random(10 ** n), n), " ", "0")
}

/// держномер АА1234ВС: код регіону, 4 цифри, серія з літер, які однаково пишуться кирилицею і латиницею
ClassMethod Plate() As %String
{
    set abc = "АВЕІКМНОРСТХ"
    set region = ..Pick($listbuild("АА", "КА", "АІ", "ВС", "ВН", "АХ", "ВІ"))
    quit region _ ..Digits(4) _ $extract(abc, $random(12) + 1) _ $extract(abc, $random(12) + 1)
}

/// номер посвідчення як у Lab4: ВХА123456
ClassMethod LicenseNumber() As %String
{
    quit ..Pick($listbuild("ВХА", "ВХК", "ВХМ", "АХК", "КХА")) _ ..Digits(6)
}

/// прізвища на -енко, -чук, -ук однакові для чоловіків і жінок, тож вибираємо стать лише для імені й по батькові
ClassMethod FullName() As %String
{
    set last = ..Pick($listbuild("Шевченко", "Коваленко", "Бондаренко", "Ткаченко", "Кравчук", "Олійник", "Мельничук", "Поліщук", "Лисенко", "Марченко", "Савчук", "Руденко"))
    if $random(2) {
        set first = ..Pick($listbuild("Олександр", "Іван", "Андрій", "Микола", "Сергій", "Василь", "Юрій", "Петро"))
        set middle = ..Pick($listbuild("Іванович", "Петрович", "Миколайович", "Олегович", "Сергійович", "Васильович"))
    } else {
        set first = ..Pick($listbuild("Олена", "Наталія", "Ірина", "Оксана", "Тетяна", "Марія"))
        set middle = ..Pick($listbuild("Іванівна", "Петрівна", "Миколаївна", "Олегівна", "Сергіївна", "Василівна"))
    }
    quit last _ " " _ first _ " " _ middle
}

/// водієві від 21 до 65 років
ClassMethod BirthDate() As %Date
{
    quit +$horolog - (21 * 365) - $random(44 * 365)
}

ClassMethod LicenseCategory() As %String
{
    quit ..Pick($listbuild("B", "C", "CE", "D", "DE", "C1"))
}

ClassMethod DriverNote() As %String
{
    quit ..Pick($listbuild("Без ДТП за останні 5 років.", "Пройшов курс водіння електробуса.", "Працює лише в денну зміну.", "Має допуск до перевезення небезпечних вантажів.", "Випробувальний термін до кінця кварталу.", "Нагороджений як кращий водій року."))
}

/// номер у назві з лічильника, тому назви не повторюються (Name унікальна)
ClassMethod DepotName() As %String
{
    set district = ..Pick($listbuild("Борщагівка", "Дарниця", "Оболонь", "Троєщина", "Теремки", "Поділ"))
    quit "Автопарк №" _ $increment(^||Fleet.Pop("depot")) _ " " _ district
}

ClassMethod City() As %String
{
    quit ..Pick($listbuild("Київ", "Київ", "Київ", "Бровари", "Бориспіль", "Ірпінь", "Вишгород"))
}

ClassMethod Street() As %String
{
    quit ..Pick($listbuild("вул. Борщагівська", "вул. Бориспільська", "просп. Перемоги", "вул. Кирилівська", "вул. Велика Окружна", "вул. Промислова", "просп. Бандери"))
}

/// номер будинку, іноді з літерою: 15, 154А
ClassMethod Building() As %String
{
    quit ($random(200) + 1) _ $select($random(4)=0: ..Pick($listbuild("А", "Б", "В")), 1: "")
}

/// ключ масиву Contacts: хто на зв'язку
ClassMethod ContactRole() As %String
{
    quit ..Pick($listbuild("dispatcher", "mechanic", "director", "duty"))
}

ClassMethod Phone() As %String
{
    quit "+38044" _ ..Digits(7)
}

ClassMethod Cargo() As %String
{
    quit ..Pick($listbuild("будматеріали", "палети", "сипучі вантажі", "запчастини", "пошта", "продукти", "меблі"))
}

ClassMethod ServiceWork() As %String
{
    quit ..Pick($listbuild("Планове ТО-1", "Планове ТО-2, заміна мастила і фільтрів", "Заміна гальмівних колодок", "Сезонна заміна шин", "Заміна ременя ГРМ", "Діагностика ходової", "Ремонт кондиціонера"))
}

/// дата ТО за останні 5 років
ClassMethod PastDate() As %Date
{
    quit +$horolog - $random(5 * 365)
}

/// код маршруту: А автобусний, В вантажний; номер з лічильника, бо Code унікальний
ClassMethod RouteCode() As %String
{
    quit ..Pick($listbuild("А", "В")) _ "-" _ $increment(^||Fleet.Pop("route"))
}

/// "звідки - куди", кінцеві різні
ClassMethod RouteName() As %String
{
    set places = $listbuild("Борщагівка", "Вокзальна", "Дарниця", "Бровари", "Оболонь", "Святошин", "Аеропорт Бориспіль", "Склад Троєщина")
    set from = ..Pick(places)
    for { set to = ..Pick(places) quit:to'=from }
    quit from _ " - " _ to
}

ClassMethod StopName() As %String
{
    quit ..Pick($listbuild("ст. м. Борщагівська", "вул. Гната Юри", "пл. Галицька", "Залізничний вокзал", "Палац спорту", "Лівобережна", "Ринок", "Лікарня", "Університет", "Кінотеатр", "Площа Перемоги"))
}

/// рейси за останній місяць і на два тижні вперед
ClassMethod TripDate() As %Date
{
    quit +$horolog - 30 + $random(45)
}

/// PNG 1x1 як заглушка фото (те саме, що в Lab4)
ClassMethod PhotoBytes() As %String
{
    quit $system.Encryption.Base64Decode("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==")
}

}
