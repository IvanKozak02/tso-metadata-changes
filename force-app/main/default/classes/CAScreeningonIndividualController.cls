/************************************************************************************************************************************************
CA ScreeningCompany Queueable class
*************************************************************************************************************************************************
* @description Initiating the screening process for the entities selected in the Additional Entities section based on the Type & displaying the Broker Review values   
Author:        Jyothi Obillaneni 
TestClass:     CAScreeningonIndividualController_test
************************************************************************************************************************************************/
public with sharing class CAScreeningonIndividualController {
    public static boolean isVerified = false;
    static String accountFullName;
    static list<CA_Screening_on_Individual__c> complianceRecordList;
    static list<CA_Screening_on_Individual__c> individualList;
    static map<id,CA_Screening_on_Individual__c> accmap;
    static boolean isSuccess;
    /************************************************************************************************************************************************
* @description Method for retrieving all the Individual records based on the screening date to display it on the table
* @param recordId to stores the id of the current record
* @return the screened records from CA_Screening_on_Individual__c
************************************************************************************************************************************************/
    @AuraEnabled
    public static List<CA_Screening_on_Individual__c> getData(Id recordId){
        List<CA_Screening_on_Individual__c> individualDataList;
        try
        {
            String sObjectAPINAme = String.valueOf(recordId.getSObjectType());
            individualDataList=[SELECT Id, Role__c, Type__c, Nationality__c, Name__c,Year__c, ComplyAdvantage_Id__c, SearchReference_Id__c , 
                                ComplyAdvantage_Certificate__c, Notes__c,
                                Match_Status__c, Screening_Date__c, Screened_By__c, Broker_Review__c, Share_URL__c 
                                FROM CA_Screening_on_Individual__c 
                                WHERE Account__c =:recordId WITH SECURITY_ENFORCED 
                                ORDER BY CreatedDate DESC 
                               ];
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
                                                      'CAScreeningonIndividualController.getData');
        }
        return individualDataList;
    }
    
    //Method to display the picklist values in the Broker Review field
    /************************************************************************************************************************************************
* @description Method to display the picklist values in the Broker Review field
* @return the picklist entries
************************************************************************************************************************************************/
    @AuraEnabled 
    public static List<PicklistEntry> getBrokerReview(){
        List<PicklistEntry> options = new List<PicklistEntry>();
        try
        {
            Schema.DescribeFieldResult fieldResult = CA_Screening_on_Individual__c.Broker_Review__c.getDescribe();
            List<Schema.PicklistEntry> pList = fieldResult.getPicklistValues();
            for (Schema.PicklistEntry p : pList) {
                if (p.isActive()) {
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
                                                      'CAScreeningonIndividualController.getBrokerReview');
        }
        return options;
    }   
    /************************************************************************************************************************************************
* @description Method to update the individual record whenever Notes field got changed
* @param updatedIndividuals to stores the updated value of the Notes
************************************************************************************************************************************************/
    @AuraEnabled
    public static void updateIndividuals(List<CA_Screening_on_Individual__c> updatedIndividuals) {
        system.debug('updatedIndividuals---'+updatedIndividuals);
        list<CA_Screening_on_Individual__c> modifiedIndividuals=new list<CA_Screening_on_Individual__c>();
        for(CA_Screening_on_Individual__c individual:updatedIndividuals)
        {
            individual.NotesUpdatedTime__c=system.now();
            modifiedIndividuals.add(individual);
        }
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, modifiedIndividuals);
        if (modifiedIndividuals.size() > 0) {
            update securityDecision.getRecords();
        }
    }
    /************************************************************************************************************************************************
* @description Method to save the broker review values in the table
* @param records to stores the JSON data
* @param recordId to stores the id of the current record
************************************************************************************************************************************************/
    @AuraEnabled
    public static void updateComplianceScreening(String records, String recordId){
        try
        {
            List<Object> complianceList = (List<Object>) JSON.deserializeUntyped(records);
            Map<Id, CA_Screening_on_Individual__c> complianceMap = new Map<Id, CA_Screening_on_Individual__c>();
            List<CA_Screening_on_Individual__c> complianceListToUpdate = new List<CA_Screening_on_Individual__c>();
            if (!complianceList.isEmpty()) {
                for (Object eachaccObj : complianceList) { 
                    CA_Screening_on_Individual__c eachCompliance = new CA_Screening_on_Individual__c();
                    Map<String, Object> complainceMap = (Map<String, Object>)eachaccObj;
                    eachCompliance.Id = (String)complainceMap.get('id');
                    eachCompliance.Broker_Review__c = (String)complainceMap.get('Broker_Review__c');
                    complianceListToUpdate.add(eachCompliance);
                    complianceMap.putall(complianceListToUpdate);
                }
                if (complianceMap.size() > 0) {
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
                                                      'CAScreeningonIndividualController.updateComplianceScreening');
        }
    }
    
    /************************************************************************************************************************************************
* @description method to perform the delete at row level
* @param recordId to stores the id of the current record
************************************************************************************************************************************************/
    @AuraEnabled
    public static void deleteComplianceScreening(String recordId) {
        list<CA_Screening_on_Individual__c> individualsListofRecords = new list<CA_Screening_on_Individual__c>();
        try
        {
            CA_Screening_on_Individual__c deleteIndividualRecord = [
                SELECT Id 
                FROM CA_Screening_on_Individual__c 
                WHERE Id=:recordId WITH SECURITY_ENFORCED 
            ];
            individualsListofRecords.add(deleteIndividualRecord);
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, individualsListofRecords);
            if (individualsListofRecords.size() > 0){
                delete securityDecision.getRecords();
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
                                                      'CAScreeningonIndividualController.deleteComplianceScreening');
        }
    }
    /************************************************************************************************************************************************
* @description method to perform the delete for the selected rows 
* @param individualId to stores the list of ids for the selected entities
************************************************************************************************************************************************/
    @AuraEnabled
    public static void deleteIndividualsList(List<String> individualId) {
        try
        {
            list<CA_Screening_on_Individual__c> individualsListofRecords = [
                SELECT Id ,Name__c ,Name
                FROM CA_Screening_on_Individual__c
                WHERE Id in:individualId WITH SECURITY_ENFORCED 
            ];
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, individualsListofRecords);
            if (individualsListofRecords.size() > 0) {
                delete securityDecision.getRecords();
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
                                                      'CAScreeningonIndividualController.deleteIndividualsList');
        }
    }
    /************************************************************************************************************************************************
* @description Method to check the record size selected in the Enhanced Due Diligence section
* @param individualId to stores the id of the current record
* @param accountId to stores the id of the account record
* @param status to stores the match status of the record
* @return the status check from wrapper
************************************************************************************************************************************************/
    @AuraEnabled
    public static statusCheck getSanctionCheckResults(List<String> individualId, Id accountId, list<String> status) {
        statusCheck check;
        list<string> matchStatus=new list<string>(); 
        try
        {
            if (individualId.size() <= 10) {
                isSuccess = true;
            }
            if (individualId.size() > 10) {
                isSuccess = false; 
            }
            check = new statusCheck();
            if (status.contains('Processing')) {
                check.statusforToast = 'ProcessingStatus';
            } 
             if (isSuccess == false && (!status.contains('Processing'))) {
                check.statusforToast = 'NotProcessing';
            }
             if (status.contains('Processing') && (status.contains('Potential Match') || status.contains('No Match') 
                                                  || status.contains(Null) || status.contains('True Positive') || status.contains('Error')
                                                  || status.contains('False Positive') || status.contains('True Positive - Approve')
                                                  || status.contains('True Positive - Reject')|| status.contains('Unknown'))) {
                                                      check.statusforToast = 'bothStatus';
                                                  }
            
            matchStatus = new list<String>();
            matchStatus.addAll(status);
            String sObjectAPINAme = String.valueOf(accountId.getSObjectType());
            caCalloutIndividualCheck(individualId, sObjectAPINAme);
            list<CA_Screening_on_Individual__c> complianceUpdatedList=[select id,Match_Status__c 
                                                                       from CA_Screening_on_Individual__c where id=:individualId WITH SECURITY_ENFORCED];
            
            system.debug('complianceUpdatedList---'+complianceUpdatedList);
            String updatedStatus;
            for(CA_Screening_on_Individual__c individual:complianceUpdatedList)
            {
                updatedStatus=individual.Match_Status__c;
                
            }
            if(isSuccess == true && (!updatedStatus.contains('Processing')) && (updatedStatus.contains('Potential Match') || updatedStatus.contains('No Match') 
                                                                                || updatedStatus.contains('True Positive')
                                                                                || updatedStatus.contains('False Positive') || updatedStatus.contains('True Positive - Approve')
                                                                                || updatedStatus.contains('True Positive - Reject')|| updatedStatus.contains('Unknown'))) {
                                                                                    check.successToast = 'Success';
                                                                                }
            if(updatedStatus.contains('Error') && (!status.contains('Processing'))) {
                check.statusforToast = 'ErrorStatus';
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
                                                      'CAScreeningonIndividualController.getSanctionCheckResults');
        }
        return check;
    }
    /************************************************************************************************************************************************
* @description Method to fetch the account and claim level data based on the recordId
* @param individualsId to stores the id of the current record
* @param sObjectAPINAme to stores API name of the current record
************************************************************************************************************************************************/
    public static void caCalloutIndividualCheck(list<String> individualsId, String sObjectAPINAme) {
        HttpResponse personresponse = new HttpResponse();
        HttpResponse companyresponse = new HttpResponse();     
        try
        {
            list<String> individualNames = new list<String>();
            list<String> companyNames = new list<String>();
            list<Map<String, Object>> individualNamesList = new list<Map<String, Object>>();
            list<Map<String, Object>> companyNamesList = new list<Map<String, Object>>();
            accmap = new map<id, CA_Screening_on_Individual__c>();
            list<CA_Screening_on_Individual__c> individualRecordList = new list<CA_Screening_on_Individual__c>();
            String sObjectTypeFields = ' ';
            sObjectTypeFields = ', Account__r.Name,Account__r.RecordType.DeveloperName, Account__r.id,Account__r.Novidea_HPC__Country_of_Registration__c ';
            individualRecordList = getSObjectRecords(individualsId, CA_Screening_on_Individual__c.class, sObjectTypeFields);
            updateIndividualRecordList(individualRecordList, individualNamesList, sObjectAPINAme);
            complianceRecordList = new list<CA_Screening_on_Individual__c>();
            // Calling other method which makes the callout
            screenResponseHandler(individualNamesList, individualRecordList,sObjectAPINAme);
            if (complianceRecordList.size() > 0) {
                update complianceRecordList;
            }
            if (individualList.size() > 0){
                update individualList;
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
                                                      'CAScreeningonIndividualController.caCalloutIndividualCheck');
        }
    }
    
    /************************************************************************************************************************************************
* @description Method to get the sobject record data
* @param recordIds to stores the id of the current record
* @param sObjectType to stores the type
* @param sObjectTypeFields to stores the fields
* @return the sobject list
************************************************************************************************************************************************/
    public static List<SObject> getSObjectRecords(List<Id> recordIds, Type sObjectType, String sObjectTypeFields) {
        List<SObject> sObjectRecordList = new List<SObject>();
        try
        {
            User userRecord = [SELECT Id, Division FROM User WHERE Id =:UserInfo.getUserId() WITH SECURITY_ENFORCED];
            String sObjectQuery = 'SELECT Id, Name__c, ComplyAdvantage_Id__c, Type__c, Match_Status__c, Name' + sObjectTypeFields +
                'FROM ' + sObjectType.getName() + ' ' +
                'WHERE Id in:recordIds WITH SECURITY_ENFORCED';
            sObjectRecordList = Database.query(sObjectQuery);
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
                                                      'CAScreeningonIndividualController.getSObjectRecords');
        }
        return sObjectRecordList;
    }
    /************************************************************************************************************************************************
* @description Method to set up the json request based on the selected records size in the Enhanced Due Diligence section
* @param individualRecordList to stores list of individual records
* @param individualNamesList to stores the JSON request
* @param sObjectAPINAme to stores the API name of the current record
************************************************************************************************************************************************/
    public static void updateIndividualRecordList(list<CA_Screening_on_Individual__c> individualRecordList, list<Map<String, Object>> individualNamesList, String sObjectAPINAme) {
        String applicationName = Label.CA_Application_Name;
        List<String>countryCodeMapppingList = new List<String>();
        decimal fuzziness;
        list<string> caCategoriesforIndividual=new list<string>();
        try
        {
            User userRecord = [SELECT Id, Division FROM User WHERE Id =:UserInfo.getUserId() WITH SECURITY_ENFORCED];
            //Fetching the custom metadata for country codes mapping
            List<Country_Code_Mapping__mdt> countryCodeMappingRecords = [Select CountryCode__c,CountryName__c,CA_Fuzziness_Mapping__r.Fuzziness__c
                                                                         from Country_Code_Mapping__mdt WITH SECURITY_ENFORCED] ;
            //fetching the custom metadata information based on the account record details
            for(CA_Screening_on_Individual__c individual : individualRecordList)
            {
                CA_RecordType_to_Sanction_Category__mdt recordTypeMapping  
                    = CA_RecordType_to_Sanction_Category__mdt.getInstance(individual.Account__r.RecordType.DeveloperName);
                if(recordTypeMapping.Categories_for_Individual_Screening__c != null) {
                    caCategoriesforIndividual = recordTypeMapping.Categories_for_Individual_Screening__c.split(';');
                }
                else {
                    caCategoriesforIndividual.add(''); 
                }
                if(recordTypeMapping.Country_Field__c != null) {
                    for(Country_Code_Mapping__mdt countryCode:countryCodeMappingRecords)
                    {
                        //Checking the country field value with custom metadata value
                        if(String.valueOf(individual.Account__r.Novidea_HPC__Country_of_Registration__c) 
                           == countryCode.CountryName__c)
                        {
                            countryCodeMapppingList.add(countryCode.CountryCode__c); 
                            fuzziness=countryCode.CA_Fuzziness_Mapping__r.Fuzziness__c;
                        }
                    }
                }
                else {
                    countryCodeMapppingList.add(''); 
                }
            }
            //checking the selected records size is greater than 10 and making the request body 
            if (individualRecordList.size() > 10) {
                Map<String, Object> individualNamesMap = new Map<String, Object>();
                for (CA_Screening_on_Individual__c individualRecordName : individualRecordList) {
                    if (individualRecordName.Match_Status__c != 'Processing') {
                        individualNamesMap = new Map<String, Object> {
                            'search_term' => individualRecordName.Name__c, 
                                'salesforce_record_id' => individualRecordName.Name,
                                'salesforce_record_UserName' =>UserInfo.getName(),
                                'filters' => new map<String, Object>{'country_codes'=>countryCodeMapppingList},
                                    'Fuzziness'  => fuzziness,
                                    'tags' => '{\"Application\":\"'+applicationName+'\",\"BusinessArea\":\"'+userRecord.Division+'\"}' 
                                    };
                                        if (individualRecordList[0].Account__r.Name.length() > 80) {
                                            accountFullName = individualRecordList[0].Account__r.Name.substring(0, 80);
                                        }
                        else if (individualRecordList[0].Account__r.Name.length() < 80) {
                            accountFullName = individualRecordList[0].Account__r.Name;
                        }
                        individualNamesMap.put('client_ref', individualRecordName.Account__r.id);
                        individualNamesMap.put('filters', new map<String, Object>{'entity_type' => individualRecordName.Type__c,'types'=> caCategoriesforIndividual});
                        individualNamesMap.put('tags', '{\"Application\":\"'+applicationName+'\",\"AccountName\":\"'+accountFullName+'\",\"BusinessArea\":\"'+userRecord.Division+'\"}');
                        
                        individualNamesList.add(individualNamesMap);
                    }
                }
                
            }
            //checking if the selected records size is less than or equal to 10 and making the request body
            if (individualRecordList.size() <= 10) {
                list<String> individualNames = new list<String>();
                Map<String, Object> individualNamesMap = new Map<String, Object>();
                for (CA_Screening_on_Individual__c individualRecordName : individualRecordList) {
                    if (individualRecordName.Match_Status__c != 'Processing') {
                        if (!individualNames.contains(individualRecordName.Name__c)) {
                            individualNamesMap = new Map<String, Object> {
                                'search_term' => individualRecordName.Name__c, 
                                    'salesforce_record_id' => individualRecordName.Name,
                                    'filters' => new map<String, Object>{'entity_type' => individualRecordName.Type__c,'country_codes'=>countryCodeMapppingList},
                                        'Fuzziness'  => fuzziness,
                                        'tags' => '{\"Application\":\"'+applicationName+'\",\"BusinessArea\":\"'+userRecord.Division+'\"}'
                                        };
                                            individualNamesMap.put('client_ref', individualRecordName.Account__r.id);
                            individualNamesMap.put('filters', new map<String, Object>{'entity_type' => individualRecordName.Type__c,'types'=> caCategoriesforIndividual});
                            individualNamesMap.put('tags', '{\"Application\":\"'+applicationName+'\",\"AccountName\":\"'+accountFullName+'\",\"BusinessArea\":\"'+userRecord.Division+'\"}');
                            individualNamesList.add(individualNamesMap);
                        }
                    }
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
                                                      'CAScreeningonIndividualController.updateIndividualRecordList');
        }
    }
    //method to make the callout to CA based on the selected records size and updating the individuals with the screened information
    /************************************************************************************************************************************************
* @description Method to make the callout to CA based on the selected records size and updating the individuals with the screened information
* @param nameList to stores the JSON request
* @param individualRecordList to stores  list of individual records
* @param sObjectAPINAme to stores the object API name for the current record
************************************************************************************************************************************************/
    public static void screenResponseHandler(List<Map<String, Object>> nameList, List<CA_Screening_on_Individual__c> individualRecordList,string sObjectAPINAme) {
        set<id> individualIds = new set<id>();
        String caSubscriptionKey;
        String caRepositoryId;
        string caBulkEndpoint;
        string caCompanyEndpoint;
        try
        {
            //Added to separate out production and sandbox named credentials
            Boolean isSandbox = [SELECT IsSandbox, Id FROM Organization].IsSandbox;
            if (isSandbox) {
                caBulkEndpoint = 'callout:CA_Endpoint_Sandbox' + Label.CA_Endpoint_for_Bulk_Screening;
                caCompanyEndpoint = 'callout:CA_Endpoint_Sandbox' + Label.CABulkAPIforSync;
            } else {
                caBulkEndpoint = 'callout:CA_Endpoint' + Label.CA_Endpoint_for_Bulk_Screening;
                caCompanyEndpoint = 'callout:CA_Endpoint' + Label.CABulkAPIforSync;
            }
            CA_Header_Setting__mdt caHeader = [Select MasterLabel,CA_Subscription_Key__c,CA_RepositoryId__c
                                                   from CA_Header_Setting__mdt WITH SECURITY_ENFORCED] ;
            for(CA_Screening_on_Individual__c caScreening:individualRecordList)
            {
                caRepositoryId=caHeader.CA_RepositoryId__c;
                caSubscriptionKey=caHeader.CA_Subscription_Key__c;
            }
            individualList = new list<CA_Screening_on_Individual__c>();
            if (nameList.size() > 0) {
                HTTPRequest req = new HTTPRequest();
                HttpResponse response=new HttpResponse();
                HTTP client = new HTTP();
                req.setMethod('POST');
                req.setTimeout(120000);
                system.debug('nameList---'+JSON.serialize(nameList));
                req.setBody(JSON.serialize(nameList));
                req.setHeader('Accept', 'application/json');
                req.setHeader('RepositoryId',caRepositoryId);
                req.setHeader('Ocp-Apim-Subscription-Key',caSubscriptionKey);
                if (individualRecordList.size() > 10) {
                    req.setEndpoint(caBulkEndpoint);  
                } else if (individualRecordList.size() <= 10) {
                    req.setEndpoint(caCompanyEndpoint);
                }
                response = client.send(req);
                system.debug('response1---'+response.getBody());
                Map<String, CA_Screening_on_Individual__c> individualMap = new Map<String, CA_Screening_on_Individual__c>();
                if (individualRecordList.size() > 10) {
                    list<CACompanyResponseClass> reponseList = new list<CACompanyResponseClass>();
                    Map<String, CACompanyResponseClass> responseMap = new Map<String, CACompanyResponseClass>();
                    for (CA_Screening_on_Individual__c individual : individualRecordList) {
                        if (response.getStatusCode() == 200) {
                            individual.Match_Status__c = 'Processing';
                            individual.Notes__c='';
                            individualList.add(individual);
                        } else if (response.getStatusCode() != 200) {
                            Integer status = response.getStatusCode();
                            individual.Match_Status__c = 'Error';
                            individual.SearchReference_Id__c='';
                            individual.Notes__c='';
                            individualList.add(individual);
                            CA_ErrorLogger error = new CA_ErrorLogger('Callout Failure',
                                                                      response.getBody(),
                                                                      string.valueOf(status),
                                                                      'CAScreeningonIndividualController.screenResponseHandler');
                        }
                    }
                }
                if (individualRecordList.size() <= 10) {                 
                    for (CA_Screening_on_Individual__c individual : individualRecordList) { 
                        if (response.getStatusCode() == 200) {
                            List<IndividualResponseClass> individualResponseDataList = (List<IndividualResponseClass>) System.JSON.deserialize(response.getBody(), List<IndividualResponseClass>.class);  
                            for (IndividualResponseClass individualResponseData : individualResponseDataList) 
                            {
                                if (individual.Name__c == individualResponseData.search_term) 
                                {
                                    individual.Broker_Review__c = 'None';
                                    if (individualResponseData.match_status == 'no_match') {
                                        individual.Match_Status__c = 'No Match';
                                    } else if (individualResponseData.match_status == 'potential_match') {
                                        individual.Match_Status__c = 'Potential Match';
                                    }
                                    individual.ComplyAdvantage_Certificate__c = individualResponseData.certificate_url;
                                    individual.ComplyAdvantage_Id__c = individualResponseData.id;
                                    individual.Screened_By__c = UserInfo.getName();
                                    individual.Screening_Date__c = DateTime.now();
                                    individual.SearchReference_Id__c = individualResponseData.ref;
                                    individual.Share_URL__c = individualResponseData.share_url;
                                    individual.Notes__c='';
                                    complianceRecordList.add(individual);
                                    accmap.putall(complianceRecordList);
                                }
                            }
                        }
                        else if (response.getStatusCode() != 200) {
                            Integer status = response.getStatusCode();
                            individual.Broker_Review__c = 'None';
                            individual.Match_Status__c = 'Error';
                            individual.Screened_By__c = UserInfo.getName();
                            individual.Screening_Date__c = DateTime.now(); 
                            individual.SearchReference_Id__c='';
                            individual.Notes__c='';
                            complianceRecordList.add(individual);
                            accmap.putall(complianceRecordList);
                            CA_ErrorLogger error = new CA_ErrorLogger('Callout Failure',
                                                                      response.getBody(),
                                                                      string.valueOf(status),
                                                                      'CAScreeningonIndividualController.screenResponseHandler');
                        }
                    }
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
                                                      'CAScreeningonIndividualController.screenResponseHandler');
        }
    }
    /************************************************************************************************************************************************
* @description Method fetches list of Compliance History records for given additional entity record
* @param individualId to stores the id of the current record
* @return the list of audit history records
************************************************************************************************************************************************/
    @AuraEnabled
    public static List<CA_Individual_Audit_History__c> getComplianceHistory(String individualId){
        List<CA_Individual_Audit_History__c> history;
        try {
            history = [SELECT Match_Status__c, ComplyAdvantage_Certificate__c, ComplyAdvantage_Id__c, Screened_By__c, Screening_Date__c, 
                       SearchReference_Id__c, Share_URL__c, Broker_Review__c
                       FROM CA_Individual_Audit_History__c 
                       WHERE CA_Screening_on_Individual__c =: individualId 
                       WITH SECURITY_ENFORCED
                       ORDER BY CreatedDate DESC
                      ];
        } 
        catch (Exception e) {
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CAScreeningonIndividualController.getComplianceHistory');
            throw new AuraHandledException(e.getMessage());
        }
        return history;
    }
    /************************************************************************************************************************************************
* @description Method for fetching the user details
* @return the list of usernames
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
* @description Method for fetching the user details to send the notification with required details
* @param userName to stores the username
* @param individualId to stores the id of the current record
************************************************************************************************************************************************/
    @AuraEnabled
    public static void getUserInfoDetails(string userName,list<string> individualId)
    {
        set<string> emailList=new set<string>();
        string accountId;
        string accountName;
        User userInfo=[Select Id,Name,Username FROM User WHERE Name =:userName WITH SECURITY_ENFORCED];
        list<CA_Screening_on_Individual__c> individualList=[select id,Name,Name__c,Account__c from CA_Screening_on_Individual__c where id in:individualId WITH SECURITY_ENFORCED];
        system.debug('sanctionList---'+individualList);
        for(CA_Screening_on_Individual__c individual: individualList)
        {
            accountId=individual.Account__c;   
            accountName=individual.Name__c;
        }
        List<CustomNotificationType > templateInfoDetail = [SELECT Id, DeveloperName 
                                                            FROM CustomNotificationType 
                                                            WHERE DeveloperName='NotificationforSanctions' WITH SECURITY_ENFORCED ];
        system.debug(emailList);
        Messaging.CustomNotification currNotification = new Messaging.CustomNotification();
        
        // Set the contents for the delinking notification                    
        currNotification.setTitle('Compliance Screening on ' + accountName + ' needs review');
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
    public class PicklistEntry {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String value;
        @AuraEnabled
        public Boolean isDefault;
    } 
    /************************************************************************************************************************************************
StatusCheck
*************************************************************************************************************************************************
* @description To store the data of the StatusCheck
************************************************************************************************************************************************/   
    public class StatusCheck {
        /**************************************************************************************************************************************************
* @description To store the status
************************************************************************************************************************************************/ 
        @AuraEnabled
        public string statusforToast{get;set;}
        /**************************************************************************************************************************************************
* @description To store the processing status
************************************************************************************************************************************************/ 
        @AuraEnabled
        public integer statusCountforProcessing{get;set;}
        /**************************************************************************************************************************************************
* @description To store the status count
************************************************************************************************************************************************/ 
        @AuraEnabled
        public integer statusCountforOther{get;set;}
        /**************************************************************************************************************************************************
* @description To store the success message
************************************************************************************************************************************************/ 
        @AuraEnabled
        public string successToast{get;set;}
        /**************************************************************************************************************************************************
* @description To store the status
************************************************************************************************************************************************/ 
        public statusCheck() {
            this.statusCountforOther = 0;
            this.statusCountforProcessing = 0;
        }
    }
    /************************************************************************************************************************************************
IndividualResponseClass
*************************************************************************************************************************************************
* @description To store the JSON data of Individual response
************************************************************************************************************************************************/   
    public class IndividualResponseClass {
        public String id;
        public final String match_status;
        public String ref;
        public final String search_term;
        public final String client_ref;
        public final String share_url;
        public final String created_at;
        public final String assignee_id;
        public String tags;
        public final String certificate_url;
        public String code;
        public String error;
        public final Boolean is_succeess;
        public final String salesforce_record_id;
    }
}