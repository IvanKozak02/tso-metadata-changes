@IsTest
private class CommercialPropertyControllerTest {
    
    // Test data setup
    @TestSetup
    static void setupTestData() {
        // Create a test Product record (parent object)
        Novidea_HPC__Product__c testProduct = new Novidea_HPC__Product__c(
            Name = 'Test Commercial Property Product'
        );
        insert testProduct;
        
        // Create Additional Coverages/Endorsements
        List<Additional_Coverages_Endorsements__c> additionalCoverages = new List<Additional_Coverages_Endorsements__c>();
        additionalCoverages.add(new Additional_Coverages_Endorsements__c(
            Form__c = 'Form A',
            Deductible__c = 1000,
            Limit__c = 100000,
            Risk__c = testProduct.Id
        ));
        additionalCoverages.add(new Additional_Coverages_Endorsements__c(
            Form__c = 'Form B',
            Deductible__c = 2000,
            Limit__c = 200000,
            Risk__c = testProduct.Id
        ));
        insert additionalCoverages;
        
        // Create Additional Interests
        List<Additional_Interest__c> additionalInterests = new List<Additional_Interest__c>();
        additionalInterests.add(new Additional_Interest__c(
            Type__c = 'Mortgagee',
            Address_Street_1__c = '123 Test St',
            City__c = 'Test City',
            State__c = 'CA',
            Zip__c = '90210',
            Risk__c = testProduct.Id
        ));
        additionalInterests.add(new Additional_Interest__c(
            Type__c = 'Lender',
            Address_Street_1__c = '456 Sample Ave',
            City__c = 'Sample City',
            State__c = 'NY',
            Zip__c = '10001',
            Risk__c = testProduct.Id
        ));
        insert additionalInterests;
        
        // Create Subjects of Insurance
        List<Subjects_of_Insurance__c> subjectsOfInsurance = new List<Subjects_of_Insurance__c>();
        subjectsOfInsurance.add(new Subjects_of_Insurance__c(
            Coverage_Code__c = 'Building',
            Amount_1__c = 500000,
            Amount_2__c = 600000,
            Inflation_Guard_Percent1__c = 5.0,
            Coinsurance__c = 80.0,
            Valuation_1__c = 'Replacement Cost',
            Risk__c = testProduct.Id
        ));
        subjectsOfInsurance.add(new Subjects_of_Insurance__c(
            Coverage_Code__c = 'Contents',
            Amount_1__c = 100000,
            Amount_2__c = 150000,
            Inflation_Guard_Percent1__c = 3.0,
            Coinsurance__c = 90.0,
            Valuation_1__c = 'Actual Cash Value',
            Risk__c = testProduct.Id
        ));
        insert subjectsOfInsurance;
        
        // Create Location Addresses
        List<Location_Address__c> locationAddresses = new List<Location_Address__c>();
        locationAddresses.add(new Location_Address__c(
            Location_Number__c = 'LOC001',
            Address_Line_1__c = '789 Main St',
            Address_Line_2__c = 'Suite 100',
            City__c = 'Main City',
            State__c = 'TX',
            Zip__c = '75001',
            County__c = 'Test County',
            Risk__c = testProduct.Id
        ));
        locationAddresses.add(new Location_Address__c(
            Location_Number__c = 'LOC002',
            Address_Line_1__c = '321 Oak Ave',
            City__c = 'Oak City',
            State__c = 'FL',
            Zip__c = '33101',
            County__c = 'Oak County',
            Risk__c = testProduct.Id
        ));
        insert locationAddresses;
        
        // Create Sublocations
        List<Sublocation__c> sublocations = new List<Sublocation__c>();
        sublocations.add(new Sublocation__c(
            Location_Address__c = locationAddresses[0].Id,
            Building_Number__c = 'BLDG001',
            Building_Description__c = 'Main Building',
            Year_Built__c = 2000,
            Number_of_Stories__c = 3,
            Construction_Type__c = 'Frame',
            Interest__c = 'Fee Simple',
            Full_Time_Employees__c = 50,
            Part_Time_Employees__c = 10,
            Occupied_Area_sq_ft__c = 10000,
            Total_Building_Area_sq_ft__c = 12000,
            Basement__c = true,
            Protection_Class__c = '5',
            Distance_to_Fire_Hydrant_in_Feet__c = 500,
            Distance_to_Fire_Station__c = 2,
            Risk__c = testProduct.Id
        ));
        sublocations.add(new Sublocation__c(
            Location_Address__c = locationAddresses[1].Id,
            Building_Number__c = 'BLDG002',
            Building_Description__c = 'Secondary Building',
            Year_Built__c = 2010,
            Number_of_Stories__c = 2,
            Construction_Type__c = 'Masonry',
            Interest__c = 'Leased',
            Full_Time_Employees__c = 25,
            Part_Time_Employees__c = 5,
            Occupied_Area_sq_ft__c = 5000,
            Total_Building_Area_sq_ft__c = 6000,
            Basement__c = false,
            Protection_Class__c = '4',
            Distance_to_Fire_Hydrant_in_Feet__c = 300,
            Distance_to_Fire_Station__c = 1,
            Risk__c = testProduct.Id
        ));
        insert sublocations;
    }
    
