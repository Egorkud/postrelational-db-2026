/// Адреса автопарку
Class Lab1.Address Extends %RegisteredObject
{

Property City As %String;

Property Street As %String;

/// рядок, бо буває "12А" чи "5/2"
Property Building As %String;

Method ToString() As %String
{
    quit "м. "_..City_", "_..Street_", "_..Building
}

}
