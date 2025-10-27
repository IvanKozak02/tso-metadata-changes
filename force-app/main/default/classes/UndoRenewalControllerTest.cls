@isTest
public class UndoRenewalControllerTest {
    
    @TestSetup
    static void makeData(){
        Novidea_HPC__General_Switches__c gs = new Novidea_HPC__General_Switches__c(Name = 'Default');
        Map<String,Id> accRtIds = NOVU.RecordTypeUtils.getIdsByDevNameAndFullSObjType(new List<String>{'Legal_Entity', 'Business', 'ReInsurer', 'Business', 'Accounting', 'Carrier'}, 'Account');
        Map<String,Id> incomeRtIds = NOVU.RecordTypeUtils.getIdsByDevNameAndFullSObjType(new List<String>{'Regular', 'MTA', 'uwr_mta', 'uwr_regular'}, 'Novidea_HPC__Income__c');
        Id policyrecordtype = Schema.SObjectType.Novidea_HPC__Policy__c.getRecordTypeInfosByName().get('Policy').getRecordTypeId();
        Database.insert(gs);
        
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator'];
        User u = new User(
            Alias = 'standt',
            Email = 'standarduser@testorg.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Testing',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'standarduser000@testorg.com',
            Operating_Entity_A__c = 'A'
        );
        Database.insert(u);
        System.runAs(u) {
            Novidea_HPC__Product__c prod = new Novidea_HPC__Product__c(Name = 'test');
            Database.insert(prod);
            
            Novidea_HPC__Product_Category__c pcat = new Novidea_HPC__Product_Category__c(Novidea_HPC__Description__c='Test');
            insert pcat;
            
            Novidea_HPC__Product_Def__c pDef = new Novidea_HPC__Product_Def__c(Novidea_HPC__Category__c=  pcat.id, name = 'Marine');
            insert pDef;
            Database.insert(
                new Novidea_HPC__General_Switches__c(
                    Name = 'Default',
                    Novidea_HPC__Risk_Sequential_Number_Field__c = 'Novidea_HPC__Endorsement_Number__c',
                    Novidea_HPC__No_default_income_creation_Policy_RT_csv__c = 'Multi_Section,Section,Binder_Multi_Section,Binder_Section,Declaration_Multi_Section,Declaration_Section',
                    Novidea_HPC__Income_Premium_Field__c = 'Novidea_HPC__Premium__c',
                    Novidea_HPC__RFP_Account_Record_Types_CSV__c = 'Carrier',
                    Novidea_HPC__Income_Payment_Schedule_Field_Api__c = 'Novidea_HPC__Closing_Doc_Type__c',
                    Novidea_HPC__Income_Is_Approved_Field__c = 'HPC_Collection__Is_Approved__c',
                    Novidea_HPC__Third_Party_Main_Income_Field_Api__c = 'Novidea_HPC__Main_Income__c',
                    Novidea_HPC__Multi_Section_Product_Definition_Id__c = pDef.Id
                )
            );
            NOVU__Settings__c novuSetting = new NOVU__Settings__c();
            Database.insert(novuSetting);
            Database.insert(new NBU__Settings__c(NBU__Base_Currency__c = 'EUR'));
            Novidea_HPC__Trigger__c triggerSetting = new Novidea_HPC__Trigger__c();
            triggerSetting.Novidea_HPC__Stop_Validation_Rule__c = true;
            insert triggerSetting;
            Account testAccountClient = new Account(
                Name = 'Client Account for Invoice2',
                Novidea_HPC__Status__c = 'Active',
                RecordTypeId = accRtIds.get('Business'),
                Novidea_HPC__Business_Effective_Date__c = system.today(),
                Novidea_HPC__Agreed_Date__c = system.today(), 
                ShippingCountry = 'United Kingdom',
                Operating_Entity_A__c = 'A');
            
            Account testAccountCarrier = new Account(
                Name = 'Carrier Invoice1',
                RecordTypeId = accRtIds.get('Carrier'),
                Novidea_HPC__Status__c = 'Approved',
                //NIBA__Re_Insurer_type__c = '(Re)Insurer',
                Novidea_HPC__Business_Effective_Date__c = system.today(),
                Novidea_HPC__Agreed_Date__c = system.today(), 
                ShippingCountry = 'Singapore',
                Operating_Entity_A__c = 'A');
            
            Database.insert(new List<Account>{testAccountClient, testAccountCarrier});
            Novidea_HPC__Policy_Header__c pHeader = new Novidea_HPC__Policy_Header__c(Name='Test');
            insert pHeader;
            Novidea_HPC__Policy__c policy = new Novidea_HPC__Policy__c(
                Novidea_HPC__Apportionment__c = 100, 
                Novidea_HPC__Division_Code__c = 'MA', 
                Novidea_HPC__Product__c = prod.Id, 
                Novidea_HPC__Product_Definition__c = pDef.Id, 
                Novidea_HPC__Carrier__c = testAccountCarrier.Id, 
                //Novidea_HPC__Client__c = testAccountClient.Id,
                recordtypeId = policyrecordtype,
                Novidea_HPC__Policy_Header__c = pHeader.Id,
                Novidea_HPC__Status__c ='New',
                Novidea_HPC__Effective_Date__c= system.today());
            
            Database.insert(policy);
        }
        
    }
    @isTest
    public static void testUndoRenewalController() {
        
        Novidea_HPC__Policy_Header__c policyHeader = [Select Id, Name, Novidea_HPC__Previous_Policy_Header__c from Novidea_HPC__Policy_Header__c limit 1];
        Novidea_HPC__Application__c app = new Novidea_HPC__Application__c();
        app.Novidea_HPC__Previous_Policy_Header__c = policyHeader.Id;
        app.Novidea_HPC__Status__c ='New';
        insert app;
        Novidea_HPC__Policy__c policy = [Select Id, Name from Novidea_HPC__Policy__c where Novidea_HPC__Policy_Header__c =:policyHeader.Id limit 1];
        Test.startTest();
        Boolean btnvisibility = UndoRenewalController.buttonvisibility(policyHeader.Id);
        Test.stopTest();
        System.assertEquals(true, btnvisibility);
        
    }
    
}