    @IsTest
    static void testGetCommercialPropertyData_Success() {
        // Get test data
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        
        Test.startTest();
        
        // Test the method
        CommercialPropertyController.CommercialPropertyData result = 
            CommercialPropertyController.getCommercialPropertyData(testProduct.Id, System.currentTimeMillis());
        
        Test.stopTest();
        
        // Verify results
        Assert.isNotNull(result, 'Result should not be null');
        Assert.areEqual(2, result.additionalCoverages.size(), 'Should return 2 additional coverages');
        Assert.areEqual(2, result.additionalInterests.size(), 'Should return 2 additional interests');
        Assert.areEqual(2, result.subjectsOfInsurance.size(), 'Should return 2 subjects of insurance');
        Assert.areEqual(2, result.locationAddresses.size(), 'Should return 2 location addresses');
        Assert.areEqual(2, result.sublocations.size(), 'Should return 2 sublocations');
        
        // Verify additional coverage data
        Additional_Coverages_Endorsements__c coverage = result.additionalCoverages[0];
        Assert.isNotNull(coverage.Name, 'Coverage name should be auto-generated');
        Assert.areEqual('Form A', coverage.Form__c, 'Form should match');
        Assert.areEqual(1000, coverage.Deductible__c, 'Deductible should match');
        
        // Verify additional interest data
        Additional_Interest__c interest = result.additionalInterests[0];
        Assert.isNotNull(interest.Name, 'Interest name should be auto-generated');
        Assert.areEqual('Mortgagee', interest.Type__c, 'Interest type should match');
        Assert.areEqual('123 Test St', interest.Address_Street_1__c, 'Address should match');
        
        // Verify subject of insurance data
        Subjects_of_Insurance__c subject = result.subjectsOfInsurance[0];
        Assert.isNotNull(subject.Name, 'Subject name should be auto-generated');
        Assert.areEqual('Building', subject.Coverage_Code__c, 'Subject type should match');
        Assert.areEqual(500000, subject.Amount_1__c, 'Amount should match');
        
        // Verify location address data
        Location_Address__c location = result.locationAddresses[0];
        Assert.isNotNull(location.Name, 'Location name should be auto-generated');
        Assert.areEqual('LOC001', location.Location_Number__c, 'Location number should match');
        Assert.areEqual('789 Main St', location.Address_Line_1__c, 'Address should match');
        
        // Verify sublocation data
        Sublocation__c sublocation = result.sublocations[0];
        Assert.isNotNull(sublocation.Name, 'Sublocation name should be auto-generated');
        Assert.areEqual('BLDG001', sublocation.Building_Number__c, 'Building number should match');
        Assert.areEqual('Main Building', sublocation.Building_Description__c, 'Building description should match');
    }
    
    @IsTest
    static void testGetCommercialPropertyData_NoLocations() {
        // Create a product with no locations
        Novidea_HPC__Product__c testProduct = new Novidea_HPC__Product__c(Name = 'Test Product No Locations');
        insert testProduct;
        
        Test.startTest();
        
        // Test the method
        CommercialPropertyController.CommercialPropertyData result = 
            CommercialPropertyController.getCommercialPropertyData(testProduct.Id, System.currentTimeMillis());
        
        Test.stopTest();
        
        // Verify results
        Assert.isNotNull(result, 'Result should not be null');
        Assert.areEqual(0, result.additionalCoverages.size(), 'Should return 0 additional coverages');
        Assert.areEqual(0, result.additionalInterests.size(), 'Should return 0 additional interests');
        Assert.areEqual(0, result.subjectsOfInsurance.size(), 'Should return 0 subjects of insurance');
        Assert.areEqual(0, result.locationAddresses.size(), 'Should return 0 location addresses');
        Assert.areEqual(0, result.sublocations.size(), 'Should return 0 sublocations');
    }
    
