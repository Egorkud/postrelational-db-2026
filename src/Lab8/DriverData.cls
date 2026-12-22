/// Дані водія для обміну через REST (JSON) і SOAP (XML).
/// Окремий клас, щоб не додавати адаптери у Fleet.Driver
Class Lab8.DriverData Extends (%RegisteredObject, %JSON.Adaptor, %XML.Adaptor)
{

/// зайві поля в JSON не вважаємо помилкою
Parameter %JSONIGNOREINVALIDFIELD = 1;

/// outputonly: ID, вік та ім'я наставника клієнт бачить, але змінити не може
Property Id As %Integer(%JSONINCLUDE = "outputonly");

Property FullName As %String(MAXLEN = 100);

Property LicenseNumber As %String(MAXLEN = 20);

/// і в JSON, і в XML сам перетворюється у вигляд 1985-04-12
Property BirthDate As %Date;

Property Age As %Integer(%JSONINCLUDE = "outputonly");

Property LicenseCategories As list of %String;

Property MentorId As %Integer;

Property MentorName As %String(%JSONINCLUDE = "outputonly", MAXLEN = 100);

}
