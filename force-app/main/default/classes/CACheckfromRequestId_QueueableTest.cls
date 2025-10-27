/************************************************************************************************************************************************
CACheckfromRequestId_QueueableTest
*************************************************************************************************************************************************
* @description test class for CACheckfromRequestId_Queueable
Author:        Jyothi Obillaneni 
ApexClass:     CACheckfromRequestId_Queueable
************************************************************************************************************************************************/

@isTest
public class CACheckfromRequestId_QueueableTest {
    static list<CA_Screening_on_Individual__c> individualObj;
    /************************************************************************************************************************************************
HttpCalloutSuccess Class
*************************************************************************************************************************************************
* @description for success callout
************************************************************************************************************************************************/
    public class HttpCalloutClassSuccess implements HttpCalloutMock{   
        /************************************************************************************************************************************************
HttpCalloutSuccess Class
*************************************************************************************************************************************************
* @description for making the callout for successful response
* @param req for making the callout
* @return HttpResponse
************************************************************************************************************************************************/      
        public HttpResponse respond(HTTPRequest req)
        { 
            CA_Screening_on_Individual__c compliance=[select id,Name__c,Name,Match_Status__c,ComplyAdvantage_Certificate__c,SearchReference_Id__c 
                                                      from CA_Screening_on_Individual__c where id=:individualObj[0].id];
            Map<String, Object> individualNamesMap = new Map<String, Object>();
            list<Map<String, Object>> individualNamesList = new list<Map<String, Object>>();
            individualNamesMap=new Map<String, Object> {
                'id'=> compliance.id,
                    'match_status' => 'potential_match',
                    'ref' => compliance.SearchReference_Id__c,
                    'search_term' => compliance.Name__c,
                    'client_ref' => 'CNT00020647',
                    'share_url' =>'https://app.complyadvantage.com/public/search/'+compliance.SearchReference_Id__c+'/76b2e3ca7c63',
                    'created_at' => '2022-09-21T13:50:38',
                    'assignee_id' => '17658',
                    'tags' => null,
                    'certificate_url' => compliance.ComplyAdvantage_Certificate__c,
                    'code' => 200,
                    'error' => null,
                    'is_succeess' => true,
                    'salesforce_record_id' => compliance.Name
                    };
                        individualNamesList.add(individualNamesMap);
            HttpResponse res = new HttpResponse();
            res.setStatus('OK');
            res.setStatusCode(200);
            res.setBody(JSON.serialize(individualNamesList));
            return res;
        }
    }
    /************************************************************************************************************************************************
HttpCalloutSuccess Class
*************************************************************************************************************************************************
* @description for failure callout
************************************************************************************************************************************************/
    public class HttpCalloutClassFailure implements HttpCalloutMock{     
        /************************************************************************************************************************************************
httpCalloutClassFailure Class
*************************************************************************************************************************************************
* @description for making the callout for failed response
* @param req for making the callout
* @return HttpResponse
************************************************************************************************************************************************/
        public HttpResponse respond(HTTPRequest req)
        {
            CA_Screening_on_Individual__c compliance=[select id,Name__c,Name,Match_Status__c,
                                                      ComplyAdvantage_Certificate__c,SearchReference_Id__c 
                                                      from CA_Screening_on_Individual__c where id=:individualObj[0].id];
            Map<String, Object> individualNamesMap = new Map<String, Object>();
            list<Map<String, Object>> individualNamesList = new list<Map<String, Object>>();
            individualNamesMap=new Map<String, Object> {
                'id'=> compliance.id,
                    'match_status' => 'potential_match',
                    'ref' => compliance.SearchReference_Id__c,
                    'search_term' => compliance.Name__c,
                    'client_ref' => 'CNT00020647',
                    'share_url' =>'https://app.complyadvantage.com/public/search/'+compliance.SearchReference_Id__c+'/76b2e3ca7c63',
                    'created_at' => '2022-09-21T13:50:38',
                    'assignee_id' => '17658',
                    'tags' => null,
                    'certificate_url' => compliance.ComplyAdvantage_Certificate__c,
                    'code' => 400,
                    'error' => null,
                    'is_succeess' => true,
                    'salesforce_record_id' => compliance.Name
                    };
                        individualNamesList.add(individualNamesMap);           
            HttpResponse res = new HttpResponse();
            res.setStatus('Failed');
            res.setStatusCode(400);
            res.setBody(JSON.serialize(individualNamesList));
            return res;
        }
    }
    
    static testMethod void getIndividualsDataMethod1()
    {
        list<CA_Screening_on_Individual__c> individualsList=new list<CA_Screening_on_Individual__c>(); 
        NIBA__General_Settings__c ibaSettings = new NIBA__General_Settings__c(NIBA__Stop_Validation_Rules__c = true);
        Database.insert(ibaSettings);
        Novidea_TMF__Time_Measurement_Settings__c tmfSettings = new Novidea_TMF__Time_Measurement_Settings__c(
            Name = 'Default',
            Novidea_TMF__Stop_Triggers__c = true,
            Novidea_TMF__Timing_Account_Field_Name__c = 'Test',
            Novidea_TMF__DefaultServiceTaskName__c = 'Test',
            Novidea_TMF__limit_rows__c = '10'
        );
        Database.insert(tmfSettings);
        list<Account> accountObj = CATestDataFactory.createAccount();
        individualObj=CATestDataFactory.createIndividualRecord_Processing();  
        String requestId='637828389bbchdh';
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
        CACheckfromRequestId_Queueable caCheck=new CACheckfromRequestId_Queueable(requestId);
        System.enqueueJob(caCheck);
        test.stopTest();
        List<CA_Screening_on_Individual__c> individualRecords=[select id,Name__c,Name,Match_Status__c from CA_Screening_on_Individual__c];
        system.assertEquals(true, individualRecords.size()>0);
    }
    static testMethod void getIndividualsDataMethod2() 
    {
        list<CA_Screening_on_Individual__c> individualsList=new list<CA_Screening_on_Individual__c>(); 
        NIBA__General_Settings__c ibaSettings = new NIBA__General_Settings__c(NIBA__Stop_Validation_Rules__c = true);
        Database.insert(ibaSettings);
        Novidea_TMF__Time_Measurement_Settings__c tmfSettings = new Novidea_TMF__Time_Measurement_Settings__c(
            Name = 'Default',
            Novidea_TMF__Stop_Triggers__c = true,
            Novidea_TMF__Timing_Account_Field_Name__c = 'Test',
            Novidea_TMF__DefaultServiceTaskName__c = 'Test',
            Novidea_TMF__limit_rows__c = '10'
        );
        Database.insert(tmfSettings);
        list<Account> accountObj = CATestDataFactory.createAccount();
        individualObj=CATestDataFactory.createIndividualRecord_Processing(); 
        String requestId='637828389bbchdh';
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new httpCalloutClassFailure());
        CACheckfromRequestId_Queueable caCheck=new CACheckfromRequestId_Queueable(requestId);
        System.enqueueJob(caCheck);
        test.stopTest();
        List<CA_Screening_on_Individual__c> individualRecords=[select id,Name__c,Name,Match_Status__c from CA_Screening_on_Individual__c];
        system.assertEquals(true, individualRecords.size()>0);
    }
}