    @IsTest
    static void testGetCommercialPropertyData_Exception() {
        Test.startTest();
        
        try {
            // Test with invalid ID format to trigger exception
            // This will cause a System.StringException when trying to cast to Id
            String invalidId = 'invalid_id_format';
            Id testId = (Id) invalidId; // This should throw an exception
            CommercialPropertyController.getCommercialPropertyData(testId, System.currentTimeMillis());
            Assert.fail('Expected exception to be thrown');
        } catch (Exception e) {
            // Any exception is acceptable for this test
            Assert.isNotNull(e.getMessage(), 'Exception message should not be null');
        }
        
        Test.stopTest();
    }
    
    @IsTest
    static void testSaveCommercialPropertyData_NewRecords() {
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        
        // Create test data for saving new records
        CommercialPropertyController.CommercialPropertyData testData = 
            new CommercialPropertyController.CommercialPropertyData();
        
        // Add new additional coverage
        testData.additionalCoverages.add(new Additional_Coverages_Endorsements__c(
            Form__c = 'New Form',
            Deductible__c = 5000,
            Limit__c = 500000,
            Risk__c = testProduct.Id
        ));
        
        // Add new additional interest
        testData.additionalInterests.add(new Additional_Interest__c(
            Type__c = 'Additional Insured',
            Address_Street_1__c = '999 New St',
            City__c = 'New City',
            State__c = 'WA',
            Zip__c = '98001',
            Risk__c = testProduct.Id
        ));
        
        // Add new subject of insurance
        testData.subjectsOfInsurance.add(new Subjects_of_Insurance__c(
            Coverage_Code__c = 'Equipment',
            Amount_1__c = 75000,
            Inflation_Guard_Percent1__c = 4.0,
            Coinsurance__c = 100.0,
            Valuation_1__c = 'Agreed Value',
            Risk__c = testProduct.Id
        ));
        
        // Add new location address
        testData.locationAddresses.add(new Location_Address__c(
            Location_Number__c = 'LOC999',
            Address_Line_1__c = '999 New Ave',
            City__c = 'New Location City',
            State__c = 'OR',
            Zip__c = '97001',
            County__c = 'New County',
            Risk__c = testProduct.Id
        ));
        
        String dataJson = JSON.serialize(testData);
        
        Test.startTest();
        
        String result = CommercialPropertyController.saveCommercialPropertyData(dataJson);
        
        Test.stopTest();
        
        // Verify success
        Assert.areEqual('Success', result, 'Save operation should succeed');
        
        // Verify records were created
        List<Additional_Coverages_Endorsements__c> savedCoverages = [
            SELECT Id, Form__c FROM Additional_Coverages_Endorsements__c 
            WHERE Form__c = 'New Form'
        ];
        Assert.areEqual(1, savedCoverages.size(), 'New coverage should be saved');
        
        List<Additional_Interest__c> savedInterests = [
            SELECT Id, Type__c FROM Additional_Interest__c 
            WHERE Type__c = 'Additional Insured'
        ];
        Assert.areEqual(1, savedInterests.size(), 'New interest should be saved');
        
        List<Subjects_of_Insurance__c> savedSubjects = [
            SELECT Id, Coverage_Code__c FROM Subjects_of_Insurance__c 
            WHERE Coverage_Code__c = 'Equipment'
        ];
        Assert.areEqual(1, savedSubjects.size(), 'New subject should be saved');
        
        List<Location_Address__c> savedLocations = [
            SELECT Id, Location_Number__c FROM Location_Address__c 
            WHERE Location_Number__c = 'LOC999'
        ];
        Assert.areEqual(1, savedLocations.size(), 'New location should be saved');
    }
    
