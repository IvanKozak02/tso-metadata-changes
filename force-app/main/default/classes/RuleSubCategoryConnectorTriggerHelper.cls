public with sharing class RuleSubCategoryConnectorTriggerHelper {
	
	public static void onBeforeInsert(List<Novidea_HPC__Rule_Sub_Category_Connector__c> newRuleConnectors) {
		populateTaxBaseFromUwrIncomeAndReceipts(newRuleConnectors);
	}


	private static void populateTaxBaseFromUwrIncomeAndReceipts(List<Novidea_HPC__Rule_Sub_Category_Connector__c> newRuleConnectors){
		Map<Id, List<Novidea_HPC__Rule_Sub_Category_Connector__c>> incomeIdToRuleConnectorMap = 
			new Map<Id, List<Novidea_HPC__Rule_Sub_Category_Connector__c>>();
		Map<Id, List<Novidea_HPC__Rule_Sub_Category_Connector__c>> receiptIdToRuleConnectorMap = 
			new Map<Id, List<Novidea_HPC__Rule_Sub_Category_Connector__c>>();
		for (Novidea_HPC__Rule_Sub_Category_Connector__c newRuleConnector : newRuleConnectors) {
			if(newRuleConnector.Novidea_HPC__Income__c != null){
				addRuleConnectorToMap(newRuleConnector, incomeIdToRuleConnectorMap,'Novidea_HPC__Income__c');
			} else if(newRuleConnector.HPC_Collection__Receipt__c != null){
				addRuleConnectorToMap(newRuleConnector, receiptIdToRuleConnectorMap,'HPC_Collection__Receipt__c');
			}
		}

		if (!incomeIdToRuleConnectorMap.isEmpty()){
			if (NOVU.TriggerUtils.isTriggerEnabled('checkFLSAccess')) {
				NOVU.SecurityUtils.checkObjects(
					new List<String>{ 'Novidea_HPC__Income__c'},
					NOVU.SecurityUtils.CRUD.READ
				);
				NOVU.SecurityUtils.checkFields(
					'Novidea_HPC__Income__c',
					new Set<String>{ 'Novidea_HPC__Premium__c'},
					NOVU.SecurityUtils.FLS.ACCESS
				);
			}
			List<Novidea_HPC__Income__c> uwrTxnList = [
				SELECT Novidea_HPC__Premium__c
				FROM Novidea_HPC__Income__c
				WHERE Novidea_HPC__Client_Income__c != NULL
				AND Novidea_HPC__Premium__c != NULL
				AND Id IN :incomeIdToRuleConnectorMap.keySet()
			];

			if(uwrTxnList.isEmpty()) return;
			
			for (Novidea_HPC__Income__c uwrTxn : uwrTxnList) {
				processRuleConnectorsToUpdate(incomeIdToRuleConnectorMap, uwrTxn, 'Novidea_HPC__Premium__c');
			}
		}

		if (!receiptIdToRuleConnectorMap.isEmpty()){
			if (NOVU.TriggerUtils.isTriggerEnabled('checkFLSAccess')) {
				NOVU.SecurityUtils.checkObjects(
					new List<String>{ 'HPC_Collection__Receipt__c'},
					NOVU.SecurityUtils.CRUD.READ
				);
				NOVU.SecurityUtils.checkFields(
					'HPC_Collection__Receipt__c',
					new Set<String>{ 'HPC_Collection__Net_Premium__c'},
					NOVU.SecurityUtils.FLS.ACCESS
				);
			}
			List<HPC_Collection__Receipt__c> uwrReceiptList = [
				SELECT HPC_Collection__Net_Premium__c
				FROM HPC_Collection__Receipt__c
				WHERE HPC_Collection__Client_Receipt__c != NULL
				AND HPC_Collection__Net_Premium__c != NULL
				AND Id IN :receiptIdToRuleConnectorMap.keySet()
			];
			
			for (HPC_Collection__Receipt__c uwrReceipt : uwrReceiptList) {
				processRuleConnectorsToUpdate(receiptIdToRuleConnectorMap, uwrReceipt, 'HPC_Collection__Net_Premium__c');
			}
		}
	}

	private static void addRuleConnectorToMap(Novidea_HPC__Rule_Sub_Category_Connector__c newRuleConnector, 
		Map<Id,List<Novidea_HPC__Rule_Sub_Category_Connector__c>> parentIdToRelatedConnectorsMap, String parentFieldApi){
		Id parentId = (Id)newRuleConnector.get(parentFieldApi);
		if(!parentIdToRelatedConnectorsMap.containsKey(parentId)){
			parentIdToRelatedConnectorsMap.put(parentId, new List<Novidea_HPC__Rule_Sub_Category_Connector__c>{});
		}
		List<Novidea_HPC__Rule_Sub_Category_Connector__c> newRuleConnectorList = parentIdToRelatedConnectorsMap.get(parentId);
		newRuleConnectorList.add(newRuleConnector);
		parentIdToRelatedConnectorsMap.put(parentId, newRuleConnectorList);
	}

	private static void processRuleConnectorsToUpdate(Map<Id,List<Novidea_HPC__Rule_Sub_Category_Connector__c>> parentIdToRelatedConnectorsMap, 
		SObject parentSObject, String parentFieldApi){
		List<Novidea_HPC__Rule_Sub_Category_Connector__c> ruleConnectorToUpdateList = parentIdToRelatedConnectorsMap.get(parentSObject.Id);
		for (Novidea_HPC__Rule_Sub_Category_Connector__c ruleConnectorToUpdate : ruleConnectorToUpdateList) {
			ruleConnectorToUpdate.Novidea_HPC__Tax_Base__c = (Decimal)parentSObject.get(parentFieldApi);
			ruleConnectorToUpdate.Novidea_HPC__Validation_Control__c = !ruleConnectorToUpdate.Novidea_HPC__Validation_Control__c;
		}
	}
}