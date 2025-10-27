/************************************************************************************************************************************************
CACommentsController_test
*************************************************************************************************************************************************
* @description test class for CACommentsController
Author:        Jyothi Obillaneni 
ApexClass:     CACommentsController
************************************************************************************************************************************************/
@isTest
public class CACommentsController_test {
    
    /************************************************************************************************************************************************
HttpCalloutSuccess Class
*************************************************************************************************************************************************
* @description for success callout
************************************************************************************************************************************************/   
    public class ExampleCalloutMock implements HttpCalloutMock{   
        /************************************************************************************************************************************************
ExampleCalloutMock Class
*************************************************************************************************************************************************
* @description for making the callout for successful response
* @param req for making the callout
* @return HttpResponse
************************************************************************************************************************************************/      
        public HttpResponse respond(HTTPRequest req)
        {
            String jsonRequest=
                '[' +
                '{' +
                ' "message":"CA Comments",'+ 
                ' "created_at":"2024-01-11T07:37:25.698",'+
                ' "user_id":31747,'+
                ' "userName":"Compliance Test",'+
                ' "userEmail":"HiblCompliancetest@howdengrp.com" '+
                '}' +
                ']';
            HttpResponse res = new HttpResponse();
            res.setStatus('OK');
            res.setStatusCode(200);
            res.setBody(jsonRequest);
            return res;
        }
    }
    static testMethod void getCommentsMethodforSanction()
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
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        CACommentsController.CommentResponseStatus comments=new CACommentsController.CommentResponseStatus();
        comments=CACommentsController.getCommentsfromCAMethod(companyDetail[0].id);
        test.stopTest();
        CA_Screening_on_Account__c accountDetail=[select id,Name,Match_Status__c from CA_Screening_on_Account__c where id=:companyDetail[0].id];
        system.assertEquals('Potential Match', accountDetail.Match_Status__c);
    }
    static testMethod void getCommentsMethodforIndividual()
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
        list<CA_Screening_on_Individual__c> individualDetail=CATestDataFactory.createIndividualRecord(1);
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        CACommentsController.CommentResponseStatus comments=new CACommentsController.CommentResponseStatus();
        comments=CACommentsController.getCommentsfromCAMethod(individualDetail[0].id);
        test.stopTest();
        CA_Screening_on_Individual__c indDetail=[select id,Name,Match_Status__c from CA_Screening_on_Individual__c where id=:individualDetail[0].id];
        system.assertEquals('Potential Match', indDetail.Match_Status__c);
    }
}