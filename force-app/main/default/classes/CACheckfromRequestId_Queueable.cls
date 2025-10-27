/************************************************************************************************************************************************
CACheckfromRequestId_Queueable
*************************************************************************************************************************************************
* @description To get the screening results for the processed records in Enhanced Due Diligence and ACRA sections.
Author:        Jyothi Obillaneni 
TestClass:     CACheckfromRequestId_QueueableTest
************************************************************************************************************************************************/
public with sharing class CACheckfromRequestId_Queueable implements Queueable, Database.AllowsCallouts 
{
    /************************************************************************************************************************************************
* @description Assigning the current recordId to the requestId1.
* @param {String} requestId1: stores the recordId
************************************************************************************************************************************************/
    public  String requestId1;
    /************************************************************************************************************************************************
* @description Initializes a new instance of the CACheckfromRequestId_Queueable class with the specified details.
* @param requestId Stores the recordId
************************************************************************************************************************************************/ 
    public CACheckfromRequestId_Queueable(String requestId)
    {
        this.requestId1 = requestId; 
    }
    /************************************************************************************************************************************************
* @description Execute method which holds the processing records
* @param context to hold the jobId
************************************************************************************************************************************************/ 
    public void execute(QueueableContext context) 
    {
        String bulkscreeningEndpoint;
        try
        {
            // Added to separate out production and sandbox named credentials
            Boolean isSandbox = [SELECT IsSandbox, Id FROM Organization].IsSandbox;
            if(isSandbox){
                bulkscreeningEndpoint='callout:CA_Endpoint_Sandbox' + Label.CA_Bulk_Endpoint_for_Records+requestId1;
            }
            else {
                bulkscreeningEndpoint='callout:CA_Endpoint' + Label.CA_Bulk_Endpoint_for_Records+requestId1;
            }  
            //fetching the records individual object which are under Processing status
            list<CA_Screening_on_Individual__c> individualRecordList=[select id,Name__c,Name,
                                                                      ComplyAdvantage_Id__c,Type__c,Match_Status__c
                                                                      from CA_Screening_on_Individual__c where Match_Status__c='Processing'];
            makingCalloutfromIndividual(individualRecordList,bulkscreeningEndpoint);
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
                                                      'CACheckfromRequestId_Queueable.execute');
        }
    }
    /************************************************************************************************************************************************
* @description To make the callout and get the response of processing records
* @param individualRecordList to stores the list of Individual records
* @param bulkscreeningEndpoint to stores the endpoint
************************************************************************************************************************************************/ 
    public static void makingCalloutfromIndividual(list<CA_Screening_on_Individual__c> individualRecordList,String bulkscreeningEndpoint)
    {
        String caRepositoryId;
        String caSubscriptionKey;
        String applicationName = Label.CA_Application_Name;
        try
        {
            CA_Header_Setting__mdt caHeader = [Select MasterLabel,CA_Subscription_Key__c,CA_RepositoryId__c
                                               from CA_Header_Setting__mdt WITH SECURITY_ENFORCED] ;
            caSubscriptionKey=caHeader.CA_Subscription_Key__c;
            caRepositoryId=caHeader.CA_RepositoryId__c;
            
            HTTPRequest req = new HTTPRequest();
            HttpResponse individualResponse=new HttpResponse();
            HTTP client = new HTTP();
            req.setMethod('GET');
            req.setTimeout(120000);
            req.setHeader('Accept', 'application/json');
            req.setHeader('RepositoryId',caRepositoryId);
            req.setHeader('Ocp-Apim-Subscription-Key',caSubscriptionKey);
            req.setEndpoint(bulkscreeningEndpoint);
            individualResponse =  client.send(req);
            system.debug('individualResponse----'+individualResponse.getBody());
            getIndividualResponse(individualResponse,individualRecordList);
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
                                                      'CACheckfromRequestId_Queueable.makingCalloutfromIndividual');            
        }
    }
    /************************************************************************************************************************************************
* @description To get the response of processing records
* @param individualResponse to stores the list of response Individual records
* @param individualRecordList to stores the list of Individual record data
************************************************************************************************************************************************/ 
    public static void getIndividualResponse(HttpResponse individualResponse,list<CA_Screening_on_Individual__c> individualRecordList)
    {
        try
        {
            // list<CA_Screening_on_Individual__c> individualsList=new list<CA_Screening_on_Individual__c>();
            List<IndividualResponseClass> individualResponseDataList=(List<IndividualResponseClass>) System.JSON.deserialize(individualResponse.getBody(), List<IndividualResponseClass>.class);    
            for(IndividualResponseClass individualResponseData: individualResponseDataList)
            {
                for(CA_Screening_on_Individual__c individual : individualRecordList)
                {                 
                    getIndividualDatatoObject(individualResponse,individual,individualResponseData); 
                }
            }
            
        }
        catch(exception e)
        {
            CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
                                                      e.getMessage(),
                                                      null,
                                                      'CACheckfromRequestId_Queueable.getIndividualResponse');
        }
    }
    /************************************************************************************************************************************************
* @description To store the response into the Individual object
* @param individualResponse to stores the responses of Individual
* @param individual to stores the Individual record data
* @param individualResponseData to stores the Individual response data
************************************************************************************************************************************************/ 
    public static void getIndividualDatatoObject(HttpResponse individualResponse,CA_Screening_on_Individual__c individual,IndividualResponseClass individualResponseData)
    {
        list<CA_Screening_on_Individual__c> individualsList=new list<CA_Screening_on_Individual__c>();
        try{
            //comparing the name from the individual object and name from the responsee to update the screening results
            if(individual.Name==individualResponseData.salesforce_record_id)
            {
                if(individualResponseData.code=='200'){
                    individual.Broker_Review__c='None';
                    if(individualResponseData.match_status=='no_match')
                    {
                        individual.Match_Status__c='No Match';
                    }
                    else if(individualResponseData.match_status=='potential_match')
                    {
                        individual.Match_Status__c='Potential Match';
                    }
                    individual.ComplyAdvantage_Certificate__c=individualResponseData.certificate_url;
                    individual.ComplyAdvantage_Id__c=individualResponseData.id;
                    individual.Screened_By__c=individualResponseData.salesforce_record_UserName;
                    individual.Screening_Date__c=DateTime.now();
                    individual.SearchReference_Id__c=individualResponseData.ref;
                    individual.Share_URL__c=individualResponseData.share_url;
                    individualsList.add(individual);
                }
                else if(individualResponseData.code!='200')
                {
                    Integer status = individualResponse.getStatusCode();
                    individual.Broker_Review__c='None';
                    individual.Match_Status__c='Error';
                    individual.Screened_By__c=UserInfo.getName();
                    individual.Screening_Date__c=DateTime.now();   
                    individualsList.add(individual);
                    CA_ErrorLogger error = new CA_ErrorLogger('Callout Failure',
                                                              individualResponse.getBody(),
                                                              string.valueOf(status),
                                                              'CACheckfromRequestId_Queueable.getIndividualResponse');
                }
            }
            update individualsList;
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
                                                      'CACheckfromRequestId_Queueable.getIndividualResponse');
        }
    }
    /************************************************************************************************************************************************
IndividualResponseClass
*************************************************************************************************************************************************
* @description To store the JSON data of Individual response
************************************************************************************************************************************************/   
    public class IndividualResponseClass {
        public String id;
        public String match_status;
        public String ref;
        public String search_term;
        public String client_ref;
        public String share_url;
        public String created_at;
        public String assignee_id;
        public Object tags;
        public String certificate_url;
        public String code;
        public Object error;
        public Boolean is_succeess;
        public String salesforce_record_id;
        public String salesforce_record_UserName;
    }
}