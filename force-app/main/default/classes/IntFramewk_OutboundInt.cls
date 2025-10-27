/*Class Name   : SanctionIntFrameworkOutboundInt
* Description  : This class is part of Outbound Integration Framework,implementing Outbound REST API
* Reference    : TSO-2837
* Created Date : 1th Oct,2025
* Author       : Ivan Kozak
***************************************************************/

public with sharing class IntFramewk_OutboundInt {
    //  static DBP_Exiger_Integration_Configuration__mdt httpMdtConfig;
    private SanctionOutboundServiceRequest serviceRequest = new SanctionOutboundServiceRequest();
    private SanctionOutboundServiceResponse serviceResponse = new SanctionOutboundServiceResponse();

    List<SanctionOutboundServiceResponse> logStore = new List<SanctionOutboundServiceResponse>();
    boolean isRequestLogged = false;
    String serviceType = '';
    String serviceName='';
    
    
    /**Description : Create service request from metadata, with requestjson
     **return type : SanctionOutboundServiceResponse **/
    public SanctionOutboundServiceRequest sendRequest(Integration_Configuration__mdt httpMdtConfig, String jsonData,Map<String,String> headerMap){
        
        if(httpMdtConfig == null){
            throw new SanctionCustomException('MetaData ' + httpMdtConfig.MasterLabel + ' configuration is missing');
        }
        else{
            this.serviceName = httpMdtConfig.Http_Method__c;
            this.serviceType = httpMdtConfig.MasterLabel;
            serviceRequest.httpEndpoint = httpMdtConfig.Endpoint__c;
            serviceRequest.httpMethod = httpMdtConfig.Http_Method__c;
            if(headerMap != null && !headerMap.isEmpty() && !String.isBlank(jsonData)){
                serviceRequest.header = headerMap;
            }
            if(String.isNotEmpty(jsonData)){
                serviceRequest.requestJson = jsonData;
            }
            
            
        }
        
        return serviceRequest;
    }
    
    
    
    
    /** Description : This is the execute method which fires the request & assign values in response wrapper for the REST APT Integration
     ** return type : SanctionOutboundServiceResponse **/
    public SanctionOutboundServiceResponse execute(){
        
        HttpResponse resExecute = null;//fireRequest();         
        serviceResponse.request = serviceRequest;        
        serviceResponse.response = resExecute;
        System.debug('reqBody => ' + serviceRequest.requestJson);
        System.debug('resBody => ' + resExecute.getBody());
        System.debug('resStatus => ' + resExecute.getStatusCode());
        if(resExecute.getStatusCode() != 200){
            isRequestLogged = true;
        }
        
        // if(isRequestLogged){
        //     logStore.add(serviceResponse);
        //     serviceResponse.sanctionHistoryCheckLogs = insertSanctionHistoryCheckLog();

        //     //TODO in case we will have some log object
        // }
        
        return serviceResponse;      
    }
    
    /** Description : This is the method for firing the request which return the response for the REST APT Integration
     ** return type : HttpResponse **/
    public HttpResponse fireRequest(){
        
        String endpointURL = serviceRequest.httpEndpoint;
        Http http = new Http();
        HttpResponse response;
        HttpRequest request = new HttpRequest();
        
        if(Test.isRunningTest()){
            System.debug('chkendpt ' + endpointURL);
            request.setEndpoint(endpointURL);  
        }
        
        if(!Test.isRunningTest()){
           request.setEndpoint('callout:' + endpointURL);   
        }
        
        request.setMethod(serviceRequest.httpMethod);
        request.setTimeout(120000);
        
        // set headers
        if(serviceRequest.header != null){
            for(String str : serviceRequest.header.keyset()){
                request.setHeader(str, serviceRequest.header.get(str));
            }
        }
        
        // set body
        if(String.isNotBlank(serviceRequest.requestJson)){ 
            request.setBody(serviceRequest.requestJson);                       
        }  
        
        
        response = http.send(request);
        return response;
    }
    
    /** Description : This is the insert method for the log request & response for the REST APT Integration
     ** return type : **/
    public List<Sanction_Check_History__c> insertSanctionHistoryCheckLog(){
        List<Sanction_Check_History__c> logsToSave = new List<Sanction_Check_History__c>();
        for(SanctionOutboundServiceResponse res : logStore)
        {
            Sanction_Check_History__c objlog = new Sanction_Check_History__c();
            // objlog.DBP_Endpoint__c = res.request.HttpEndPoint;
            // objlog.DBP_Request_Body__c = res.request.requestJson ;
            // objlog.DBP_Response_Body__c = res.response.getBody();
            // objlog.DBP_Status__c = res.response.getStatus();
            // objlog.DBP_Status_Code__c = String.valueof(res.response.getStatusCode());
            // objlog.DBP_serviceName__c = serviceName;
            // objlog.DBP_serviceType__c= serviceType;
            // if(serviceType == DBP_ExigerConstants.ScreeningPOST){
            //      DBP_ExigerScreeningFirmReq firmReq = (DBP_ExigerScreeningFirmReq)JSON.deserialize(res.request.requestJson,DBP_ExigerScreeningFirmReq.class);
            // 	 objlog.DBP_SObject_ID__c = firmReq.screening.novideaId;
            //      objlog.DBP_SObject_Type__c = DBP_ExigerConstants.SObjectAccount;
            // }
            // if(serviceType == DBP_ExigerConstants.DEACTIVATEPOST){
            //      DBP_ExigerDeactivateReq deacReq = (DBP_ExigerDeactivateReq)JSON.deserialize(res.request.requestJson,DBP_ExigerDeactivateReq.class);
            // 	 objlog.DBP_SObject_ID__c = String.ValueOf(deacReq.thirdPartyId);
            //      objlog.DBP_SObject_Type__c = DBP_ExigerConstants.SObjectAccount;
            // }
           
            
            // List<String> headerKeyList = res.response.getHeaderKeys();
            // Map<String,string> headerMap = new Map<String,string>();
            // for(String str : headerKeyList){
            //     headerMap.put(String.valueOf(str),String.valueOf(res.response.getHeader(str)));
            // }
            // objlog.DBP_Header__c = JSON.serializePretty(headerMap);
            // logsToSave.add(objlog);
        }
        
        return logsToSave;
        
    }    
}