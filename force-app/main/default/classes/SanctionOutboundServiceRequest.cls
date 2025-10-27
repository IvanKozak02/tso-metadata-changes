/*Class Name   : SanctionOutboundServiceRequest
* Description  : Wrapper class for Request, built as part of Integration framework 
* Reference    : TSO-2837
* Created Date : 1th Oct,2025
* Author       : Ivan Kozak
***************************************************************/

public with sharing class SanctionOutboundServiceRequest {
    public String httpMethod {get;set;}
    public String httpEndpoint {get;set;}
    public Map<String,String> header {get;set;}
    public String requestJson {get;set;}
}