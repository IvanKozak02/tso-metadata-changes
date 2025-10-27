/************************************************************************************************************************************************
CACertificateController_test
*************************************************************************************************************************************************
* @description test class for CACertificateController 
Author:        Jyothi Obillaneni 
ApexClass:     CACertificateController
************************************************************************************************************************************************/

@isTest
public class CACertificateController_test {
    /************************************************************************************************************************************************
HttpCalloutSuccess Class
*************************************************************************************************************************************************
* @description for success callout
************************************************************************************************************************************************/
    public class HttpCalloutClass implements HttpCalloutMock{   
        /************************************************************************************************************************************************
HttpCalloutSuccess Class
*************************************************************************************************************************************************
* @description for making the callout for successful response
* @param req for making the callout
* @return HttpResponse
************************************************************************************************************************************************/
        
        public HttpResponse respond(HTTPRequest req){
            String jSONRequest='HHSHHHHDGHHDHJDJDjsdhdgsbsnjdsd';
            HttpResponse res = new HttpResponse();
            res.setStatus('OK');
            res.setStatusCode(200); 
            res.setBody(jsonRequest);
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
HttpCalloutSuccess Class
*************************************************************************************************************************************************
* @description for making the callout for failed response
* @param req for making the callout
* @return HttpResponse
************************************************************************************************************************************************/
        
        public HttpResponse respond(HTTPRequest req){
            String jSONRequest='HHSHHHHDGHHDHJDJDjsdhdgsbsnjdsd';
            HttpResponse res = new HttpResponse();
            res.setStatus('OK');
            res.setStatusCode(400); 
            res.setBody(jsonRequest);
            return res;
        }
    }
    static testMethod void getPDFtest()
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
        system.debug('companyDetail----'+companyDetail[0].id);
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new HttpCalloutClassFailure());
        CACertificateController certificate=new CACertificateController();
        PageReference pageRef = Page.CACertificateLinkPage;
        pageRef.getParameters().put('CertificateType', String.valueOf('Company'));
        pageRef.getParameters().put('sid', String.valueOf(companyDetail[0].id));
        Test.setCurrentPage(pageRef);
        certificate.getPDF();
        test.stopTest();
        CA_Screening_on_Account__c companyRecords=[select id,Name,ComplyAdvantage_Certificate__c from CA_Screening_on_Account__c where Account__c=:accDetail[0].id];
        system.assertEquals('https://test.salesforce.com', companyRecords.ComplyAdvantage_Certificate__c);
    }
}