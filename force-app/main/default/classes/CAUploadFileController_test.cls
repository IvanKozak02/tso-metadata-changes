/************************************************************************************************************************************************
CA UploadFileControllertest
*************************************************************************************************************************************************
* @description test class 
Author:        Jyothi Obillaneni 
ApexClass:     CAUploadFileController
************************************************************************************************************************************************/

@istest
public class CAUploadFileController_test {
    static testMethod void mandatoryColumnstest()
    {
        NIBA__General_Settings__c ibaSettings = new NIBA__General_Settings__c(NIBA__Stop_Validation_Rules__c = true);
        Database.insert(ibaSettings);
        Novidea_TMF__Time_Measurement_Settings__c tmfSettings = new Novidea_TMF__Time_Measurement_Settings__c(
            Name = 'Default',
            Novidea_TMF__Stop_Triggers__c = true,
            Novidea_TMF__Timing_Account_Field_Name__c = 'Test',
            Novidea_TMF__DefaultServiceTaskName__c = 'Test',
            Novidea_TMF__limit_rows__c = '10'
        );
        Database.insert(tmfSettings);
        list<Account> accDetail=CATestDataFactory.createAccount();
        list<CA_Screening_on_Individual__c> individualDetail=CATestDataFactory.createIndividualRecord(1);
        test.starttest();
        List<String> mandatoryColumns = new List<String> {'Name', 'Type'};
            String testData = '[{\"Name\":\"Testdata_a\",\"Type\":\"Person\",\"Role\":\"Manager\",\"Nationality\":\"US\"},' + 
            '{\"Name\":\"Testdata_a\",\"Type\":\"Person\",\"Role\":\"Manager\",\"Nationality\":\"US\"}]';
        Boolean result = CAUploadFileController.isMandatoryColumnsEmpty(TestData, mandatoryColumns,accDetail[0].id);
        test.stoptest();
        System.assertEquals(false, result, 'There is a blank mandatory column');
    }
    static testMethod void checkRecordssizetest()
    {
        Test.startTest();
        List<String> labels = new List<String> {'Name', 'Type', 'Role', 'Nationality'};
            String testData = '[{\"Name__c\":\"Testdata_a\",\"Type__c\":\"Person\",\"Role__c\":\"Manager\",\"Nationality__c\":\"US\"},' +
            '{\"Name__c\":\"Testdata_a\",\"Type__c\":\"Person\",\"Role__c\":\"Manager\",\"Nationality__c\":\"US\"}]';
        Integer rowNumber = CAUploadFileController.checkValidNumberOfRecords(TestData);
        Test.stopTest();
        System.assertEquals(2, rowNumber, 'the excpected number of rows is 2');
    }
    static testMethod void convertLabelToApiNametest()
    {
        Test.startTest();
        List<String> labels = new List<String> {'Name', 'Type', 'Role', 'Nationality'};
            String testData = 'Name:Testdata_a, Type:Person, Role:Manager, Nationality:US';
        String expectedValue = 'Name__c:Testdata_a, Type__c:Person, Role__c:Manager, Nationality__c:US';
        
        TestData = CAUploadFileController.convertLabelToApiName(TestData, labels);
        Test.stopTest();
        System.assertEquals(expectedValue, TestData, 'failed to convert label to api name');
    }
    static testMethod void createEntitiesFromFiletest()
    { 
        Test.startTest();
        NIBA__General_Settings__c ibaSettings = new NIBA__General_Settings__c(NIBA__Stop_Validation_Rules__c = true);
        Database.insert(ibaSettings);
        Novidea_TMF__Time_Measurement_Settings__c tmfSettings = new Novidea_TMF__Time_Measurement_Settings__c(
            Name = 'Default',
            Novidea_TMF__Stop_Triggers__c = true,
            Novidea_TMF__Timing_Account_Field_Name__c = 'Test',
            Novidea_TMF__DefaultServiceTaskName__c = 'Test',
            Novidea_TMF__limit_rows__c = '10'
        );
        Database.insert(tmfSettings);
        list<Account> accDetail=CATestDataFactory.createAccount();
        Id recordId = accDetail[0].Id;
        String testData = '[{\"Type__c\":\"Person\",\"Role__c\":\"Manager\",\"Nationality__c\":\"US\"}]';
        String result = CAUploadFileController.createAddtionalEntitiesFromFile(TestData, recordId);
        Test.stopTest();
        System.assertEquals('Script-thrown exception',result);
    }
}