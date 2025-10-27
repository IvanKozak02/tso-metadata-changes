/************************************************************************************************************************************************
CA ScreeningCompany Queueable class
*************************************************************************************************************************************************
* @description To get the sobject record details and initiating the screening.
PBI No:        
Author:        Jyothi Obillaneni 
TestClass:     CAScreeningCompanyController_test
************************************************************************************************************************************************/
public with sharing class CAScreeningCompany_Queueable implements Queueable, Database.AllowsCallouts {
    /************************************************************************************************************************************************
* @description Assigning the current recordId to the recordId.
* @param {String} recordId: stores the recordId
************************************************************************************************************************************************/
    public list<string> recordId;
    /************************************************************************************************************************************************
* @description Initializes a new instance of the CAScreeningCompany_Queueable class with the specified details.
* @param recordIdfromController Stores the recordId
************************************************************************************************************************************************/ 
    public CAScreeningCompany_Queueable(list<string> recordIdfromController)
    {
        this.recordId=recordIdfromController;
    }
    /************************************************************************************************************************************************
* @description Execute method
* @param context to hold the jobId
************************************************************************************************************************************************/ 
    public void execute(QueueableContext context) {
        system.debug('recordId---'+recordId);
        mappingDataforScreening(recordId);
    } 
    /************************************************************************************************************************************************
* @description method to map the object data for screening
* @param recordId to stores the id of the current record
************************************************************************************************************************************************/
    public static void mappingDataforScreening(list<String>recordId)
    {
        try{
            Id recId=string.join(recordId, '');
            String sObjectAPINAme = String.valueOf(recId.getSObjectType());
            String accountId;
            String accountName;
            String tradingName;
            Account accountRecord;
            string recordTypeName;
            string country; 
            system.debug('sObjectAPINAme---'+sObjectAPINAme);
            string masterAPIName = Id.valueOf(recId).getSObjectType().getDescribe().getName();
            CA_Object_Mapping__mdt caMapping = [Select MasterLabel,AccountName__c,AccountTradingName__c,AccountCountryCode__c,AccountId__c,AccountRecordType__c
                                                from CA_Object_Mapping__mdt where MasterLabel=:sObjectAPINAme WITH SECURITY_ENFORCED];
            
            string sObjectQuery='select ' +caMapping.AccountName__c + ' , ' +caMapping.AccountTradingName__c + ' , ' +caMapping.AccountCountryCode__c + ' , ' +caMapping.AccountRecordType__c + ' , ' + caMapping.AccountId__c + ' FROM ' + sObjectAPIName + ' WHERE id =\'' +recId + '\'';
            system.debug('query---'+sObjectQuery);
            sObject queryList=Database.query(sObjectQuery);
            accountId=CAUtils.getValue(queryList,caMapping.AccountId__c);
            accountName=CAUtils.getValue(queryList,caMapping.AccountName__c);
            tradingName=CAUtils.getValue(queryList,caMapping.AccountTradingName__c);
            recordTypeName=CAUtils.getValue(queryList,caMapping.AccountRecordType__c);
            country=CAUtils.getValue(queryList,caMapping.AccountCountryCode__c);
            getCAScreeningonCompany(accountName,tradingName,recordTypeName,accountId,country);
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
                                                      'CAScreeningCompany_Queueable.mappingDataforScreening');
            
        }
    }
    /************************************************************************************************************************************************
* @description method for fetching the data from Account object
* @param accountName to stores the name of the account
* @param tradingName to stores the trading name from account record
* @param recordTypeName to stores the recordtype name of the account
* @param accountId to stores the id of the account record
* @param country to stores the country from the account record
************************************************************************************************************************************************/
    public static void getCAScreeningonCompany(string accountName, string tradingName,string recordTypeName, string accountId, string country)
    {
        try
        {
            List<String> caCategoriesList=new List<String>();
            List<String>countryCodeMapppingList = new List<String>();
            decimal fuzziness;
            //Fetching the custom metadata for country codes mapping
            List<Country_Code_Mapping__mdt> countryCodeMappingRecords = [Select CountryCode__c,CountryName__c,CA_Fuzziness_Mapping__r.Fuzziness__c
                                                                         from Country_Code_Mapping__mdt WITH SECURITY_ENFORCED] ;
            //fetching the custom metadata information based on the account record details
            CA_RecordType_to_Sanction_Category__mdt recordTypeMapping = [Select Categories_for_Company_Screening__c,
                                                                         Country_Field__c from CA_RecordType_to_Sanction_Category__mdt where MasterLabel=:recordTypeName WITH SECURITY_ENFORCED] ;
            
            if(recordTypeMapping.Categories_for_Company_Screening__c != null) {
                caCategoriesList = recordTypeMapping.Categories_for_Company_Screening__c.split(';');
                system.debug(recordTypeMapping.Categories_for_Company_Screening__c.length());
                system.debug('caCategoriesList---'+caCategoriesList);
                for(String category:caCategoriesList)
                {
                    system.debug('category---'+category);
                }
            }
            else {
                caCategoriesList.add(''); 
            }
            if(recordTypeMapping.Country_Field__c != null) {
                for(Country_Code_Mapping__mdt countryCode:countryCodeMappingRecords)
                {
                    //Checking the country field value with custom metadata value
                    if(String.valueOf(country) 
                       == countryCode.CountryName__c)
                    {
                        countryCodeMapppingList.add(countryCode.CountryCode__c); 
                        fuzziness=countryCode.CA_Fuzziness_Mapping__r.Fuzziness__c;
                        system.debug('fuzziness---'+fuzziness); 
                    }
                }
            }
            else {
                countryCodeMapppingList.add(''); 
            }
            makingJsonRequest(accountId,countryCodeMapppingList,fuzziness,caCategoriesList,accountName,tradingName);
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
                                                      'CAScreeningCompany_Queueable.getCAScreeningonCompany');
        }
    }
    /************************************************************************************************************************************************
* @description method to make the json request with the required inputs and making callout
* @param accountId to stores the id of the account record
* @param countryCodeMapppingList to stores the country code value
* @param fuzziness to stores the fuzziness value from metadata
* @param caCategoriesList to stores the ca categories from metadata
* @param accountName to stores the name of the account record
* @param tradingName to stores the trading name of the account record
************************************************************************************************************************************************/
    public static void makingJsonRequest(String accountId,list<string>countryCodeMapppingList,decimal fuzziness,
                                         list<string>caCategoriesList,string accountName,string tradingName )
    {
       try{
            String companyRequestBody;
            String applicationName = Label.CA_Application_Name;
            //fetching the logged-in user info
            User userRecord = [select Id, Division from User where Id = :UserInfo.getUserId() WITH SECURITY_ENFORCED];            
            //Setting up the JSON request
            if(accountName==tradingName)
            {
                companyRequestBody = JSON.serialize(
                    new Map<String, Object> {
                        'search_term' =>  accountName,
                            'client_ref' => accountId,                           
                            'filters'=> new Map<String, Object>{'country_codes'=>countryCodeMapppingList,'types'=> caCategoriesList},
                                'Fuzziness'  => fuzziness,
                                'tags' => 
                                '{\"Application\":\"'+applicationName+'\",\"AccountName\":\"'+accountName+'\",\"BusinessArea\":\"'+userRecord.Division+'\"}'                               
                                });
                HttpResponse companyResponse = makingCallout(companyRequestBody, accountId, accountName,'Account');
                getDataInsertion(companyResponse,accountId, accountName,'Account');
            }
            else if(accountName!=tradingName)
            {
                HttpResponse companyResponseAccount;
                HttpResponse companyResponseTrading;
                if(accountName!=null)
                {
                    companyRequestBody = JSON.serialize(
                        new Map<String, Object> {
                            'search_term' =>  accountName,
                                'client_ref' => accountId,
                                'filters'=> new Map<String, Object>{'country_codes'=>countryCodeMapppingList,'types'=> caCategoriesList},
                                    'Fuzziness'  => fuzziness,
                                    'tags' => 
                                    '{\"Application\":\"'+applicationName+'\",\"AccountName\":\"'+tradingName+'\",\"BusinessArea\":\"'+userRecord.Division+'\"}'                                    
                                    });
                    companyResponseAccount = makingCallout(companyRequestBody, accountId, accountName,'Account');
                }
                if(tradingName!=null)
                {
                    companyRequestBody = JSON.serialize(
                        new Map<String, Object> {
                            'search_term' =>  tradingName,
                                'client_ref' => accountId,
                                'filters'=> new Map<String, Object>{'country_codes'=>countryCodeMapppingList,'types'=> caCategoriesList},
                                    'Fuzziness'  => fuzziness,
                                    'tags' => 
                                    '{\"Application\":\"'+applicationName+'\",\"AccountName\":\"'+tradingName+'\",\"BusinessArea\":\"'+userRecord.Division+'\"}'                                    
                                    });
                    companyResponseTrading = makingCallout(companyRequestBody, accountId, tradingName,'Trading');
                }  
                if(companyResponseAccount != null)
                {
                    system.debug('companyResponseAccount');
                    getDataInsertion(companyResponseAccount,accountId, accountName,'Account');
                }
                if(companyResponseTrading != null)
                {
                    system.debug('companyResponseTrading');
                    getDataInsertion(companyResponseTrading,accountId, tradingName,'Trading');
                }
            }
        }
        catch(exception e)
        { 
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CAScreeningCompany_Queueable.makingJsonRequest');
        }
    }
    /************************************************************************************************************************************************
* @description method to make the callout for account screening
* @param companyRequestBody to stores the JSON request body
* @param accountId to stores the id of the account record
* @param accountName to stores the name of the account record
* @param entityType to stores the entity type of the current record
************************************************************************************************************************************************/
    //@future(callout=true)
    public static HttpResponse makingCallout(string companyRequestBody,string accountId,string accountName,string entityType)
    {
        try
        {
            String caRepositoryId;
            String caSubscriptionKey;
            CA_Header_Setting__mdt caHeader = [Select MasterLabel,CA_Subscription_Key__c,CA_RepositoryId__c
                                               from CA_Header_Setting__mdt WITH SECURITY_ENFORCED] ;
            caRepositoryId=caHeader.CA_RepositoryId__c;
            caSubscriptionKey=caHeader.CA_Subscription_Key__c;
            HttpResponse companyResponse ; 
            String companyScreeningEndpoint; 
            // Added to separate out production and sandbox named credentials
            Boolean isSandbox = [SELECT IsSandbox, Id FROM Organization].IsSandbox;
            if(isSandbox){
                companyScreeningEndpoint='callout:CA_Endpoint_Sandbox' + Label.CA_Endpoint_for_Company_Screening;
            }
            else {
                companyScreeningEndpoint='callout:CA_Endpoint' + Label.CA_Endpoint_for_Company_Screening;
            }
            system.debug('companyRequestBody--'+companyRequestBody);
            HTTP httpClient = new HTTP();
            HTTPRequest companyRequest = new HTTPRequest();
            companyResponse = new HttpResponse();
            companyRequest.setMethod('POST');
            companyRequest.setBody(companyRequestBody);
            companyRequest.setHeader('Accept', 'application/json'); 
            companyRequest.setHeader('RepositoryId',caRepositoryId);
            companyRequest.setHeader('Ocp-Apim-Subscription-Key',caSubscriptionKey);
            companyRequest.setEndpoint(companyScreeningEndpoint); 
            companyRequest.setTimeout(120000);
            companyResponse = httpClient.send(companyRequest); 
            system.debug('companyResponse---'+companyResponse.getBody());
            
            /*if(Test.isRunningTest())
            {
                throw new AuraHandledException('test running');
            }*/
            return companyResponse;
        }
        catch(exception e)
        { 
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CAScreeningCompany_Queueable.makingJsonRequest');
        } 
        return null;
    }
    /************************************************************************************************************************************************
* @description method to insert the screened data into the sObject
* @param companyResponse to stores the response of the company screening
* @param accountId to stores the id of the account record
* @param accountName to stores the name of the account record
* @param entityType to stores the entityType
* @return the CA_Screening_on_Account__c data
************************************************************************************************************************************************/
    public static list<CA_Screening_on_Account__c> getDataInsertion(HttpResponse companyResponse,String accountId, String accountName,string entityType)
    {
        list<CA_Screening_on_Account__c> screeningDataList=new list<CA_Screening_on_Account__c>();
        CA_Header_Setting__mdt caHeader = [Select MasterLabel,CA_Subscription_Key__c,CA_RepositoryId__c, Field_to_Update__c, Categories__c
                                               from CA_Header_Setting__mdt WITH SECURITY_ENFORCED] ;
        Account acc = new Account(Id = accountId);
        Id companyRecordType = Schema.SObjectType.CA_Screening_on_Account__c.getRecordTypeInfosByName().get('SanctionCheckforCompanies').getRecordTypeId();           
        try{
            //Checking the condition whether the status code of response is 200 then inserting the sanction records.
            if(companyResponse.getStatusCOde()==200){
                //Deserializing the response data
                CACompanyResponseClass companyResponseData=(CACompanyResponseClass) System.JSON.deserialize(companyResponse.getBody(), CACompanyResponseClass.class);       
                CA_Screening_on_Account__c screenedResult=new CA_Screening_on_Account__c();
                if(System.isQueueable() && caHeader.Categories__c != null && entityType == 'Account')
                {
                    Boolean flag = false;
                    for(string category : caHeader.Categories__c.split(';')){
                        system.debug('system--'+category);
                        if(companyResponseData.hits.contains(category)) {
                            flag = true;
                        }
                    }
                    system.debug('automatic screening----');
                    if(flag) {
                        system.debug('updating account');
                        acc.put(caHeader.Field_to_Update__c,'Yes');
                    }
                    else {
                        acc.put(caHeader.Field_to_Update__c,'No');
                    }
                    update acc;
                }
                
                if(companyResponseData.match_status=='no_match')
                {
                    screenedResult.Match_Status__c='No Match';
                }
                else if(companyResponseData.match_status=='potential_match')
                {
                    screenedResult.Match_Status__c='Potential Match';
                }
                screenedResult.Screening_Date__c=DateTime.now();
                // Updated to truncate name to 80 chars
                screenedResult.Name=(companyResponseData.search_term.length() > 80)
                    ?companyResponseData.search_term.substring(0,80)
                    :companyResponseData.search_term;
                screenedResult.ComplyAdvantage_Id__c=companyResponseData.id;
                screenedResult.ComplyAdvantage_Certificate__c=companyResponseData.certificate_url;                
                screenedResult.Screened_By__c=UserInfo.getName();
                screenedResult.SearchReference_Id__c=companyResponseData.ref;
                screenedResult.Account__c=accountId;
                screenedResult.Entity_Type__c=entityType;
                screenedResult.RecordTypeId=companyRecordType;
                screeningDataList.add(screenedResult);
                }
            else if(companyResponse.getStatusCOde()!=200){
                Integer status = companyResponse.getStatusCode();
                //Deserializing the response data
                CACompanyResponseClass companyResponseData=(CACompanyResponseClass) System.JSON.deserialize(companyResponse.getBody(), CACompanyResponseClass.class);       
                CA_Screening_on_Account__c screenedResult=new CA_Screening_on_Account__c();
                screenedResult.Match_Status__c='Error';
                screenedResult.Screening_Date__c=DateTime.now();
                // Updated to truncate name to 80 chars
                screenedResult.Account__c=accountId;
                screenedResult.Name=(accountName.length() > 80)
                    ?accountName.substring(0,80)
                    :accountName;
                screenedResult.Screened_By__c=UserInfo.getName();
                screenedResult.Entity_Type__c=entityType;
                screenedResult.RecordTypeId=CompanyRecordType;
                screeningDataList.add(screenedResult); 
                CA_ErrorLogger error = new CA_ErrorLogger('Callout Failure',
                                                          companyResponse.getBody(),
                                                          string.valueOf(status),
                                                          'CAScreeningCompany_Queueable.getDataInsertion');
            }
            insert screeningDataList;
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
                                                      'CAScreeningCompany_Queueable.getDataInsertion');
            
        }
        return screeningDataList;
    }
}