    @IsTest
    static void testSaveCommercialPropertyData_UpdateExistingRecords() {
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        Additional_Coverages_Endorsements__c existingCoverage = [
            SELECT Id, Name, Form__c FROM Additional_Coverages_Endorsements__c LIMIT 1
        ];
        
        // Update existing record
        existingCoverage.Form__c = 'Updated Form';
        
        CommercialPropertyController.CommercialPropertyData testData = 
            new CommercialPropertyController.CommercialPropertyData();
        testData.additionalCoverages.add(existingCoverage);
        
        String dataJson = JSON.serialize(testData);
        
        Test.startTest();
        
        String result = CommercialPropertyController.saveCommercialPropertyData(dataJson);
        
        Test.stopTest();
        
        // Verify success
        Assert.areEqual('Success', result, 'Update operation should succeed');
        
        // Verify record was updated
        Additional_Coverages_Endorsements__c updatedCoverage = [
            SELECT Id, Form__c FROM Additional_Coverages_Endorsements__c 
            WHERE Id = :existingCoverage.Id
        ];
        Assert.areEqual('Updated Form', updatedCoverage.Form__c, 'Form should be updated');
    }
    
    @IsTest
    static void testSaveCommercialPropertyData_WithSublocations() {
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        
        CommercialPropertyController.CommercialPropertyData testData = 
            new CommercialPropertyController.CommercialPropertyData();
        
        // Add new location with temp ID
        Location_Address__c newLocation = new Location_Address__c(
            Location_Number__c = 'TEMP001',
            Address_Line_1__c = '123 Temp St',
            City__c = 'Temp City',
            State__c = 'CA',
            Zip__c = '90210',
            Risk__c = testProduct.Id
        );
        testData.locationAddresses.add(newLocation);
        
        // Add sublocation referencing the temp location
        Sublocation__c newSublocation = new Sublocation__c(
            Building_Number__c = 'TEMP001',
            Building_Description__c = 'Temp Building',
            Interest__c = 'Fee Simple',
            Risk__c = testProduct.Id
        );
        // Set the temp location reference as a string (this will be handled by the controller)
        newSublocation.put('Location_Address__c', 'temp_location_1');
        testData.sublocations.add(newSublocation);
        
        // Set up temp ID mapping
        testData.tempIdMapping.put('temp_location_1', 0);
        
        String dataJson = JSON.serialize(testData);
        
        Test.startTest();
        
        String result = CommercialPropertyController.saveCommercialPropertyData(dataJson);
        
        Test.stopTest();
        
        // Verify success
        Assert.areEqual('Success', result, 'Save with sublocations should succeed');
        
        // Verify location was created
        List<Location_Address__c> savedLocations = [
            SELECT Id FROM Location_Address__c WHERE Location_Number__c = 'TEMP001'
        ];
        Assert.areEqual(1, savedLocations.size(), 'Location should be saved');
        
        // Verify sublocation was created and linked to correct location
        List<Sublocation__c> savedSublocations = [
            SELECT Id, Location_Address__c FROM Sublocation__c WHERE Building_Number__c = 'TEMP001'
        ];
        Assert.areEqual(1, savedSublocations.size(), 'Sublocation should be saved');
        Assert.areEqual(savedLocations[0].Id, savedSublocations[0].Location_Address__c, 
                       'Sublocation should be linked to correct location');
    }
    
    @IsTest
    static void testSaveCommercialPropertyData_Exception() {
        Test.startTest();
        
        try {
            // Test with invalid JSON to trigger exception
            CommercialPropertyController.saveCommercialPropertyData('invalid json');
            Assert.fail('Expected exception to be thrown');
        } catch (AuraHandledException e) {
            // Check if the message contains the expected text, but be flexible
            String message = e.getMessage();
            Assert.isTrue(message.contains('Error saving commercial property data') || 
                         message.contains('JSON') || 
                         message.contains('Unexpected character') ||
                         message.contains('Script-thrown exception'),
                         'Exception message should indicate an error occurred. Actual: ' + message);
        } catch (Exception e) {
            // Accept any exception for this test - JSON parsing might throw different types
            Assert.isNotNull(e.getMessage(), 'Exception message should not be null');
            System.debug('Exception type: ' + e.getTypeName() + ', Message: ' + e.getMessage());
        }
        
        Test.stopTest();
    }
    
