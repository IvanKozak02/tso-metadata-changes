/************************************************************************************************************************************************
CAScreeningResultsController_test
*************************************************************************************************************************************************
* @description test class for CAScreeningResultsController   
Author:        Jyothi Obillaneni 
ApexClass:     CAScreeningResultsController
************************************************************************************************************************************************/

@isTest
public class CAScreeningResultsController_test {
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
        public HttpResponse respond(HTTPRequest req){
            string jsonRequest=
                '{'+
                ' "id": "947982494",'+
                ' "match_status": "potential_match",'+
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
                '}';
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
        public HttpResponse respond(HTTPRequest req){
            string jsonRequest=
                '{'+
                ' "id": "947982494",'+
                ' "match_status": "potential_match",'+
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
                '}';
            HttpResponse res = new HttpResponse();
            res.setStatus('Bad Request');
            res.setStatusCode(400);
            res.setBody(jsonRequest);
            return res;
        }
    }
    static testMethod void getScreenedResultsMethod()
    {
        list<Map<String,Object>> brokerValuesList=new list<Map<String,Object>>();
        User thisUser=[select id from User where id=:UserInfo.getUserId()];
        system.runAs(thisUser)
        {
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
            list<CA_Screening_on_Account__c> companyDetail=CATestDataFactory.createCompanyRecord('Potential Match');
            CAScreeningResultsController.WrapperData wrap=new CAScreeningResultsController.WrapperData();
            wrap=CAScreeningResultsController.getRecordTypeNameLWC(accDetail[0].id);
            brokerValuesList.add(new Map<String,Object>{
                'id'=> companyDetail[0].Id,
                    'Broker_Review__c' =>companyDetail[0].Broker_Review__c
                    });
            String brokerValues=JSON.serialize(brokerValuesList);
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
            CAScreeningResultsController.fetchLatestScreenedAccounts(accDetail[0].id, true);
            CAScreeningResultsController.getRecordTypeNameLWC(accDetail[0].id);
            CAScreeningResultsController.updateComplianceScreening(brokerValues, accDetail[0].id);
            test.stopTest();
            Account accDetails=[select id,Name from Account where id=:accDetail[0].id];
            list<CA_Screening_on_Account__c> companyDetailList=[select id,Name,Match_Status__c from CA_Screening_on_Account__c where Account__c=:accDetails.id];
            system.assertEquals(true,companyDetailList.size()>0);
        }
    }
    static testMethod void getLatestResultsMethod()
    {
        list<string> recordIds=new list<string>();
        list<Map<String,Object>> brokerValuesList=new list<Map<String,Object>>();
        User thisUser=[select id from User where id=:UserInfo.getUserId()];
        system.runAs(thisUser)
        {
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
            recordIds.add(accDetail[0].id);
            list<CA_Screening_on_Account__c> companyDetail=CATestDataFactory.createCompanyRecord('Potential Match');
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
            CAScreeningResultsController.getCALatestResults(recordIds);
            test.stopTest();
            Account accDetails=[select id,Name from Account where id in:recordIds];
            CA_Screening_on_Account__c companyDetails=[select id,Name,Match_Status__c from CA_Screening_on_Account__c where Account__c=:accDetail[0].id limit 1];
            system.assertEquals('Potential Match',companyDetails.Match_Status__c);
        }
    }
    static testMethod void getSanctionsUpdateMethod()
    {
        list<string> recordIds=new list<string>();
        list<CA_Screening_on_Account__c> updatedSanctions=new list<CA_Screening_on_Account__c>();
        list<Map<String,Object>> brokerValuesList=new list<Map<String,Object>>();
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
            recordIds.add(accDetail[0].id);
            list<CA_Screening_on_Account__c> companyDetail=CATestDataFactory.createCompanyRecord('Potential Match');
            updatedSanctions.addAll(companyDetail);
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
            CAScreeningResultsController.updateSanctions(updatedSanctions);
            test.stopTest();
            Account accDetails=[select id,Name from Account where id in:recordIds];
            CA_Screening_on_Account__c companyDetails=[select id,Name,Notes__c,Match_Status__c from CA_Screening_on_Account__c where Account__c=:accDetail[0].id limit 1];
            system.assertEquals('test',companyDetails.Notes__c);
        }
    }
    static testMethod void getuserDetailsMethod()
    {
        list<string> recordIds=new list<string>();
        list<string> sanctionIds=new list<string>();
        list<Map<String,Object>> brokerValuesList=new list<Map<String,Object>>();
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
            recordIds.add(accDetail[0].id);
            list<CA_Screening_on_Account__c> companyDetail=CATestDataFactory.createCompanyRecord('Potential Match');
            sanctionIds.add(companyDetail[0].id);
            test.startTest();
            Test.setMock(HttpCalloutMock.class, new httpCalloutClassSuccess());
            CAScreeningResultsController.fetchUserDetails();
            CAScreeningResultsController.getUserInfoDetails(userObj[0].Name,sanctionIds);
            test.stopTest();
            Account accDetails=[select id,Name from Account where id in:recordIds];
            CA_Screening_on_Account__c companyDetails=[select id,Name,Match_Status__c from CA_Screening_on_Account__c where Account__c=:accDetail[0].id limit 1];
            system.assertEquals('Potential Match',companyDetails.Match_Status__c);
        }
    }
}