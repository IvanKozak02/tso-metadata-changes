/************************************************************************************************************************************************
CAScreeningonIndividualControllertest
*************************************************************************************************************************************************
* @description test class for CAScreeningonIndividualController
Author:        Jyothi Obillaneni 
ApexClass:     CAScreeningonIndividualController
************************************************************************************************************************************************/

@isTest
public class CAScreeningonIndividualControllertest {
    /************************************************************************************************************************************************
HttpCalloutSuccess Class
*************************************************************************************************************************************************
* @description for success callout
************************************************************************************************************************************************/   
 public class HttpCalloutClassSuccess implements HttpCalloutMock{ 
      /************************************************************************************************************************************************
HttpCalloutClassSuccess Class
*************************************************************************************************************************************************
* @description for making the callout for successful response
* @param req for making the callout
* @return HttpResponse
************************************************************************************************************************************************/              
        public HttpResponse respond(HTTPRequest req)
        {
            String jsonRequest='['+
                '{'+ 
                ' "id": "947982494",'+
                ' "match_status": "no_match",'+
                ' "ref": "1655819571-4i_d3H57",'+
                ' "search_term": "test",'+
                ' "share_url": "https://app.complyadvantage.com/public/search/1655819571-4i_d3H57/a685567244fc",'+
                ' "created_at": "2022-06-21T13:52:51",'+
                ' "assignee_id": null,'+
                ' "tags": null,'+
                ' "certificate_url": "https://hyperioncloudapac.sharepoint.com/sites/CompCertDev/Certificates/ComplyAdvantageCertificates/947982494.pdf",'+
                ' "code": "200",'+
                ' "error": null,'+
                ' "is_succeess": true '+
                '}'+
                ']';
            HttpResponse res = new HttpResponse();
            res.setStatus('OK');
            res.setStatusCode(200);
            res.setBody(jsonRequest);
            return res;
        }
    }
     /************************************************************************************************************************************************
HttpCalloutClassFailure Class
*************************************************************************************************************************************************
* @description for failure callout
************************************************************************************************************************************************/   
    public class HttpCalloutClassFailure implements HttpCalloutMock{ 
         /************************************************************************************************************************************************
HttpCalloutClassFailure Class
*************************************************************************************************************************************************
* @description for making the callout for failed response
* @param req for making the callout
* @return HttpResponse
************************************************************************************************************************************************/              
        public HttpResponse respond(HTTPRequest req)
        {
            String jsonRequest='['+
                '{'+
                ' "id": "947982494",'+
                ' "match_status": "no_match",'+
                ' "ref": "1655819571-4i_d3H57",'+
                ' "search_term": "jdhgdh6",'+
                ' "share_url": "https://app.complyadvantage.com/public/search/1655819571-4i_d3H57/a685567244fc",'+
                ' "created_at": "2022-06-21T13:52:51",'+
                ' "assignee_id": null,'+
                ' "tags": null,'+
                ' "certificate_url": "https://hyperioncloudapac.sharepoint.com/sites/CompCertDev/Certificates/ComplyAdvantageCertificates/947982494.pdf",'+
                ' "code": "200",'+
                ' "error": null,'+
                ' "is_succeess": true '+
                '}'+
                ']';
            HttpResponse res = new HttpResponse();
            res.setStatus('Resource not found');
            res.setStatusCode(400);
            res.setBody(jsonRequest);
            return res;
        }
    }
    static testMethod void getDataTest()
    {
        list<Map<String,Object>> brokerValuesList=new list<Map<String,Object>>();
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
        list<Account> accDetail=CATestDataFactory.createAccount();
        list<CA_Screening_on_Individual__c> individualDetail=CATestDataFactory.createIndividualRecord(10);
         List<CAScreeningonIndividualController.PicklistEntry> picklist=new List<CAScreeningonIndividualController.PicklistEntry>();
        picklist=CAScreeningonIndividualController.getBrokerReview();
        brokerValuesList.add(new Map<String,Object>{
            'id'=> individualDetail[0].Id,
                'Broker_Review__c' =>individualDetail[0].Broker_Review__c
                });
        String brokerValues=JSON.serialize(brokerValuesList);
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
        CAScreeningonIndividualController.getData(accDetail[0].id);
        CAScreeningonIndividualController.getBrokerReview();
        CAScreeningonIndividualController.updateComplianceScreening(brokerValues, accDetail[0].id);
        test.stopTest();
        list<CA_Screening_on_Individual__c> individualList=[select id,Match_Status__c from CA_Screening_on_Individual__c where id in:individualDetail];
        system.assertEquals(10,individualList.size());
    }
     static testMethod void getDeleteIndividualstest()
    {
        list<string> individualList=new list<string>();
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
        list<Account> accDetail=CATestDataFactory.createAccount();
        list<CA_Screening_on_Individual__c> individualDetail=CATestDataFactory.createIndividualRecord(10);
        individualList.add(individualDetail[0].id);
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
        CAScreeningonIndividualController.deleteComplianceScreening(individualDetail[0].id);
        CAScreeningonIndividualController.deleteIndividualsList(individualList);
        test.stopTest();
        list<CA_Screening_on_Individual__c> individualRecordList=[select id,Match_Status__c from CA_Screening_on_Individual__c where id in:individualDetail];
        system.assertEquals(9,individualRecordList.size());
    }
    static testMethod void getScreeningChecktest()
    {
        list<string> individualList=new list<string>();
        list<string> statusList=new list<string>();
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
        list<Account> accDetail=CATestDataFactory.createAccount();
        list<CA_Screening_on_Individual__c> individualDetailList=CATestDataFactory.createIndividualRecord(15);
        for(CA_Screening_on_Individual__c indivdual:individualDetailList)
        {
            individualList.add(indivdual.id);
        }
        statusList.add(individualDetailList[0].Match_Status__c);
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
        try
        {
        CAScreeningonIndividualController.getSanctionCheckResults(individualList, accDetail[0].id, statusList);
        }
        catch(exception e)
        {
            system.debug('exception');
        }
        test.stopTest();
        list<CA_Screening_on_Individual__c> individualRecordList=[select id,Match_Status__c from CA_Screening_on_Individual__c where id in:individualList];
        system.assertEquals('Potential Match',individualRecordList[0].Match_Status__c);
    }
    static testMethod void getScreeningforProcessingtest()
    {
        list<string> individualList=new list<string>();
        list<string> statusList=new list<string>();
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
        list<Account> accDetail=CATestDataFactory.createAccount();
        list<CA_Screening_on_Individual__c> individualDetail=CATestDataFactory.createIndividualRecord(10);
        individualList.add(individualDetail[0].id);
        statusList.add(individualDetail[0].Match_Status__c);
        CA_Individual_Audit_History__c historyRecord=new CA_Individual_Audit_History__c();
        historyRecord.Broker_Review__c=individualDetail[0].Broker_Review__c;
        historyRecord.CA_Screening_on_Individual__c=individualDetail[0].id;
        historyRecord.ComplyAdvantage_Certificate__c=individualDetail[0].ComplyAdvantage_Certificate__c;
        historyRecord.ComplyAdvantage_Id__c=individualDetail[0].ComplyAdvantage_Id__c;
        historyRecord.Match_Status__c=individualDetail[0].Match_Status__c;
        historyRecord.Screened_By__c=individualDetail[0].Screened_By__c;
        historyRecord.Screening_Date__c=individualDetail[0].Screening_Date__c;
        historyRecord.SearchReference_Id__c=individualDetail[0].SearchReference_Id__c;
        insert historyRecord;
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
        try
        {
        CAScreeningonIndividualController.getSanctionCheckResults(individualList, accDetail[0].id, statusList);
        CAScreeningonIndividualController.getComplianceHistory(individualDetail[0].id);
        }
        catch(exception e)
        {
            system.debug('exception');
        }
        test.stopTest();
        list<CA_Screening_on_Individual__c> individualRecordList=[select id,Match_Status__c from CA_Screening_on_Individual__c where id in:individualDetail];
        system.assertEquals('Potential Match',individualRecordList[0].Match_Status__c);
    }
     static testMethod void getUpdatedIndividualsMethod()
    {
        list<CA_Screening_on_Individual__c> individualList=new list<CA_Screening_on_Individual__c>();
        list<string> statusList=new list<string>();
        list<string> individualIds=new list<string>();
        User thisUser=[select id from User where id=:UserInfo.getUserId()];
         system.runAs(thisUser)
        {
        list<Novidea_HPC__General_Switches__c> switchObj=CATestDataFactory.createGeneralSwitches(); 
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
        list<UserRole> roleObj=CATestDataFactory.createUserRole();
        list<User> userObj=CATestDataFactory.createUser();
        list<Group> gpObj=CATestDataFactory.createGroup();
        list<Account> accDetail=CATestDataFactory.createAccount();
        list<CA_Screening_on_Individual__c> individualDetail=CATestDataFactory.createIndividualRecord(10);
        individualIds.add(individualDetail[0].id);
        individualList.addAll(individualDetail);        
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
        try
        {
        CAScreeningonIndividualController.updateIndividuals(individualList);
        CAScreeningonIndividualController.fetchUserDetails();
        CAScreeningonIndividualController.getUserInfoDetails(userObj[0].Name,individualIds);
        }
        catch(exception e)
        {
          system.debug('exception');  
        }
        test.stopTest();
        list<CA_Screening_on_Individual__c> individualRecordList=[select id,Match_Status__c from CA_Screening_on_Individual__c where id in:individualIds];
        system.assertEquals('Potential Match',individualRecordList[0].Match_Status__c);
        }
    }
}