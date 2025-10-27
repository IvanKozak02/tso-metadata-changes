@isTest
public class LocalMessageDBLogTest {
    @isTest static void testWriteToDebugLog() {
        // Prepare test data
        List<String> messages = new List<String>{'Test message 1', 'Test message 2'};

        // Call the method to test
        Test.startTest();
        LocalMessageDBLog.writeToDebugLog(messages);
        Test.stopTest();

        // Since System.debug doesn't have a return type, we can't assert the output.
        // The test is mainly to ensure the code coverage and that the method doesn't throw any exceptions.
    }
}