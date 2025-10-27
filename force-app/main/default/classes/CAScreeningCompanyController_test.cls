/************************************************************************************************************************************************
CAScreeningCompanyController_test
*************************************************************************************************************************************************
* @description test class for CAScreeningonCompanyController,CAScreeningCompany_Queueable
Author:        Jyothi Obillaneni 
ApexClass:     CAScreeningonCompanyController,CAScreeningCompany_Queueable
************************************************************************************************************************************************/

@isTest
public class CAScreeningCompanyController_test {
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
    static testMethod void getCAScreeningSuccessMethod()
    {
        list<string> recordIds=new list<string>();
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
        test.starttest();
        Test.setMock(HttpCalloutMock.class, new HttpCalloutClassSuccess());
        CAScreeningonCompanyController.getCAScreeningResults(recordIds);
        test.stoptest();
        Account accRecords=[select id,Name from Account where id in:recordIds];
        CA_Screening_on_Account__c companyRecord=[select id,Name,Match_Status__c from CA_Screening_on_Account__c where Account__c=:accRecords.id limit 1];
        system.assertEquals('Potential Match',companyRecord.Match_Status__c);
    }
    static testMethod void getCAScreeningFailureMethod()
    {
        list<string> recordIds=new list<string>();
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
        list<CA_Screening_on_Account__c> companyDetail=CATestDataFactory.createCompanyRecord('Error');
        test.starttest();
        Test.setMock(HttpCalloutMock.class, new HttpCalloutClassFailure());
        CAScreeningonCompanyController.getCAScreeningResults(recordIds);
        test.stoptest();
        Account accRecords=[select id,Name from Account where id in:recordIds];
        list<CA_Screening_on_Account__c> companyRecordList=[select id,Name,Match_Status__c from CA_Screening_on_Account__c where Account__c=:accRecords.id];
        system.assertEquals('Error',companyRecordList[0].Match_Status__c);
    }
}