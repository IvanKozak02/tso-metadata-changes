/************************************************************************************************************************************************
CARequestId_RestAPITest
*************************************************************************************************************************************************
* @description test class for CARequestId_RestAPI
Author:        Jyothi Obillaneni 
ApexClass:     CARequestId_RestAPI
************************************************************************************************************************************************/

@isTest
public class CARequestId_RestAPITest {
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
            String jsonRequest='[' +
                '{'+
                ' "id":"1031264601",'+
                ' "match_status":"no_match",'+
                ' "ref":"1663768238-q6YDWhNQ",'+
                ' "search_term":"teshhdh",'+
                ' "client_ref":"CNT00020647",'+
                ' "share_url":"https://app.complyadvantage.com/public/search/1663768238-q6YDWhNQ/76b2e3ca7c63",'+
                ' "created_at":"2022-09-21T13:50:38",'+
                ' "assignee_id":"17658",'+
                ' "tags":null,'+
                ' "certificate_url":"https://hyperioncloudapac.sharepoint.com/sites/CompCertDev/Certificates/ComplyAdvantageCertificates/1031264601.pdf",'+
                ' "code":"200",'+
                ' "error":null,'+
                ' "is_succeess":true,'+
                ' "salesforce_record_id":"CSI-13245" '+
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
            String jsonRequest='[' +
                '{'+
                ' "id":"1031264601",'+
                ' "match_status":"no_match",'+
                ' "ref":"1663768238-q6YDWhNQ",'+
                ' "search_term":"teshhdh",'+
                ' "client_ref":"CNT00020647",'+
                ' "share_url":"https://app.complyadvantage.com/public/search/1663768238-q6YDWhNQ/76b2e3ca7c63",'+
                ' "created_at":"2022-09-21T13:50:38",'+
                ' "assignee_id":"17658",'+
                ' "tags":null,'+
                ' "certificate_url":"https://hyperioncloudapac.sharepoint.com/sites/CompCertDev/Certificates/ComplyAdvantageCertificates/1031264601.pdf",'+
                ' "code":"200",'+
                ' "error":null,'+
                ' "is_succeess":true,'+
                ' "salesforce_record_id":"CSI-13245" '+
                '}'+
                ']';
            HttpResponse res = new HttpResponse();
            res.setStatus('Resource not found');
            res.setStatusCode(400);
            res.setBody(jsonRequest);
            return res;
        }
    }
    static testMethod void getRequestAPIMethod()
    {
        test.startTest();
        Test.setMock(HttpCalloutMock.class, new HttpCalloutClassSuccess());
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.request.params.put('requestId', 'b21d6e4d-8e07-45f4-b7c4-5e74a1dec9cb');
        Map<String,String> paramsMap =req.params;
        String requestId=paramsMap.get('requestId');
        req.requestURI = '/services/apexrest/ComplianceAcknowledgement/?requestId='+requestId;  //Request URL
        req.httpMethod = 'GET';
        RestContext.response= res;
        CARequestId_RestAPI.doGetMethod();
        test.stopTest();
        system.assertEquals('b21d6e4d-8e07-45f4-b7c4-5e74a1dec9cb', requestId);
    }
    static testMethod void getRequestAPIMethod1()
    {
        test.startTest();
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        Map<String,String> paramsMap =req.params;
        String requestId=paramsMap.get('requestId');
        req.requestURI = '/services/apexrest/ComplianceAcknowledgement/?requestId='+requestId;  //Request URL
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response= res;
        CARequestId_RestAPI.doGetMethod();
        test.stopTest();
        system.assertEquals(null, requestId);
    }
}