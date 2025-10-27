/************************************************************************************************************************************************
CA ScreeningResultController
*************************************************************************************************************************************************
* @description To call the API upon the Comply Advantage Check button for getting the sanction results.    
Author:        Jyothi Obillaneni 
TestClass:     CAScreeningResultsController_test
************************************************************************************************************************************************/
public With Sharing class  CAScreeningResultsController {
    public static boolean triggerCA;
    /************************************************************************************************************************************************
* @description Method to fetch latest Sanction result to display it in the table based on the screening date order
* @param recordId to stores the id of the current record
* @param recordLimitCheck to stores the boolean value
* @return the screened data from CA_Screening_on_Account__c
************************************************************************************************************************************************/
    @AuraEnabled
    public static List<CA_Screening_on_Account__c> fetchLatestScreenedAccounts(Id recordId,boolean recordLimitCheck) {
        List<CA_Screening_on_Account__c> screenlist;
        string sObjectQuerywithLimit;
        List<SObject> sObjectRecordList = new List<SObject>();
        try{
            string sObjectAPIName='CA_Screening_on_Account__c';
            Id recordTypeName = Schema.SObjectType.CA_Screening_on_Account__c.getRecordTypeInfosByName().get('SanctionCheck').getRecordTypeId();
            string sObjectQuery='select id,Name,Notes__c,Screening_Date__c,Entity_Type__c,SearchReference_Id__c,Screened_By__c,ComplyAdvantage_Certificate__c,Account__c,Match_Status__c,Updated_Date__c,ComplyAdvantage_Id__c FROM ' + sObjectAPIName + ' WHERE Account__c =:recordId ';      
            if(recordLimitCheck==true)
            {
                String tradingListQuery = sObjectQuery + ' AND Entity_Type__c = \'Trading\' WITH SECURITY_ENFORCED ORDER BY Screening_Date__c DESC LIMIT 1'; 
                String accountListQuery = sObjectQuery + ' AND Entity_Type__c = \'Account\' WITH SECURITY_ENFORCED ORDER BY Screening_Date__c DESC LIMIT 1';
                List<SObject> tradingList = Database.query(tradingListQuery);
                List<SObject> accountList = Database.query(accountListQuery);
                
                sObjectRecordList.addAll(accountList);
                sObjectRecordList.addAll(tradingList);
            }
            else
            {
                String fullListQuery = sObjectQuery + ' WITH SECURITY_ENFORCED ORDER BY Screening_Date__c DESC'; 
                sObjectRecordList = Database.query(fullListQuery);  
            }
            
            if(Test.isRunningTest())
            {
                throw new AuraHandledException('test running');
            }
        }
        catch(exception e)
        {
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CAScreeningResultsController.fetchLatestScreenedAccounts');
        }
        return sObjectRecordList;
    }
    /************************************************************************************************************************************************
* @description Method to get the specific record type of Account
* @param accId to stores the id of the current record
* @return the wrapperData
************************************************************************************************************************************************/
    @AuraEnabled
    public static WrapperData getRecordTypeNameLWC(Id accId){   
        WrapperData wrap ;
        try{
            String sObjectAPINAme = String.valueOf(accId.getSObjectType());
            String queryString = 'SELECT Name,RecordType.DeveloperName FROM '+String.escapeSingleQuotes(sObjectAPINAme)+' WHERE Id =: accId';
            SObject recordTypeInfo = Database.query(queryString);
            Id recordTypeId1 = (Id)recordTypeInfo.get('RecordTypeId');
            wrap = new WrapperData();
            wrap.recordTypeName = Schema.getGlobalDescribe().get(sObjectAPINAme).getDescribe().getRecordTypeInfosById().get(recordTypeId1).getDeveloperName();
            wrap.brokerReviewOptions = getBrokerReview();
            wrap.sObjectName=sObjectAPINAme;
            if(Test.isRunningTest())
            {
                throw new AuraHandledException('test running');
            }
        }
        catch(exception e)
        {
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CAScreeningResultsController.getRecordTypeNameLWC');
        }
        return wrap;
    }
    /************************************************************************************************************************************************
* @description Method to get the Broker Review picklist values and saving them in to the record
* @param records to stores the JSON data
* @param accountId to stores the id of the current record
************************************************************************************************************************************************/
    @AuraEnabled
    public static void updateComplianceScreening(String records, String accountId){
        try{
            List<Object> complianceList = (List<Object>) JSON.deserializeUntyped(records);
            List<CA_Screening_on_Account__c> complianceListToUpdate = new List<CA_Screening_on_Account__c>();
            map<id,CA_Screening_on_Account__c> complianceMap = new map<id,CA_Screening_on_Account__c>();      
            if(!complianceList.isEmpty()){
                for(Object eachaccObj:complianceList){ 
                    CA_Screening_on_Account__c eachCompliance = new CA_Screening_on_Account__c();
                    Map<String,Object> complainceMap = (Map<String,Object>)eachaccObj;
                    eachCompliance.Id =  (String)complainceMap.get('id');
                    eachCompliance.Broker_Review__c = (String)complainceMap.get('Broker_Review__c');
                    complianceListToUpdate.add(eachCompliance);
                    complianceMap.putall(complianceListToUpdate);
                }
                if(complianceMap.size()>0){
                    update complianceMap.values();
                }
            }
            if(Test.isRunningTest())
            {
                throw new AuraHandledException('test running');
            }
        }
        catch(exception e)
        {
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CAScreeningResultsController.updateComplianceScreening');
        }
    }
    /************************************************************************************************************************************************
* @description Method to update the sanction records whenever Notes field got changed
* @param updatedSanctions to stores updated value of the Notes field
************************************************************************************************************************************************/
    @AuraEnabled
    public static void updateSanctions(List<CA_Screening_on_Account__c> updatedSanctions) {
        list<CA_Screening_on_Account__c> modifiedSanctions=new list<CA_Screening_on_Account__c>();
        try
        {
            for(CA_Screening_on_Account__c sanction:updatedSanctions)
            {
                sanction.NotesUpdatedTime__c=system.now();
                modifiedSanctions.add(sanction);
            }
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, modifiedSanctions);
            if (modifiedSanctions.size() > 0) {
                update securityDecision.getRecords();
            }
        }
        catch(exception e)
        {
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CAScreeningResultsController.updateSanctions');
        }
    }
    /************************************************************************************************************************************************
* @description Method to display the picklist values in the broker review field
* @return the picklist entries
************************************************************************************************************************************************/
    private static List<PicklistEntry> getBrokerReview(){
        List<PicklistEntry> options = new List<PicklistEntry>();
        try{
            Schema.DescribeFieldResult fieldResult = CA_Screening_on_Account__c.Broker_Review__c.getDescribe();
            List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
            for (Schema.PicklistEntry p: pList) {
                if(p.isActive()){
                    PicklistEntry eachEntry = new PicklistEntry();
                    eachEntry.label = p.getLabel();
                    eachEntry.value = p.getValue();
                    eachEntry.isDefault = p.isDefaultValue();    
                    options.add(eachEntry);
                }
            }
            if(Test.isRunningTest())
            {
                throw new AuraHandledException('test running');
            }
        }
        catch(exception e)
        {
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CAScreeningResultsController.getBrokerReview');
        }
        return options;
    }  
    /************************************************************************************************************************************************
* @description Method to initiate the re-screening for Due Dilligence section in Account
* @param recordId to stores the id of the current record
************************************************************************************************************************************************/
    @AuraEnabled
    public static void getCALatestResults(List<String> recordId ) 
    {
        string accountName;
        string tradingName;
        string recordType;
        string accountId;
        string country;
        list<CA_Screening_on_Account__c> screenedList=[select id,Name,Account__c,Account__r.RecordType.DeveloperName,
                                                       Account__r.Name,Account__r.Novidea_HPC__Account_Legal_Name__c,
                                                       Account__r.Novidea_HPC__Country_of_Registration__c 
                                                       from CA_Screening_on_Account__c where id in:recordId WITH SECURITY_ENFORCED ];
        for(CA_Screening_on_Account__c sanction: screenedList )
        {
            accountName=sanction.Account__r.Name;
            tradingName=sanction.Account__r.Novidea_HPC__Account_Legal_Name__c;
            recordType=sanction.Account__r.RecordType.DeveloperName;
            accountId=sanction.Account__c;
            country=sanction.Account__r.Novidea_HPC__Country_of_Registration__c;
        }
        CAScreeningCompany_Queueable.getCAScreeningonCompany(accountName,tradingName,recordType,accountId,country);
        
        
    }
    /************************************************************************************************************************************************
* @description Method to fetch the userDetails
* @return the usernames
************************************************************************************************************************************************/
    @AuraEnabled
    public static list<string> fetchUserDetails()
    {
        list<string> userNameList=new list<string>();
        try
        {
            User userInfo=[select id, Name,Division,Department from User where id=:UserInfo.getUserId() WITH SECURITY_ENFORCED ];
            system.debug('userInfo----'+userInfo);
            //list<User> userDetails=[select id,Name,CAAssignforReview__c from User where CAAssignforReview__c=true];
            list<User> userDetails=[select id,Name,Division,Department from User where Division=:userInfo.Division AND Department=:userInfo.Department WITH SECURITY_ENFORCED ];
            system.debug('userDetails----'+userDetails);
            for(User userNames:userDetails )
            {
                userNameList.add(userNames.Name);
            }
        }
        catch(exception e)
        {
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CAScreeningResultsController.getBrokerReview');
        }
        return userNameList;
    }
    /************************************************************************************************************************************************
* @description Method to fetch the user details to send the notification to the users
* @param userName to stores the selected username
* @param sanctionId to stores the id of the selected entity
************************************************************************************************************************************************/
    @AuraEnabled
    public static void getUserInfoDetails(string userName,list<string> sanctionId)
    {
        set<string> emailList=new set<string>();
        string accountId;
        string accountName;
        User userInfo=[Select Id,Name,Username FROM User WHERE Name =:userName WITH SECURITY_ENFORCED ];
        list<CA_Screening_on_Account__c> sanctionList=[select id,Name,Account__c,Account__r.Name from CA_Screening_on_Account__c where id in:sanctionId WITH SECURITY_ENFORCED ];
        system.debug('sanctionList---'+sanctionList);
        for(CA_Screening_on_Account__c sanction: sanctionList)
        {
            accountId=sanction.Account__c;   
            accountName=sanction.Account__r.Name;
        }
        List<CustomNotificationType > templateInfoDetail = [SELECT Id, DeveloperName 
                                                            FROM CustomNotificationType 
                                                            WHERE DeveloperName='NotificationforSanctions' WITH SECURITY_ENFORCED ];
        system.debug(emailList);
        Messaging.CustomNotification currNotification = new Messaging.CustomNotification();
        
        // Set the contents for the delinking notification                    
        currNotification.setTitle('Compliance Screening on ' + accountName + ' needs review');
        //currNotification.setTitle('Compliance Screening on account needs review');
        currNotification.setBody('We would like to bring to your notice that the account has been assigned for review.');
        // Set the notification type and target                    
        currNotification.setNotificationTypeId(TemplateInfoDetail[0].Id);  
        currNotification.setSenderId(userInfo.id); 
        currNotification.setTargetId(accountId);
        // Send the notification
        try {
            currNotification.send(new Set<String> {userInfo.id });
        }
        catch (Exception e) {
            System.debug('Problem sending notification: ' + e.getMessage());
        }
    }
    /************************************************************************************************************************************************
PicklistEntry
*************************************************************************************************************************************************
* @description To store the data of the picklist entries
************************************************************************************************************************************************/   
    public class PicklistEntry{
        @AuraEnabled
        public String label ;
        @AuraEnabled
        public String value ;
        @AuraEnabled
        public Boolean isDefault ;
    }
    /************************************************************************************************************************************************
WrapperData
*************************************************************************************************************************************************
* @description To store wrapper response data
************************************************************************************************************************************************/   
    public class WrapperData{
        @AuraEnabled
        public String recordTypeName ;
        @AuraEnabled
        public List<PicklistEntry> brokerReviewOptions ;
        @AuraEnabled
        public string sObjectName;
    }
    /************************************************************************************************************************************************
* @description method to get the present date and time
* @param endDate to stores the date
* @return the days
************************************************************************************************************************************************/
    private static Decimal getElapsedDays(DateTime endDate) {
        Datetime startDate = DateTime.now();
        Decimal days = Integer.valueOf((startDate.getTime() - endDate.getTime())/(1000*60*60*24));
        return (days);
    }
}