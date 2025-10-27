/*Class Name   : MoodyCalloutQueueable
* Description  : This queueable class invoke Outbound REST API framework 
* Reference    : TSO - 2837
* Created Date : 1th Oct,2025
* Author       : Ivan Kozak
***************************************************************/

public with sharing class SanctionedCalloutQueueable implements Queueable, Database.AllowsCallouts {
    
    private List<Id> accIds;
    private Map<Id,Id> accIdToUserIdMap;

    public SanctionedCalloutQueueable(Map<Id,Id> accIdToUserIdMap){
        this.accIdToUserIdMap = accIdToUserIdMap;
        this.accIds = new List<Id>(accIdToUserIdMap.keySet());
    }

    public void execute(QueueableContext context){
        try {
            
            List<SanctionOutboundServiceResponse> lstoutboundRes = new List<SanctionOutboundServiceResponse>();
            // List<Account> accsToCheckSanctionStatus = new List<Account>();
            
            Map<Id,Account> mapAccs;
            
            List<String> listMdtLabels = new List<String>{ SanctionConstants.SANCTION_SCREENING_POST };
            
            Map<String, Integration_Configuration__mdt> mapIntConfig = new Map<String,Integration_Configuration__mdt>();
           
            List<Integration_Configuration__mdt> lsthttpMdtConfig = [SELECT Id, MasterLabel, Http_Method__c, Endpoint__c, Sanction_Request_Query__c
                                                                     FROM Integration_Configuration__mdt WHERE DeveloperName IN: listMdtLabels];  
            if(!lsthttpMdtConfig.isEmpty()){
                for(Integration_Configuration__mdt configMdt :lsthttpMdtConfig){
                    mapIntConfig.put(configMdt.MasterLabel,configMdt);
                }
            }
            
            if(mapIntConfig != null && !mapIntConfig.isEmpty()){

                if(Test.isRunningTest() && mapIntConfig.containsKey(SanctionConstants.SANCTION_SCREENING_POST)){
                    mapIntConfig.get(SanctionConstants.SANCTION_SCREENING_POST).Sanction_Request_Query__c = 'SELECT Id, Name, TSO_Firm_or_Individual__c, TSO_Date_of_Birth__c, TSO_Full_Legal_Name__c, BillingCountry, BillingPostalCode, BillingState, BillingCity, BillingStreet FROM Account';
                    mapIntConfig.get(SanctionConstants.SANCTION_SCREENING_POST).Http_Method__c = 'POST';
                    mapIntConfig.get(SanctionConstants.SANCTION_SCREENING_POST).MasterLabel = 'SancionScreening_POST';
                    mapIntConfig.get(SanctionConstants.SANCTION_SCREENING_POST).Endpoint__c = 'https://test.com';
                }

                if(mapIntConfig.containsKey(SanctionConstants.SANCTION_SCREENING_POST)){
                    
                    String accQuery = mapIntConfig.get(SanctionConstants.SANCTION_SCREENING_POST).Sanction_Request_Query__c + ' WHERE Id IN: accIds WITH SECURITY_ENFORCED';
                    
                    List<Account> accountsToCheckSanctionStatus = Database.query(accQuery);
                    mapAccs = new Map<Id,Account>(accountsToCheckSanctionStatus);
                    
                }

                System.debug('Custom Metadata Integration Configuration => ' + mapIntConfig.get(SanctionConstants.SANCTION_SCREENING_POST));
                for (Id accId : accIds) {
                    
                    SanctionedOutboundUtility utility = new SanctionedOutboundUtility();
                    SanctionOutboundServiceResponse outboundRes = new SanctionOutboundServiceResponse();

                    if(mapAccs != null && !mapAccs.isEmpty()){
                        
                        if(mapAccs.get(accId).TSO_Firm_or_Individual__c == SanctionConstants.ACCOUNT_FIRM){
                            System.debug('Execute Sanction Check Request => FIRM');
                            
                            outboundRes = utility.buildSanctionScreeningFirmRequest(accId, mapAccs, mapIntConfig.get(SanctionConstants.SANCTION_SCREENING_POST));
                            
                            System.debug('outboundRes => ' + outboundRes.response.getBody());
                        }
                        
                        
                        if(mapAccs.get(accId).TSO_Firm_or_Individual__c == SanctionConstants.ACCOUNT_INDIVIDUAL){
                            System.debug('Execute Sanction Check Request => INDIVIDUAL');

                            outboundRes = utility.buildSanctionScreeningIndividualRequest(accId, mapAccs, mapIntConfig.get(SanctionConstants.SANCTION_SCREENING_POST));
                        }

                        // Integer responseStatusCode = outboundRes.response.getStatusCode();

                        // if(outboundRes != null && outboundRes.response != null && (responseStatusCode == SanctionConstants.STATUS_ACCEPTED || responseStatusCode == SanctionConstants.STATUS_OK) 
                        //    && accIdToUserIdMap.containsKey(accId)){
                        //     // TODO Implement actions when Sanction Check Request is Successful 
                        // }
                        // else if(outboundRes != null && outboundRes.response != null && (responseStatusCode != SanctionConstants.STATUS_ACCEPTED || responseStatusCode != SanctionConstants.STATUS_OK) 
                        //         && accIdToUserIdMap.containsKey(accId)){                                                            
                        //     // TODO Implement actions when Sanction Check Request Failed
                        // }
                    }
                }

                // log new Sanction_History_Check__c record

                // if(lstoutboundRes != null && !lstoutboundRes.isEmpty()){
                    
                //     List<Sanction_Check_History__c> lstlogs = new List<List<Sanction_Check_History__c>>();
                //     List<Sanction_Check_History__c> insertLogs = new List<Sanction_Check_History__c>();
                    
                //     for(SanctionOutboundServiceResponse res: lstoutboundRes){
                //         lstlogs.add(res.sanctionHistoryCheckLogs);
                //     }
                    
                //     if(lstlogs!=null && !lstlogs.isEmpty()){
                //         for(List<Sanction_Check_History__c> innerlst : lstlogs){
                //             insertLogs.addAll(innerlst);
                //         }
                        
                //         if(insertLogs != null && !insertLogs.isEmpty() && Schema.SObjectType.Sanction_Check_History__c.isCreateable()){
                //             insert insertLogs;
                //         } 
                //     }
                // }

                // log new Sanction_History_Check__c record

            }
        } catch (Exception e) {
            System.debug('Exception Queueable ' + ' ' + e.getLineNumber() + ' errmessage' + e.getMessage() + ' trace ' + e.getStackTraceString());
        }
    }
}