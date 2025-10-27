/************************************************************************************************************************************************
CA Utilstest
*************************************************************************************************************************************************
* @description test class for CAUtils   
Author:        Jyothi Obillaneni 
ApexClass: CAUtils
************************************************************************************************************************************************/

@isTest
public class CAUtilsTest {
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
    static testMethod void getValueTest()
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
        CA_Object_Mapping__mdt caMapping = [Select MasterLabel,AccountName__c,AccountCountryCode__c,AccountId__c,AccountRecordType__c
                                            from CA_Object_Mapping__mdt where MasterLabel=:'Account' WITH SECURITY_ENFORCED];
        list<Account> accDetail=CATestDataFactory.createAccount();
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new HttpCalloutClassSuccess());
        for(Account accRecord:accDetail)
        {
        CAUtils.getValue(accRecord, caMapping.AccountName__c);
        }
        test.stopTest();
        CA_Object_Mapping__mdt caMappingRecord=[select MasterLabel,AccountName__c,AccountCountryCode__c,AccountId__c,AccountRecordType__c 
                                                from CA_Object_Mapping__mdt where MasterLabel=:'Account' WITH SECURITY_ENFORCED];
        system.assertEquals('Name',caMappingRecord.AccountName__c);
        
    }
}