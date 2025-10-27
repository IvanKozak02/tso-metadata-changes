/*Class Name   : SanctionOutboundUtility
* Description  : Utility class to set request JSON, generate token and invoke Outbound REST API framework 
* Reference    : TSO-2837
* Created Date : 1th Oct,2025
* Author       : Ivan Kozak
***************************************************************/

public with sharing class SanctionedOutboundUtility {
    
    /** Description : Set JSON body for Sanction Screening (Firm)
	** return type : SanctionOutboundServiceResponse
	**/
    public SanctionOutboundServiceResponse buildSanctionScreeningFirmRequest(String accId, Map<Id,Account> mapAccs, Integration_Configuration__mdt httpMdtConfig){
      	
        System.debug('TSO => '+ accId);	

        // Root wrapper
        SanctionScreeningCompanyRequest requestWrapper = new SanctionScreeningCompanyRequest();
        requestWrapper.gridInquiries = new List<SanctionScreeningCompanyRequest.GridInquiry>();

        // Single inquiry
        SanctionScreeningCompanyRequest.GridInquiry inquiry = new SanctionScreeningCompanyRequest.GridInquiry();
        inquiry.portfolioMonitoring = 'false';
        inquiry.portfolioMonitoringActionIfDuplicate = 'REPLACE';
        inquiry.searchActionIfDuplicate = 'SEARCH';
        inquiry.loadOnly = 'false';
        inquiry.globalSearch = 'false';
        inquiry.reporting = 'TrackingGroup-' + accId;
        inquiry.tracking = 'Unique-' + accId;

        // OrgPartyInfo
        SanctionScreeningCompanyRequest.GridOrgPartyInfo partyInfo = new SanctionScreeningCompanyRequest.GridOrgPartyInfo();
        partyInfo.gridOrgData = new SanctionScreeningCompanyRequest.GridOrgData();

        // OrgName
        partyInfo.gridOrgData.orgName = new SanctionScreeningCompanyRequest.OrgName();
        partyInfo.gridOrgData.orgName.name = 'Moody' + '\'' + 's';

        // Address
        SanctionScreeningCompanyRequest.Address addr = new SanctionScreeningCompanyRequest.Address();
        addr.addr1 = mapAccs.get(accId).BillingStreet != null ? mapAccs.get(accId).BillingStreet : '';
        addr.city = mapAccs.get(accId).BillingCity != null ? mapAccs.get(accId).BillingCity : '';
        addr.stateProv = mapAccs.get(accId).BillingState != null ? mapAccs.get(accId).BillingState : '';
        addr.postalCode = mapAccs.get(accId).BillingPostalCode != null ? mapAccs.get(accId).BillingPostalCode : '';
        addr.countryCode = new SanctionScreeningCompanyRequest.CountryCode();
        
        // TODO figure out how to handle country code - NEED TO ENABLE FEATURE

        // addr.countryCode.countryCodeValue = !String.isBlank(mapAccs.get(accId).BillingCountryCode)
        //     ? mapAccs.get(accId).BillingCountryCode
        //     : 'GB';

        addr.countryCode.countryCodeValue = 'US';

        // TODO figure out how to handle country code - NEED TO ENABLE FEATURE

        partyInfo.gridOrgData.gridContact = new SanctionScreeningCompanyRequest.GridContact();
        partyInfo.gridOrgData.gridContact.addresses = new List<SanctionScreeningCompanyRequest.Address>{ addr };


        // Attach
        inquiry.gridOrgPartyInfo = partyInfo;
        requestWrapper.gridInquiries.add(inquiry);

        String jsonBody = JSON.serialize(requestWrapper);
        System.debug('Firm Screening Request Body JSON => ' + jsonBody);

  
        SanctionOutboundServiceResponse outboundRes;	 

        if(String.isNotBlank(jsonBody)){
            outboundRes = invokeSanctionScreeningOutbound(httpMdtConfig,jsonBody);
        }     
        return outboundRes;     
    }

    /** Description : Set JSON body for Sanction Screening (Individual)
	** return type : SanctionOutboundServiceResponse
	**/
    public SanctionOutboundServiceResponse buildSanctionScreeningIndividualRequest(String accId, Map<Id,Account> mapAccs, Integration_Configuration__mdt httpMdtConfig){
        
        SanctionScreeningIndividualRequest requestWrapper = new SanctionScreeningIndividualRequest();
        
        requestWrapper.gridInquiries = new List<SanctionScreeningIndividualRequest.GridInquiry>();

        SanctionScreeningIndividualRequest.GridInquiry inquiry = new SanctionScreeningIndividualRequest.GridInquiry();
        inquiry.portfolioMonitoring = 'false';
        inquiry.portfolioMonitoringActionIfDuplicate = 'REPLACE';
        inquiry.searchActionIfDuplicate = 'SEARCH';
        inquiry.globalsearch = 'false';
        
        inquiry.reporting = 'TrackingGroup-' + accId;
        inquiry.tracking = 'Unique-' + accId;
        inquiry.note = 'Sanction Check';

        // Person Party Info
        SanctionScreeningIndividualRequest.GridPersonPartyInfo partyInfo = new SanctionScreeningIndividualRequest.GridPersonPartyInfo();
        partyInfo.birthDt = mapAccs.get(accId).TSO_Date_of_Birth__c != null
            ? String.valueOf(mapAccs.get(accId).TSO_Date_of_Birth__c)
            : '';
        partyInfo.sex = '';
        partyInfo.partyContext = new SanctionScreeningIndividualRequest.PartyContext();
        partyInfo.partyContext.note = 'Generated by Salesforce';

        // Person Data
        SanctionScreeningIndividualRequest.GridPersonData personData = new SanctionScreeningIndividualRequest.GridPersonData();
        personData.personName = new SanctionScreeningIndividualRequest.PersonName();
        personData.personName.fullName = mapAccs.get(accId).TSO_Full_Legal_Name__c;     // maybe add some check

        // Address
        SanctionScreeningIndividualRequest.Address addr = new SanctionScreeningIndividualRequest.Address();
        addr.addr1 = mapAccs.get(accId).BillingStreet;
        addr.city = mapAccs.get(accId).BillingCity;
        addr.stateProv = mapAccs.get(accId).BillingState;
        addr.postalCode = mapAccs.get(accId).BillingPostalCode;

        // TODO figure out how to handle country code
        addr.countryCode = new SanctionScreeningIndividualRequest.CountryCode();
        // addr.countryCode.countryCodeValue = mapAccs.get(accId).BillingCountryCode;
        addr.countryCode.countryCodeValue = 'US';

        // TODO figure out how to handle country code


        personData.gridContact = new SanctionScreeningIndividualRequest.GridContact();
        personData.gridContact.addresses = new List<SanctionScreeningIndividualRequest.Address>{ addr };

        partyInfo.gridPersonData = personData;
        inquiry.gridPersonPartyInfo = partyInfo;

        requestWrapper.gridInquiries.add(inquiry);

        String jsonBody = JSON.serialize(requestWrapper, true);
        System.debug('Individual Screening request body JSON => ' + jsonBody);


        // JUST FOR TEST

        Sanction_Check_History__c newSanctionHistoryCheck = new Sanction_Check_History__c();
        newSanctionHistoryCheck.Account_Name__c = accId;
                        
        newSanctionHistoryCheck.TSO_Request_Body__c	= jsonBody;

        insert newSanctionHistoryCheck;

        System.debug('New Sanction History Check Record Was Created => ' + newSanctionHistoryCheck.Id + ' => ' + newSanctionHistoryCheck);

        // JUST FOR TEST


        SanctionOutboundServiceResponse outboundRes;
        if (String.isNotBlank(jsonBody)) {
            outboundRes = invokeSanctionScreeningOutbound(httpMdtConfig, jsonBody);
        }
        return outboundRes;
    }
    
    /** Description : Method to generate token and invoke Outbound REST API
    ** return type : SanctionOutboundServiceResponse **/
    public SanctionOutboundServiceResponse invokeSanctionScreeningOutbound(Integration_Configuration__mdt httpMdtConfig, String jsonBody){
        
        // to store response of callout to Exiger
        SanctionOutboundServiceResponse serviceResponse  = new SanctionOutboundServiceResponse();
        
        String accessToken;
        if(Test.isRunningTest()){
            accessToken = 'test';
        }
        
        IntFramewk_OutboundInt outBoundRESTAPI = new IntFramewk_OutboundInt();
        
        String outboundRequest = String.valueOf(outBoundRESTAPI.sendRequest(httpMdtConfig, jsonBody, null));
        
        System.debug('Screening POST request => ' + outboundRequest);
        
        serviceResponse = outBoundRESTAPI.execute();
     
        return serviceResponse;
    }
}