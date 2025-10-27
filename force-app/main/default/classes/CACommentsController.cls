/************************************************************************************************************************************************
CA Comments Controller
*************************************************************************************************************************************************
* @description To display the comments by calling an CA API.
PBI No:        
Author:        Jyothi Obillaneni 
TestClass:     CACommentsController_test
************************************************************************************************************************************************/
public with sharing class CACommentsController { 
    /************************************************************************************************************************************************
* @description To call the CA API for retrieving the comments from comply advantage
* @param complianceId to stores the recordId of the entity that has been selected in the UI
* @return the CommentResponseStatus wrapper data
************************************************************************************************************************************************/ 
    @AuraEnabled(cacheable=true)
    public static CommentResponseStatus getCommentsfromCAMethod(Id complianceId){
        CommentResponseStatus responseStatus;
        //try
        //{
        String sObjectAPINAme = String.valueOf(complianceId.getSObjectType());
        string sObjectAPIName1='CA_Account_Audit_History__c';
        String caSubscriptionKey;
        String caRepositoryId;
        string searchReferenceId;
        string endpointforComments;
        list<object>newList=new list<object>();
        // Added to separate out production and sandbox named credentials
        Boolean isSandbox = [SELECT IsSandbox, Id FROM Organization].IsSandbox;
        if(isSandbox){
            endpointforComments='callout:CA_Endpoint_Sandbox' + Label.CA_Endpoint_for_Comments;
        }
        else {
            endpointforComments='callout:CA_Endpoint' + Label.CA_Endpoint_for_Comments;
        }
        System.debug(endpointforComments);
        //list<string>caCommentsList=new list<string>();
        CommentWrapper caComments=new CommentWrapper();
        responseStatus=new CommentResponseStatus();
        responseStatus.caCommentsList=new list<CommentWrapper>();
        responseStatus.commentlist=new list<String>();
        String sObjectQuery;
        if(sObjectAPINAme=='CA_Screening_on_Account__c')
        {
            sObjectQuery='SELECT Id,Notes__c, CA_Screening_on_Account__c,NotesUpdatedDate__c,SearchReference_Id__c' + 
                ' FROM ' + String.escapeSingleQuotes(sObjectAPINAme1) +
                ' WHERE CA_Screening_on_Account__c =:complianceId ORDER BY NotesUpdatedDate__c DESC ';
        }
        else if(sObjectAPINAme=='CA_Screening_on_Individual__c')
        {
            sObjectQuery='SELECT Id,Notes__c, CA_Screening_on_Individual__c,NotesUpdatedDate__c,SearchReference_Id__c' + 
                ' FROM ' + String.escapeSingleQuotes(sObjectAPINAme1) +
                ' WHERE CA_Screening_on_Individual__c =:complianceId ORDER BY NotesUpdatedDate__c DESC ';
        }
        system.debug('sObjectQuery---'+sObjectQuery);
        list<sObject> queryList=Database.query(sObjectQuery.replace(':complianceId','\'' + String.escapeSingleQuotes(complianceId) + '\''));
        string notes;
        DateTime sanctionNotesDate;
        for(sObject objectName:queryList)
        {
            CommentWrapper newComment=new CommentWrapper();
            notes=(String)objectName.get('Notes__c');
            sanctionNotesDate = (DateTime)objectName.get('NotesUpdatedDate__c');
            if(notes!=null)
            {
                string updatedDateTime=sanctionNotesDate.format();
                newComment.updatedDate = updatedDateTime;
                newComment.updatedBy = userInfo.getName();
                newComment.updatedSystem = 'Novidea';
                newComment.caComments = notes;
                responseStatus.caCommentsList.add(newComment);
            }
        }
        CA_Header_Setting__mdt caHeader = [Select MasterLabel,CA_Subscription_Key__c,CA_RepositoryId__c
                                           from CA_Header_Setting__mdt WITH SECURITY_ENFORCED] ;
        String sObjectQueryfromSanction='SELECT Id,SearchReference_Id__c' + 
            ' FROM ' + String.escapeSingleQuotes(sObjectAPINAme) +
            ' WHERE Id =:complianceId';
        sObject sanctionquery=Database.query(sObjectQueryfromSanction.replace(':complianceId','\'' + String.escapeSingleQuotes(complianceId) + '\''));
        searchReferenceId=(String)sanctionquery.get('SearchReference_Id__c');
        caRepositoryId=caHeader.CA_RepositoryId__c;
        caSubscriptionKey=caHeader.CA_Subscription_Key__c;
        HTTP httpClient=new HTTP();
        HTTPRequest commentRequest = new HTTPRequest();
        HttpResponse commentResponse = new HttpResponse();
        commentRequest.setHeader('Content-Type', 'application/json');
        commentRequest.setHeader('RepositoryId',caRepositoryId);
        commentRequest.setHeader('Ocp-Apim-Subscription-Key',caSubscriptionKey);
        //Setting the endpoint
        commentRequest.setEndpoint(endpointforComments+searchReferenceId);            
        commentRequest.setMethod('GET');
        commentResponse =  httpClient.send(commentRequest);  
        system.debug('commentResponse---'+commentResponse.getBody());
        //Checking the condition whether the status code of response is 200 and response is not equal to the CAResponse(which don't have the comments in CA)
        responseStatus=mapCommentsData(commentResponse,responseStatus,notes);
        /* }
catch(exception e)
{
CA_ErrorLogger error = new CA_ErrorLogger(e.getTypeName(),
e.getMessage(),
null,
'CACommentsController.getCommentsfromCAMethod');
}*/
        return responseStatus;
    }
    /************************************************************************************************************************************************
* @description To call the CA API for retrieving the comments from comply advantage
* @param commentResponse to stores the response of the comment API
* @param responseStatus to stores the wrapper data
* @param notes to stores the notes value from the sanction or individual objects
* @return the CommentResponseStatus wrapper data
************************************************************************************************************************************************/ 
    public static CommentResponseStatus mapCommentsData(HttpResponse commentResponse,CommentResponseStatus responseStatus,string notes)
    {
        String caResponse='No comments are added for this record ';
        if(commentResponse.getStatusCode()==200 && commentResponse.getBody()!=caResponse )
        {
            list<CommentResponseWrapper> responseWrapperList=(list<CommentResponseWrapper>) System.JSON.deserialize(commentResponse.getBody(), list<CommentResponseWrapper>.class);
            Object commentResponseResult = (Object) JSON.deserializeUntyped(commentResponse.getBody());
            CommentWrapper newComment;
            List<CommentWrapper> comments = new List<CommentWrapper>();
            for(CommentResponseWrapper responseWrapper : responseWrapperList)
            {
                system.debug('responseWrapper----'+responseWrapper);
                newComment=new CommentWrapper();
                String mydate=responseWrapper.created_at;
                DateTime caDateTime =   DateTime.ValueofGmt(mydate.replace('T', ' ')); 
                String updatedDateTime=caDateTime.format();
                newComment.updatedDate = updatedDateTime;
                newComment.updatedBy = responseWrapper.userName;
                newComment.updatedSystem = 'CA System';
                newComment.caComments = responseWrapper.message;
                comments.add(newComment);
                
            }
            List<CommentWrapper> allComments = responseStatus.caCommentsList;
            system.debug('responseStatus---'+allComments);
            allComments.addAll(comments);
            system.debug('responseStatus---'+allComments);
            allComments.sort();
            responseStatus.caCommentsList = allComments;
            system.debug('responseStatus---'+responseStatus);
        }
        //Checking the condition whether the status code of response is 200 and response is equal to the CAResponse(which don't have the comments in CA).
        else if(commentResponse.getStatusCode()==200 && commentResponse.getBody()==caResponse && notes==null )
        {
            responseStatus.commentlist.add(caResponse); 
        }
        return responseStatus;
    }
    /************************************************************************************************************************************************
CommentResponseWrapper
*************************************************************************************************************************************************
* @description To store the JSON data of comment response
************************************************************************************************************************************************/   
    public class CommentResponseWrapper{        
        public String message;
        public String created_at;
        public Integer user_id;
        public String userName;
        public String userEmail;
        
    }
    /************************************************************************************************************************************************
CommentResponseStatus
*************************************************************************************************************************************************
* @description To store the different data types of data
************************************************************************************************************************************************/   
    public class CommentResponseStatus
    {
        /**************************************************************************************************************************************************
* @description To store the comments data
************************************************************************************************************************************************/ 
        @AuraEnabled
        public list<String> commentlist{get;set;}
        /**************************************************************************************************************************************************
* @description To store the comments data
************************************************************************************************************************************************/ 
        @AuraEnabled
        public list<CommentWrapper> caCommentsList{get;set;}
        
    }
    public class CommentWrapper implements Comparable{  
        @AuraEnabled
        public String updatedDate;
        @AuraEnabled
        public String updatedBy;
        @AuraEnabled
        public String updatedSystem;
        @AuraEnabled
        public String caComments;
        public Integer compareTo(Object compareTo) {
            CommentWrapper compareToWrapper = (CommentWrapper)compareTo;
            if (DateTime.parse(updatedDate) == DateTime.parse(compareToWrapper.updatedDate)) 
                return 0;
            if (DateTime.parse(updatedDate) < DateTime.parse(compareToWrapper.updatedDate)) 
                return 1;
        	return -1;        
    	}
    }
}