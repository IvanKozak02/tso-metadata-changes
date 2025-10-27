/************************************************************************************************************************************************
CARequestId_RestAPI 
*************************************************************************************************************************************************
* @description Rest API for integrating with azure to process the requestId to get the screening results.
Author:        Jyothi Obillaneni 
TestClass:     CARequestId_RequestAPITest
************************************************************************************************************************************************/
@RestResource(urlMapping='/ComplianceAcknowledgement/')
global with sharing class CARequestId_RestAPI {
    /************************************************************************************************************************************************
* @description to initiate the screening for processing records
************************************************************************************************************************************************/   
    @httpGet
    global static void doGetMethod(){
        Map<String,String> paramsMap = RestContext.request.params;
        String requestId=paramsMap.get('requestId');
        if(requestId!=null)
        {
            RestContext.response.statusCode=200;
            RestContext.response.responseBody=Blob.valueOf('OK');
            system.debug('requestId-----'+requestId);
            System.enqueueJob(new CACheckfromRequestId_Queueable(requestId));   
        }
        else if(requestId==null)
        {
            RestContext.response.statusCode=400;
            RestContext.response.responseBody=Blob.valueOf('Failed, sending the request without RequestId');
        }
        
    }
}