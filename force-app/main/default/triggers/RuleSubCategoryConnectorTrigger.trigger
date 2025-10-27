trigger RuleSubCategoryConnectorTrigger on Novidea_HPC__Rule_Sub_Category_Connector__c (before insert) {
	Novidea_HPC__Trigger__c triggerSetting  = Novidea_HPC__Trigger__c.getInstance();
	if (triggerSetting.Novidea_HPC__Prevent_Running__c) return;
	if(Trigger.isInsert && Trigger.isBefore){
		RuleSubCategoryConnectorTriggerHelper.onBeforeInsert(Trigger.new);
	}
}