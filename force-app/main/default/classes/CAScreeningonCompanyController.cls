/************************************************************************************************************************************************
CA ScreeningCompany Controller class
*************************************************************************************************************************************************
* @description Method to call it in the flow builder to automate the screening process.
Author:        Jyothi Obillaneni 
TestClass:     CAScreeningCompanyController_test
************************************************************************************************************************************************/
public with sharing class CAScreeningonCompanyController {
    public static boolean isVerified = false;
    /************************************************************************************************************************************************
* @description Calling method from flow to initiate screening
* @param recordId to stores the id of the current record
************************************************************************************************************************************************/
    @InvocableMethod
    public static void getCAScreeningResults(list<string>recordId) 
    {
        system.debug('recordId---'+recordId);
        CAScreeningCompany_Queueable screeningCheck=new CAScreeningCompany_Queueable(recordId);
        system.enqueueJob(screeningCheck);
    }
}