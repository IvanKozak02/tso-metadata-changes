@isTest
public with sharing class GeneralAccountStatementTest {
        @isTest
        public static void accountStatementTest() {
        // Creating a sample record of NIBA__Posting_Group__c
        NIBA__Posting_Group__c postingGroup = new NIBA__Posting_Group__c(Name = 'Test Group', Sent_via_Batch_Date__c = null);
        insert postingGroup;
        
        // make sure the record was created with the field Sent_via_Batch_Date__c field as NULL
        NIBA__Posting_Group__c pgInserted = [SELECT Id, Sent_via_Batch_Date__c FROM NIBA__Posting_Group__c WHERE Id = :postingGroup.Id LIMIT 1];
        System.assertEquals(null, pgInserted.Sent_via_Batch_Date__c);

        // This test runs a scheduled job at midnight Sept. 3rd. 2025 (future date)
        String CRON_EXP = '0 0 0 3 9 ? 2025';
        // Schedule the test job
        String jobId = System.schedule('GeneralAccountStatement', CRON_EXP, new GeneralAccountStatement());
        // Get the information from the CronTrigger API object 
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId]; 
        // Verify the expressions are the same 
        System.assertEquals(CRON_EXP, ct.CronExpression); 
        // Verify the job has not run 
        System.assertEquals(0, ct.TimesTriggered); 
        // Verify the next time the job will run 
        System.assertEquals('2025-09-03 00:00:00', String.valueOf(ct.NextFireTime));   

        // Run the scheduled job immediately
        Test.startTest();
        NBU.FormGeneratorBatch batchInstance = new NBU.FormGeneratorBatch();
        batchInstance.formGenerationName = 'GeneralAccountStatement';
        Database.executeBatch(batchInstance);
        Test.stopTest();

        // Make sure the field Sent_via_Batch_Date__c field is updated to today's date for the record
        NIBA__Posting_Group__c pgUpdated = [SELECT Id, Sent_via_Batch_Date__c FROM NIBA__Posting_Group__c WHERE Id = :postingGroup.Id LIMIT 1];
        System.assertNotEquals(null, pgUpdated.Sent_via_Batch_Date__c);
        System.assertEquals(Date.today(), pgUpdated.Sent_via_Batch_Date__c.date());
    }
}