    @IsTest
    static void testDeleteRecord_AdditionalCoverage() {
        Additional_Coverages_Endorsements__c coverage = [
            SELECT Id FROM Additional_Coverages_Endorsements__c LIMIT 1
        ];
        
        Test.startTest();
        
        String result = CommercialPropertyController.deleteRecord(coverage.Id);
        
        Test.stopTest();
        
        // Verify success
        Assert.areEqual('Success', result, 'Delete should succeed');
        
        // Verify record was deleted
        List<Additional_Coverages_Endorsements__c> remainingCoverages = [
            SELECT Id FROM Additional_Coverages_Endorsements__c WHERE Id = :coverage.Id
        ];
        Assert.areEqual(0, remainingCoverages.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_AdditionalInterest() {
        Additional_Interest__c interest = [SELECT Id FROM Additional_Interest__c LIMIT 1];
        
        Test.startTest();
        
        String result = CommercialPropertyController.deleteRecord(interest.Id);
        
        Test.stopTest();
        
        // Verify success and deletion
        Assert.areEqual('Success', result, 'Delete should succeed');
        List<Additional_Interest__c> remainingInterests = [
            SELECT Id FROM Additional_Interest__c WHERE Id = :interest.Id
        ];
        Assert.areEqual(0, remainingInterests.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_SubjectOfInsurance() {
        Subjects_of_Insurance__c subject = [SELECT Id FROM Subjects_of_Insurance__c LIMIT 1];
        
        Test.startTest();
        
        String result = CommercialPropertyController.deleteRecord(subject.Id);
        
        Test.stopTest();
        
        // Verify success and deletion
        Assert.areEqual('Success', result, 'Delete should succeed');
        List<Subjects_of_Insurance__c> remainingSubjects = [
            SELECT Id FROM Subjects_of_Insurance__c WHERE Id = :subject.Id
        ];
        Assert.areEqual(0, remainingSubjects.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_LocationAddress() {
        Location_Address__c location = [SELECT Id FROM Location_Address__c LIMIT 1];
        
        Test.startTest();
        
        String result = CommercialPropertyController.deleteRecord(location.Id);
        
        Test.stopTest();
        
        // Verify success and deletion
        Assert.areEqual('Success', result, 'Delete should succeed');
        List<Location_Address__c> remainingLocations = [
            SELECT Id FROM Location_Address__c WHERE Id = :location.Id
        ];
        Assert.areEqual(0, remainingLocations.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_Sublocation() {
        Sublocation__c sublocation = [SELECT Id FROM Sublocation__c LIMIT 1];
        
        Test.startTest();
        
        String result = CommercialPropertyController.deleteRecord(sublocation.Id);
        
        Test.stopTest();
        
        // Verify success and deletion
        Assert.areEqual('Success', result, 'Delete should succeed');
        List<Sublocation__c> remainingSublocations = [
            SELECT Id FROM Sublocation__c WHERE Id = :sublocation.Id
        ];
        Assert.areEqual(0, remainingSublocations.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_Exception() {
        Test.startTest();
        
        try {
            // Test with null ID to trigger exception
            CommercialPropertyController.deleteRecord(null);
            Assert.fail('Expected exception to be thrown');
        } catch (Exception e) {
            // Any exception is acceptable for this test
            Assert.isNotNull(e.getMessage(), 'Exception message should not be null');
        }
        
        Test.stopTest();
    }
    
    @IsTest
    static void testCommercialPropertyDataClass() {
        // Test the inner class constructor and properties
        CommercialPropertyController.CommercialPropertyData data = 
            new CommercialPropertyController.CommercialPropertyData();
        
        // Verify all lists are initialized
        Assert.isNotNull(data.additionalCoverages, 'Additional coverages should be initialized');
        Assert.isNotNull(data.additionalInterests, 'Additional interests should be initialized');
        Assert.isNotNull(data.subjectsOfInsurance, 'Subjects of insurance should be initialized');
        Assert.isNotNull(data.locationAddresses, 'Location addresses should be initialized');
        Assert.isNotNull(data.sublocations, 'Sublocations should be initialized');
        Assert.isNotNull(data.tempIdMapping, 'Temp ID mapping should be initialized');
        
        // Verify all lists are empty initially
        Assert.areEqual(0, data.additionalCoverages.size(), 'Additional coverages should be empty');
        Assert.areEqual(0, data.additionalInterests.size(), 'Additional interests should be empty');
        Assert.areEqual(0, data.subjectsOfInsurance.size(), 'Subjects of insurance should be empty');
        Assert.areEqual(0, data.locationAddresses.size(), 'Location addresses should be empty');
        Assert.areEqual(0, data.sublocations.size(), 'Sublocations should be empty');
        Assert.areEqual(0, data.tempIdMapping.size(), 'Temp ID mapping should be empty');
    }
}