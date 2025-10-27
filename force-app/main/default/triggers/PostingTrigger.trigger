trigger PostingTrigger on NIBA__Posting__c (before insert) {
    Novidea_HPC__Trigger__c triggerSetting = Novidea_HPC__Trigger__c.getInstance();
    if (triggerSetting != null && triggerSetting.Novidea_HPC__Prevent_Running__c) {
        return;
    }
    if (Trigger.isBefore && Trigger.isInsert) {
        PostingTriggerHelper.onBeforeInsert(Trigger.new);
    }
}