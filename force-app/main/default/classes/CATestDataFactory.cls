/************************************************************************************************************************************************
CA TestdataFactory
*************************************************************************************************************************************************
* @description testdata setup for CA test classes
Author:        Jyothi Obillaneni 
************************************************************************************************************************************************/

public with sharing class CATestDataFactory {
    public static UserRole role;
    public static User userDetails;
    public static Account accRecord;
    public static List<Account> accountList;
    public static List<Novidea_HPC__General_Switches__c> generalList;
    public static List<UserRole> roleList;
    public static List<User> userList;
    public static List<CA_Screening_on_Account__c> screeningList;
    public static List<Group> groupList;
    /************************************************************************************************************************************************
* @description create the custom settings data
* @return the custom settings record data
************************************************************************************************************************************************/
    public static list<Novidea_HPC__General_Switches__c> createGeneralSwitches()
    {
        generalList=new list<Novidea_HPC__General_Switches__c>();
        Novidea_HPC__General_Switches__c switches=new Novidea_HPC__General_Switches__c();
        switches.Name='Default';
        switches.Novidea_HPC__Allow_Multiple_Lead_Convert__c=false;
        switches.Novidea_HPC__Auto_Refresh_In_Application__c=false;
        switches.Novidea_HPC__Autocomplete_Search_By_Field__c=false;
        switches.Novidea_HPC__Automatic_Lead_Conversion_To_Application__c=false;
        switches.Novidea_HPC__Avoid_Force_Create_Contact_Lead_Convert__c=true;
        switches.Novidea_HPC__ChangeLeadAccountOnConvert__c=true;
        switches.Novidea_HPC__ChangeLeadContactOnConvert__c=true;
        generalList.add(switches);
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, generalList);
        if (generalList.size() > 0) {
            insert securityDecision.getRecords();
        }
        return generalList;
    }
     /************************************************************************************************************************************************
* @description create the UserRole data
* @return the UserRole record data
************************************************************************************************************************************************/
    public static list<UserRole> createUserRole()
    {
        roleList=new list<UserRole>();
        role=new UserRole();
        role.Name= 'Broking_Account_Handler'; 
        roleList.add(role);
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, roleList);
        if (roleList.size() > 0) {
            insert securityDecision.getRecords();
        }
        roleList=[select id from UserRole  WITH SECURITY_ENFORCED];
        return roleList;
    }
    /************************************************************************************************************************************************
* @description create the user record data
* @return the user record data
************************************************************************************************************************************************/
    public static list<User> createUser()
    {   
        userList=new List<User>();
        userDetails=new User();
        userDetails.FirstName='Test';
        userDetails.LastName='Test1';
        userDetails.ProfileId=[SELECT Id FROM Profile WHERE Name = 'Broking Ops'].Id;
        userDetails.Email='jyothi.obillaneni188@howdengrp.com';
        userDetails.Username='jyothi.obillaneni@howdengrp.com.hibllabs.BrokerOps';
        userDetails.Title='title';
        userDetails.Alias='alias';
        userDetails.CommunityNickname='test';
        userDetails.CompanyName='Test';
        userDetails.TimeZoneSidKey = 'America/Los_Angeles';
        userDetails.EmailEncodingKey = 'UTF-8';
        userDetails.LanguageLocaleKey = 'en_US';
        userDetails.LocaleSidKey = 'en_US';
        userDetails.Country='Singapore';
        userDetails.UserRoleId = roleList[0].Id;
        userDetails.HPC_Collection__Allow_To_Approve_Invoice_Cancallation__c=false;
        userDetails.Novidea_HPC__Collection_Allow_Change__c=false;
        userDetails.Division='Corporate Risk';
        userDetails.Department='';
        userDetails.IsActive=true;
        userList.add(userDetails);
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, userList);
        if (userList.size() > 0) {
            insert securityDecision.getRecords();
        }
        userList=[select id,Name from User];          
        return userList;
    }
    /************************************************************************************************************************************************
* @description create the group record data
* @return the group record data
************************************************************************************************************************************************/
    public static list<Group> createGroup()
    {
        groupList=new list<Group>();
        Group gp = new Group();
        gp.Name = 'Test Account';
        gp.DeveloperName = 'Test_Account';
        gp.Type = 'Regular';
        groupList.add(gp);
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, groupList);
        if (groupList.size() > 0) {
            insert securityDecision.getRecords();
        }
        groupList=[select id from Group  WITH SECURITY_ENFORCED];
        return groupList;
    }
    /************************************************************************************************************************************************
* @description create the account record data
* @return the account record data
************************************************************************************************************************************************/
    public static list<Account> createAccount()
    {
        accountList=new list<Account>();
        accRecord=new Account();
        accRecord.Name='test';
        accRecord.Novidea_HPC__Account_Legal_Name__c='tradingTest';
        accRecord.NIBA__Account_Type__c='Client';
        accRecord.Novidea_HPC__Country_of_Registration__c='Russia';
        accRecord.Industry='Finance';
        //accRecord.Class_of_business__c='Marine / Specie / Cargo / Fine Art / Energy / Construction';
        accRecord.BillingCity='Hyderabad';
        accRecord.BillingCountry='India';
        accRecord.BillingPostalCode='500032';
        accRecord.BillingState='Telangana';
        accRecord.BillingStreet='test street';
        accRecord.ShippingCity='Hyderabad';
        accRecord.ShippingCountry='India';
        accRecord.ShippingPostalCode='500032';
        accRecord.ShippingState='Telangana';
        accRecord.ShippingStreet='test street';
        accRecord.Client_Type__c='Direct Commercial';
        accountList.add(accRecord);
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, accountList);
        if (accountList.size() > 0) {
            insert securityDecision.getRecords();
        }
        accountList=[select id,Name from Account  WITH SECURITY_ENFORCED];
        return accountList;
    }
    /************************************************************************************************************************************************
* @description create the CA Screening on Account record data
* @param matchStatus for passing it in the field
* @return the CA Screening on Account record data
************************************************************************************************************************************************/
    
    public static list<CA_Screening_on_Account__c> createCompanyRecord(string matchStatus)
    {
        screeningList=new list<CA_Screening_on_Account__c>();
        CA_Screening_on_Account__c companyRecord=new CA_Screening_on_Account__c();
        companyRecord.Name='test';
        companyRecord.Account__c=accountList[0].id;
        companyRecord.Match_Status__c=matchStatus;
        companyRecord.SearchReference_Id__c='1655819571-4i_d3H57';
        companyRecord.Screening_Date__c=DateTime.now();
        companyRecord.Broker_Review__c='True Positive';
        companyRecord.ComplyAdvantage_Id__c='6372873283';
        companyRecord.ComplyAdvantage_Certificate__c='https://test.salesforce.com';
        companyRecord.Notes__c='test';
        screeningList.add(companyRecord);
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, screeningList);
        if (screeningList.size() > 0) {
            insert securityDecision.getRecords();
        }
        screeningList=[select id,Match_Status__c,Broker_Review__c from CA_Screening_on_Account__c  WITH SECURITY_ENFORCED];
        return screeningList;        
    }
    /************************************************************************************************************************************************
* @description create the CA Screening on Individual record data
* @param numberofRecords to get the list size
* @return the CA Screening on Individual record data
************************************************************************************************************************************************/    
    public static list<CA_Screening_on_Individual__c> createIndividualRecord(Integer numberOfRecords)
    {
        CA_Screening_on_Individual__c individualRecord;
        List<CA_Screening_on_Individual__c> individualRecordsList = new List<CA_Screening_on_Individual__c>();
        for(Integer i=0;i<numberOfRecords;i++){
            individualRecord=new CA_Screening_on_Individual__c();
            individualRecord.Name__c='test';
            individualRecord.Account__c=accountList[0].id;
            individualRecord.Match_Status__c='Potential Match';
            individualRecord.SearchReference_Id__c='1655819571-4i_d3H57';
            individualRecord.Screening_Date__c=DateTime.now();
            individualRecord.Broker_Review__c='True Positive';
            individualRecord.ComplyAdvantage_Id__c='6372873283';
            individualRecord.Notes__c='test';
            individualRecordsList.add(individualRecord);
            system.debug('individualRecordsList---'+individualRecordsList.size());
        }
        if(!individualRecordsList.isEmpty())
        {
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, individualRecordsList);
            if (individualRecordsList.size() > 0) {
                insert securityDecision.getRecords();
            }
            
        }
        individualRecordsList=[select id,Match_Status__c,Broker_Review__c,SearchReference_Id__c,
                               ComplyAdvantage_Certificate__c,ComplyAdvantage_Id__c,Screened_By__c,Screening_Date__c 
                               from CA_Screening_on_Individual__c  WITH SECURITY_ENFORCED];
        return individualRecordsList;        
    }
    /************************************************************************************************************************************************
* @description create the CA Screening on Individual of Processing status record data
* @return the CA Screening on Individual of Processing status record data
************************************************************************************************************************************************/
    
    public static list<CA_Screening_on_Individual__c> createIndividualRecord_Processing()
    {
        list<CA_Screening_on_Individual__c> individualList=new list<CA_Screening_on_Individual__c>();
        CA_Screening_on_Individual__c individual=new CA_Screening_on_Individual__c();
        individual.Name__c='test';
        individual.Account__c=accountList[0].id;
        individual.ComplyAdvantage_Certificate__c='https://hyperioncloud.sharepoint.com/sites/CompCertDev/Certificates/Flipkartltd/849775176.pdf';
        individual.Type__c='Person';
        individual.Role__c='Manager';
        individual.Nationality__c='India';
        individual.Screened_By__c='Jyothi';
        individual.Match_Status__c='Processing';
        individual.Broker_Review__c='True Positive';
        individualList.add(individual);
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.READABLE, individualList);
        if (individualList.size() > 0) {
            insert securityDecision.getRecords();
        }
        individualList=[select id,Match_Status__c,Broker_Review__c from CA_Screening_on_Individual__c  WITH SECURITY_ENFORCED];
        return individualList;
    }
}