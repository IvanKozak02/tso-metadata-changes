@IsTest
public with sharing class FormGenerationTest {
    @IsTest
    private static void generatePerformForm () {
        FormGenerationFactory factory = new FormGenerationFactory();

        PerformFormGeneration formGeneration = (PerformFormGeneration)factory.getFormGeneration('perform');

        NPERFORM__PDF_Layout__c newLayout = new NPERFORM__Pdf_Layout__c(NPERFORM__Name__c = 'test name', NPERFORM__Version__c = '0');
        insert newLayout;

        Contact contact = new Contact(FirstName = 'First', LastName = 'Last', Title = 'Test');
        insert contact;

        Id attachId = (Id) formGeneration.call('createFile', new Map<String, Object> {
            'sourceId' => contact.Id,
            'layoutId' => newLayout.Id,
            'parentId' => contact.Id,
            'sourceObjectType' => 'Contact'
        });  
        
        System.assertEquals(true, String.valueOf(attachId).startsWith('00P'));
    }
}