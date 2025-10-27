public with sharing class ContentVersionTriggerHelper {
	public static void onAfterInsert(List<ContentVersion> newContentVersions) {
		if (NOVU.TriggerUtils.isTriggerEnabled('createDocGenFromContentVersion')) {
			createDocGenFromContentVersion(newContentVersions);
		}
	}
	
	private static void createDocGenFromContentVersion(List<ContentVersion> newContentVersions){
		List<DocGen_Filing_control__c> docGenList = new List<DocGen_Filing_control__c>();
		for (ContentVersion newContentVersion : newContentVersions) {
			docGenList.add(
				new DocGen_Filing_control__c(
					ContentDocument__c = newContentVersion.ContentDocumentId,
					ContentVersion__c = newContentVersion.Id
				)
			);
		}
		
		insert docGenList;
	}
}