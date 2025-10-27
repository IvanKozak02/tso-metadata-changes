/************************************************************************************************************************************************
CA Error Logger
*************************************************************************************************************************************************
* @description Class is to capture errors and store them in the  CA Error Log object
Author:        Jyothi Obillaneni 
************************************************************************************************************************************************/
public with sharing class CA_ErrorLogger {
    public String errorType;
    public String errorMsg;
    public String errorCode;
    public String errorSource;
    
    /************************************************************************************************************************************************
* @description assigning the parameter value
* @param errorType to stores the type of the error
* @param errorMsg to stores the message of the error
* @param errorCode to stores the errorcode
* @param errorSource to stores the method name
************************************************************************************************************************************************/    
    public CA_ErrorLogger(String errorType, String errorMsg, String errorCode, String errorSource) {
        this.errorType = errorType;
        this.errorMsg = errorMsg;
        this.errorCode = errorCode;
        this.errorSource = errorSource;
        this.logError();
    }
    
    /************************************************************************************************************************************************
* @description inserting the exception data into the Error log object with the details
************************************************************************************************************************************************/
    
    public void logError() {
        list<CA_Error_Log__c> errorLogs=new list<CA_Error_Log__c>();
        CA_Error_Log__c error = new CA_Error_Log__c();
        error.Code__c = this.errorCode;
        error.Error_Type__c = this.errorType;
        error.Message__c = this.errorMsg;
        error.Source__c = this.errorSource;
        error.User__c = UserInfo.getUserId();
        errorLogs.add(error);
        SObjectAccessDecision decision = Security.stripInaccessible(AccessType.CREATABLE, errorLogs);
        insert decision.getRecords();
    }
}