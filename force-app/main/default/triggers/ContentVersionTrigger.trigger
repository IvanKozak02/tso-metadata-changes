trigger ContentVersionTrigger on ContentVersion(after insert) {
	NOVU__Trigger__c triggerSetting = NOVU__Trigger__c.getInstance();

	if (triggerSetting != null && triggerSetting.NOVU__Prevent_Running__c != true) {
		if (Trigger.isAfter && Trigger.isInsert) {
			ContentVersionTriggerHelper.onAfterInsert(Trigger.new);
		}
	}
}