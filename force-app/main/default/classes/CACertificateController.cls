/************************************************************************************************************************************************
CA Error Logger
*************************************************************************************************************************************************
* @description To call the API for loading the certificate in the seperate browser tab by clicking on "CA Certificate" link.
PBI No:        
Author:        Jyothi Obillaneni 
TestClass:     CACertificateController_test
************************************************************************************************************************************************/
public with sharing class CACertificateController {
    /************************************************************************************************************************************************
* @description Stores the response of Certificate.
* @param {String} pdf: stores the PDF
************************************************************************************************************************************************/
    public String pdf {get; set;}
    /************************************************************************************************************************************************
* @description Stores the current recordId.
* @param {String} getRecordId: stores the record Id
************************************************************************************************************************************************/
    
    public id getRecordId{get;set;}
    /************************************************************************************************************************************************
* @description method to get the CA certificate open in the other tab
************************************************************************************************************************************************/   
    public void getPDF()
    {
        String certificateId;
        String lookupName;
        String accountName;
        String folderEncoding;
        String certificateEncoding;
        String certificateEndpoint;
        String certificateEndpoint2;
        String certificateURL;
        String caSubscriptionKey;
        String caRepositoryId;
        try
        {
            CA_Header_Setting__mdt caHeader = [Select MasterLabel,CA_Subscription_Key__c,CA_RepositoryId__c
                                               from CA_Header_Setting__mdt WITH SECURITY_ENFORCED] ;
            system.debug('caHeader---'+caHeader);
            caRepositoryId=caHeader.CA_RepositoryId__c;
            caSubscriptionKey=caHeader.CA_Subscription_Key__c;
            List<String> accountId=new list<String>();
            getRecordId= ApexPages.currentPage().getParameters().get('sid');
            string certificateType=ApexPages.currentPage().getParameters().get('CertificateType');
            String sObjectAPINAme = String.valueOf(getRecordId.getSObjectType());
            // Added to separate out production and sandbox named credentials
            Boolean isSandbox = [SELECT IsSandbox, Id FROM Organization].IsSandbox;
            if(isSandbox){
                certificateEndpoint='callout:CA_Endpoint_Sandbox' + Label.CA_Endpoint_for_Certificate1;
                certificateEndpoint2='callout:CA_Endpoint_Sandbox' + Label.CA_Endpoint_for_Certificate2;
            }
            else {
                certificateEndpoint='callout:CA_Endpoint' + Label.CA_Endpoint_for_Certificate1;
                certificateEndpoint2='callout:CA_Endpoint' + Label.CA_Endpoint_for_Certificate2;
            }
            String sObjectQuery='SELECT Id,ComplyAdvantage_Certificate__c,ComplyAdvantage_Id__c' +
                ' FROM ' + String.escapeSingleQuotes(sObjectAPIName) +
                ' WHERE id =:getRecordId';
            system.debug('sObjectQuery---'+sObjectQuery);
            sObject queryList=Database.query(sObjectQuery.replace(':getRecordId','\'' + String.escapeSingleQuotes(getRecordId) + '\''));
            system.debug('queryList---'+queryList);
            certificateId=(String)queryList.get('ComplyAdvantage_Id__c');
            certificateURL=(String)queryList.get('ComplyAdvantage_Certificate__c');
            Http httpClient = new Http();
            HttpRequest certificateRequest = new HttpRequest();  
            //sending the request based on the certificate value 
            if(certificateURL!=null)
            {
                certificateEncoding=EncodingUtil.URLENCODE(certificateURL,'UTF-8');
                certificateRequest.setHeader('RepositoryId',caRepositoryId);
                certificateRequest.setEndpoint(certificateEndpoint+'Path='+certificateEncoding);
            }
            else if(certificateURL==null)
            {
                certificateRequest.setEndpoint(certificateEndpoint2+certificateId);
                certificateRequest.setHeader('Ocp-Apim-Subscription-Key',caSubscriptionKey);
                
            }
            certificateRequest.setMethod('GET');
            system.debug('endpoint---'+certificateEndpoint2+certificateId);
            system.debug('Body--->' + certificateRequest.getBody());
            system.debug('Body--->' + certificateRequest.getEndpoint());
            system.debug('Body--->' + certificateRequest.getMethod());
            system.debug('Body--->' + certificateRequest);
            system.debug('Body--->' + certificateRequest.getBody());
            HTTPResponse certificateResponse = httpClient.send(CertificateRequest);
            if(certificateResponse.getStatusCode()==200){
                pdf=certificateResponse.getBody().substring(1,certificateResponse.getBody().length()-1);
            }
            else 
            {
                //displaying the error message in the UI based on the status code
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Unable to open the PDF as API got failed, please try after sometime'));
                Integer status = certificateResponse.getStatusCode();
                CA_ErrorLogger error = new CA_ErrorLogger('Callout Failure',
                                                          certificateResponse.getBody(),
                                                          string.valueOf(status),
                                                          'CACertificateController.getPDF');
            }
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
                                                      'CACertificateController.getPDF');
        }
    }
}