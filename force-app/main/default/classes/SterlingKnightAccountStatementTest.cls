@isTest
public with sharing class SterlingKnightAccountStatementTest {
    @isTest
    public static void accountStatementTest(){
        // This test runs a scheduled job at midnight Sept. 3rd. 2025 //future date
        String CRON_EXP = '0 0 0 3 9 ? 2025';
        // Schedule the test job
        String jobId = System.schedule('SterlingKnightAccountStatement', CRON_EXP, new SterlingKnightAccountStatement());
        // Get the information from the CronTrigger API object 
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId]; 
        // Verify the expressions are the same System.assertEquals(CRON_EXP, ct.CronExpression); 
        // Verify the job has not run 
        System.assertEquals(0, ct.TimesTriggered); 
        // Verify the next time the job will run 
        System.assertEquals('2025-09-03 00:00:00', String.valueOf(ct.NextFireTime));   
    }
}