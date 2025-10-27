/*Class Name   : SanctionOutboundServiceResponse
* Description  : Wrapper class for Response, built as part of Integration framework 
* Reference    : TSO-2837
* Created Date : 1th Oct, 2025
* Author       : Ivan Kozak
***************************************************************/

public with sharing class SanctionOutboundServiceResponse {

    public SanctionOutboundServiceRequest request {get;set;}
    public HttpResponse response {get;set;}  
    public List<Exception> errors {get;set;}  
    public List<Sanction_Check_History__c> sanctionHistoryCheckLogs {get;set;}

}