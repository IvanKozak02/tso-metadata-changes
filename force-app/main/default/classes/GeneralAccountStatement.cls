public with sharing class GeneralAccountStatement implements System.Schedulable {
    NBU.FormGeneratorBatch batchInstance;

    public GeneralAccountStatement() {
        batchInstance = new NBU.FormGeneratorBatch();
        batchInstance.formGenerationName = 'GeneralAccountStatement';
    }

    public void execute(SchedulableContext context) {

        Database.executeBatch(batchInstance, 1);
                updatePostingGroupField();

    }

    private void updatePostingGroupField() {
        List<NIBA__Posting_Group__c> postingGroups = [SELECT Id, Sent_via_Batch_Date__c FROM NIBA__Posting_Group__c WHERE Sent_via_Batch_Date__c = NULL];
        
        for (NIBA__Posting_Group__c pg : postingGroups) {
            pg.Sent_via_Batch_Date__c = Datetime.now();
        }

        if (!postingGroups.isEmpty()) {
            update postingGroups;
        }
    }
}