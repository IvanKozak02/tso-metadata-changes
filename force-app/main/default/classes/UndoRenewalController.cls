public with sharing class UndoRenewalController {
	@AuraEnabled
	public static Boolean buttonvisibility(String policyHeaderId) {
		Boolean visibility = false;
		List<Novidea_HPC__Application__c> quotationList = [
			SELECT Id
			FROM Novidea_HPC__Application__c
			WHERE Novidea_HPC__Previous_Policy_Header__c = :policyHeaderId AND Novidea_HPC__Status__c = :'New'
		];
		List<Novidea_HPC__Policy__c> policyList = [
			SELECT Id
			FROM Novidea_HPC__Policy__c
			WHERE
				Novidea_HPC__Policy_Header__r.Novidea_HPC__Previous_Policy_Header__c = :policyHeaderId
				AND (Novidea_HPC__Status__c = :'Quote'
				OR Novidea_HPC__Status__c = :'New')
				AND Novidea_HPC__Application__c = :null
		];
		if (quotationList.size() > 0 || policyList.size() > 0) {
			visibility = true;
		} else {
			visibility = false;
		}
		return visibility;
	}
}