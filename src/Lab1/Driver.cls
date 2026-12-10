Class Lab1.Driver Extends %RegisteredObject
{

/// після стількох штрафних балів водія відсторонюють
Parameter MAXPENALTY = 10;

Property FullName As %String;

Property LicenseNumber As %String;

Property ExperienceYears As %Integer;

/// категорії посвідчення: B, C, D...
Property LicenseCategories As list Of %String;

Property PenaltyPoints As %Integer [ InitialExpression = 0, Private ];

/// Можна передати одну категорію або кілька: AddCategories("B") / AddCategories("B","C","D")
Method AddCategories(categories... As %String)
{
    for i = 1:1:$get(categories) {
        set cat = $zconvert(categories(i), "U")
        if ..LicenseCategories.Find(cat) = "" do ..LicenseCategories.Insert(cat)
    }
}

/// Яку категорію треба, знає сама машина (поліморфний виклик)
Method CanDrive(vehicle As Lab1.Vehicle) As %Boolean
{
    if ..IsSuspended() quit 0
    quit (..LicenseCategories.Find(vehicle.GetRequiredLicense()) '= "")
}

Method AddPenalty(points As %Integer)
{
    set ..PenaltyPoints = ..PenaltyPoints + points
}

Method GetPenaltyPoints() As %Integer
{
    quit ..PenaltyPoints
}

Method IsSuspended() As %Boolean
{
    quit (..PenaltyPoints >= ..#MAXPENALTY)
}

Method Describe() As %String
{
    set cats = ""
    for i = 1:1:..LicenseCategories.Count() {
        set cats = cats_$select(i > 1: ",", 1: "")_..LicenseCategories.GetAt(i)
    }
    quit ..FullName_" (посв. "_..LicenseNumber_", кат. "_cats_", стаж "_..ExperienceYears_" р.)"
}

}
