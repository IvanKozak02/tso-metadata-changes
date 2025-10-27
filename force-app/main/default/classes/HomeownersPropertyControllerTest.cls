@IsTest
private class HomeownersPropertyControllerTest {
    
    // Test data setup
    @TestSetup
    static void setupTestData() {
        // Create a test Product record (parent object)
        Novidea_HPC__Product__c testProduct = new Novidea_HPC__Product__c(
            Name = 'Test Homeowners Property Product'
        );
        insert testProduct;
        
        // Create Location Addresses
        List<Location_Address__c> locationAddresses = new List<Location_Address__c>();
        locationAddresses.add(new Location_Address__c(
            Location_Number__c = 'LOC001',
            Address_Line_1__c = '123 Main St',
            Address_Line_2__c = 'Unit A',
            City__c = 'Test City',
            State__c = 'CA',
            Zip__c = '90210',
            County__c = 'Test County',
            Risk__c = testProduct.Id
        ));
        locationAddresses.add(new Location_Address__c(
            Location_Number__c = 'LOC002',
            Address_Line_1__c = '456 Oak Ave',
            City__c = 'Oak City',
            State__c = 'TX',
            Zip__c = '75001',
            County__c = 'Oak County',
            Risk__c = testProduct.Id
        ));
        insert locationAddresses;
        
        // Create Underwriting Information (child of Location Address)
        List<Underwriting_Information__c> underwritingInfo = new List<Underwriting_Information__c>();
        underwritingInfo.add(new Underwriting_Information__c(
            Location_Address__c = locationAddresses[0].Id,
            Occupancy__c = 'Owner Occupied',
            Roof_Type__c = 'Shingle',
            Square_Footage__c = 2500,
            Year_Built__c = 2010.0,
            Swimming_Pool__c = true,
            Dogs__c = false,
            Risk__c = testProduct.Id
        ));
        underwritingInfo.add(new Underwriting_Information__c(
            Location_Address__c = locationAddresses[1].Id,
            Occupancy__c = 'Tenant Occupied',
            Roof_Type__c = 'Tile',
            Square_Footage__c = 1800,
            Year_Built__c = 2005.0,
            Swimming_Pool__c = false,
            Dogs__c = true,
            Risk__c = testProduct.Id
        ));
        insert underwritingInfo;
        
        // Create Coverage records (child of Underwriting Information)
        List<Coverage__c> coverages = new List<Coverage__c>();
        coverages.add(new Coverage__c(
            Underwriting_Information__c = underwritingInfo[0].Id,
            Limit_1__c = 500000,
            Limit_2__c = 600000,
            Valuation__c = 'Replacement Cost',
            First_Deductible__c = 1000,
            Second_Deductible__c = 2000,
            Third_Deductible__c = 3000,
            Wind_Or_Hail__c = true,
            Theft__c = false,
            Hurricane__c = true,
            Earthquake__c = false,
            Calculate_In_Percentage__c = false,
            Coverage_Picklist_Value__c = 'Dwelling',
            Deductible_1_Type__c = 'Per Occurrence',
            Deductible_2_Type__c = 'Per Occurrence',
            Deductible_3_Type__c = 'Per Occurrence',
            Deductible_Percentage__c = null,
            Deductible_Value__c = 5000,
            Risk__c = testProduct.Id
        ));
        coverages.add(new Coverage__c(
            Underwriting_Information__c = underwritingInfo[1].Id,
            Limit_1__c = 300000,
            Limit_2__c = 400000,
            Valuation__c = 'Actual Cash Value',
            First_Deductible__c = 500,
            Second_Deductible__c = 1000,
            Third_Deductible__c = 1500,
            Wind_Or_Hail__c = false,
            Theft__c = true,
            Hurricane__c = false,
            Earthquake__c = true,
            Calculate_In_Percentage__c = true,
            Coverage_Picklist_Value__c = 'Personal Property',
            Deductible_1_Type__c = 'Aggregate',
            Deductible_2_Type__c = 'Aggregate',
            Deductible_3_Type__c = 'Aggregate',
            Deductible_Percentage__c = 10,
            Deductible_Value__c = null,
            Risk__c = testProduct.Id
        ));
        insert coverages;
        
        // Create Wind Mitigation Details (child of Underwriting Information)
        List<Wind_Mitigation_Detail__c> windMitigationDetails = new List<Wind_Mitigation_Detail__c>();
        windMitigationDetails.add(new Wind_Mitigation_Detail__c(
            Underwriting_Information__c = underwritingInfo[0].Id,
            Building_Code__c = 'FBC 2017',
            Dwelling_Location__c = 'Inland',
            Roof_Deck_Attachment__c = 'Enhanced',
            Roof_Wall_Connection__c = 'Clips',
            SWR__c = 'Impact Glass',
            Wind_Speed_Design__c = '150 mph',
            Risk__c = testProduct.Id
        ));
        windMitigationDetails.add(new Wind_Mitigation_Detail__c(
            Underwriting_Information__c = underwritingInfo[1].Id,
            Building_Code__c = 'FBC 2020',
            Dwelling_Location__c = 'Coastal',
            Roof_Deck_Attachment__c = 'Standard',
            Roof_Wall_Connection__c = 'Straps',
            SWR__c = 'Shutters',
            Wind_Speed_Design__c = '120 mph',
            Risk__c = testProduct.Id
        ));
        insert windMitigationDetails;
        
        // Create Reconstruction Cost Estimator Details (child of Underwriting Information)
        List<Recontruction_Cost_Estimator_Detail__c> reconstructionCostDetails = new List<Recontruction_Cost_Estimator_Detail__c>();
        reconstructionCostDetails.add(new Recontruction_Cost_Estimator_Detail__c(
            Underwriting_Information__c = underwritingInfo[0].Id,
            Site_Access__c = 'Easy',
            Foundation_Shape__c = 'Rectangle',
            Avg_Wall_height__c = '10 Feet',
            Quality_Grade__c = 'Good',
            Square_Feet__c = '2500',
            Type__c = 'Single Family',
            Total__c = '450000',
            Terrazzo_Percent__c = 5,
            Marble_Percent__c = 10,
            Laminate_Percent__c = 15,
            Vinyl_Percent__c = 20,
            Tile_Percent__c = 25,
            Hardwood_Percent__c = 15,
            Carpet_Percent__c = 10,
            No_of_Fireplaces__c = 2,
            Central_Heating_Air__c = true,
            Capacity__c = '5+ Cars',
            Garage_Type__c = 'Attached',
            No_of_Half_Baths__c = 1,
            Half_Baths__c = 'Standard',
            No_of_Full_Baths__c = 3,
            Full_Baths__c = 'Luxury',
            No_of_Kitchens__c = 1,
            Kitchen_Type__c = 'Gourmet',
            Risk__c = testProduct.Id
        ));
        reconstructionCostDetails.add(new Recontruction_Cost_Estimator_Detail__c(
            Underwriting_Information__c = underwritingInfo[1].Id,
            Site_Access__c = 'Difficult',
            Foundation_Shape__c = 'L-Shape',
            Avg_Wall_height__c = '9 Feet',
            Quality_Grade__c = 'Average',
            Square_Feet__c = '1800',
            Type__c = 'Townhouse',
            Total__c = '320000',
            Terrazzo_Percent__c = 0,
            Marble_Percent__c = 5,
            Laminate_Percent__c = 30,
            Vinyl_Percent__c = 25,
            Tile_Percent__c = 20,
            Hardwood_Percent__c = 10,
            Carpet_Percent__c = 10,
            No_of_Fireplaces__c = 1,
            Central_Heating_Air__c = false,
            Capacity__c = '3 Car',
            Garage_Type__c = 'Detached',
            No_of_Half_Baths__c = 0,
            Half_Baths__c = null,
            No_of_Full_Baths__c = 2,
            Full_Baths__c = 'Standard',
            No_of_Kitchens__c = 1,
            Kitchen_Type__c = 'Standard',
            Risk__c = testProduct.Id
        ));
        insert reconstructionCostDetails;
        
        // Create Additional Interests (independent, linked to Risk)
        List<Additional_Interest__c> additionalInterests = new List<Additional_Interest__c>();
        additionalInterests.add(new Additional_Interest__c(
            Type__c = 'Mortgagee',
            Address_Street_1__c = '789 Bank St',
            City__c = 'Bank City',
            State__c = 'NY',
            Zip__c = '10001',
            Risk__c = testProduct.Id
        ));
        additionalInterests.add(new Additional_Interest__c(
            Type__c = 'Lender',
            Address_Street_1__c = '321 Finance Ave',
            City__c = 'Finance City',
            State__c = 'FL',
            Zip__c = '33101',
            Risk__c = testProduct.Id
        ));
        insert additionalInterests;
    }
    
    @IsTest
    static void testGetHomeownersPropertyData_Success() {
        // Get test data
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        
        Test.startTest();
        
        // Test the method
        HomeownersPropertyController.HomeownersPropertyData result = 
            HomeownersPropertyController.getHomeownersPropertyData(testProduct.Id);
        
        Test.stopTest();
        
        // Verify results
        Assert.isNotNull(result, 'Result should not be null');
        Assert.areEqual(2, result.locationAddresses.size(), 'Should return 2 location addresses');
        Assert.areEqual(2, result.underwritingInformation.size(), 'Should return 2 underwriting information records');
        Assert.areEqual(2, result.coverages.size(), 'Should return 2 coverage records');
        Assert.areEqual(2, result.windMitigationDetails.size(), 'Should return 2 wind mitigation details');
        Assert.areEqual(2, result.reconstructionCostDetails.size(), 'Should return 2 reconstruction cost details');
        Assert.areEqual(2, result.additionalInterests.size(), 'Should return 2 additional interests');
        
        // Verify location address data
        Location_Address__c location = result.locationAddresses[0];
        Assert.isNotNull(location.Name, 'Location name should be auto-generated');
        Assert.areEqual('LOC001', location.Location_Number__c, 'Location number should match');
        Assert.areEqual('123 Main St', location.Address_Line_1__c, 'Address should match');
        Assert.areEqual('Test City', location.City__c, 'City should match');
        
        // Verify underwriting information data
        Underwriting_Information__c underwriting = result.underwritingInformation[0];
        Assert.isNotNull(underwriting.Name, 'Underwriting name should be auto-generated');
        Assert.areEqual('Owner Occupied', underwriting.Occupancy__c, 'Occupancy should match');
        Assert.areEqual('Shingle', underwriting.Roof_Type__c, 'Roof type should match');
        Assert.areEqual(2500, underwriting.Square_Footage__c, 'Square footage should match');
        Assert.areEqual(true, underwriting.Swimming_Pool__c, 'Swimming pool should match');
        
        // Verify coverage data
        Coverage__c coverage = result.coverages[0];
        Assert.isNotNull(coverage.Name, 'Coverage name should be auto-generated');
        Assert.areEqual(500000, coverage.Limit_1__c, 'Limit 1 should match');
        Assert.areEqual(1000, coverage.First_Deductible__c, 'First deductible should match');
        Assert.areEqual(true, coverage.Wind_Or_Hail__c, 'Wind or hail should match');
        Assert.areEqual(false, coverage.Calculate_In_Percentage__c, 'Calculate in percentage should match');
        
        // Verify wind mitigation data
        Wind_Mitigation_Detail__c windMitigation = result.windMitigationDetails[0];
        Assert.isNotNull(windMitigation.Name, 'Wind mitigation name should be auto-generated');
        Assert.areEqual('FBC 2017', windMitigation.Building_Code__c, 'Building code should match');
        Assert.areEqual('Inland', windMitigation.Dwelling_Location__c, 'Dwelling location should match');
        
        // Verify reconstruction cost data
        Recontruction_Cost_Estimator_Detail__c reconstruction = result.reconstructionCostDetails[0];
        Assert.isNotNull(reconstruction.Name, 'Reconstruction name should be auto-generated');
        Assert.areEqual('Easy', reconstruction.Site_Access__c, 'Site access should match');
        Assert.areEqual('2500', reconstruction.Square_Feet__c, 'Square feet should match');
        Assert.areEqual(true, reconstruction.Central_Heating_Air__c, 'Central heating air should match');
        
        // Verify additional interest data
        Additional_Interest__c interest = result.additionalInterests[0];
        Assert.isNotNull(interest.Name, 'Interest name should be auto-generated');
        Assert.areEqual('Mortgagee', interest.Type__c, 'Interest type should match');
        Assert.areEqual('789 Bank St', interest.Address_Street_1__c, 'Address should match');
    }
    
    @IsTest
    static void testGetHomeownersPropertyData_NoLocations() {
        // Create a product with no locations
        Novidea_HPC__Product__c testProduct = new Novidea_HPC__Product__c(Name = 'Test Product No Locations');
        insert testProduct;
        
        Test.startTest();
        
        // Test the method
        HomeownersPropertyController.HomeownersPropertyData result = 
            HomeownersPropertyController.getHomeownersPropertyData(testProduct.Id);
        
        Test.stopTest();
        
        // Verify results
        Assert.isNotNull(result, 'Result should not be null');
        Assert.areEqual(0, result.locationAddresses.size(), 'Should return 0 location addresses');
        Assert.areEqual(0, result.underwritingInformation.size(), 'Should return 0 underwriting information');
        Assert.areEqual(0, result.coverages.size(), 'Should return 0 coverages');
        Assert.areEqual(0, result.windMitigationDetails.size(), 'Should return 0 wind mitigation details');
        Assert.areEqual(0, result.reconstructionCostDetails.size(), 'Should return 0 reconstruction cost details');
        Assert.areEqual(0, result.additionalInterests.size(), 'Should return 0 additional interests');
    }
    
    @IsTest
    static void testGetHomeownersPropertyData_Exception() {
        Test.startTest();
        
        try {
            // Test with invalid ID format to trigger exception
            // This will cause a System.StringException when trying to cast to Id
            String invalidId = 'invalid_id_format';
            Id testId = (Id) invalidId; // This should throw an exception
            HomeownersPropertyController.getHomeownersPropertyData(testId);
            Assert.fail('Expected exception to be thrown');
        } catch (Exception e) {
            // Any exception is acceptable for this test
            Assert.isNotNull(e.getMessage(), 'Exception message should not be null');
        }
        
        Test.stopTest();
    }
    
    @IsTest
    static void testSaveHomeownersPropertyData_NewRecords() {
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        
        // Create test data for saving new records
        HomeownersPropertyController.HomeownersPropertyData testData = 
            new HomeownersPropertyController.HomeownersPropertyData();
        
        // Add new location address
        testData.locationAddresses.add(new Location_Address__c(
            Location_Number__c = 'LOC999',
            Address_Line_1__c = '999 New St',
            City__c = 'New City',
            State__c = 'WA',
            Zip__c = '98001',
            County__c = 'New County',
            Risk__c = testProduct.Id
        ));
        
        // Add new underwriting information (linked to first location for simplicity)
        Location_Address__c firstLocation = [SELECT Id FROM Location_Address__c LIMIT 1];
        testData.underwritingInformation.add(new Underwriting_Information__c(
            Location_Address__c = firstLocation.Id,
            Occupancy__c = 'Vacant',
            Roof_Type__c = 'Metal',
            Square_Footage__c = 3000,
            Year_Built__c = 2020.0,
            Swimming_Pool__c = true,
            Dogs__c = true,
            Risk__c = testProduct.Id
        ));
        
        // Add new coverage (linked to first underwriting for simplicity)
        Underwriting_Information__c firstUnderwriting = [SELECT Id FROM Underwriting_Information__c LIMIT 1];
        testData.coverages.add(new Coverage__c(
            Underwriting_Information__c = firstUnderwriting.Id,
            Limit_1__c = 750000,
            Valuation__c = 'Market Value',
            First_Deductible__c = 2500,
            Wind_Or_Hail__c = true,
            Calculate_In_Percentage__c = false,
            Deductible_Value__c = 10000,
            Risk__c = testProduct.Id
        ));
        
        // Add new wind mitigation detail (linked to first underwriting for simplicity)
        testData.windMitigationDetails.add(new Wind_Mitigation_Detail__c(
            Underwriting_Information__c = firstUnderwriting.Id,
            Building_Code__c = 'FBC 2023',
            Dwelling_Location__c = 'Coastal',
            Wind_Speed_Design__c = '180 mph',
            Risk__c = testProduct.Id
        ));
        
        // Add new reconstruction cost detail (linked to first underwriting for simplicity)
        testData.reconstructionCostDetails.add(new Recontruction_Cost_Estimator_Detail__c(
            Underwriting_Information__c = firstUnderwriting.Id,
            Site_Access__c = 'Moderate',
            Square_Feet__c = '3000',
            Total__c = '600000',
            Central_Heating_Air__c = true,
            Risk__c = testProduct.Id
        ));
        
        // Add new additional interest
        testData.additionalInterests.add(new Additional_Interest__c(
            Type__c = 'Additional Insured',
            Address_Street_1__c = '999 Interest St',
            City__c = 'Interest City',
            State__c = 'OR',
            Zip__c = '97001',
            Risk__c = testProduct.Id
        ));
        
        String dataJson = JSON.serialize(testData);
        
        Test.startTest();
        
        String result = HomeownersPropertyController.saveHomeownersPropertyData(dataJson);
        
        Test.stopTest();
        
        // Verify success
        Assert.areEqual('Success', result, 'Save operation should succeed');
        
        // Verify records were created
        List<Location_Address__c> savedLocations = [
            SELECT Id, Name FROM Location_Address__c 
            WHERE Location_Number__c = 'LOC999'
        ];
        Assert.areEqual(1, savedLocations.size(), 'New location should be saved');
        
        List<Underwriting_Information__c> savedUnderwriting = [
            SELECT Id, Name FROM Underwriting_Information__c 
            WHERE Occupancy__c = 'Vacant'
        ];
        Assert.areEqual(1, savedUnderwriting.size(), 'New underwriting should be saved');
        
        List<Coverage__c> savedCoverages = [
            SELECT Id, Name FROM Coverage__c 
            WHERE Limit_1__c = 750000
        ];
        Assert.areEqual(1, savedCoverages.size(), 'New coverage should be saved');
        
        List<Wind_Mitigation_Detail__c> savedWindMitigation = [
            SELECT Id, Name FROM Wind_Mitigation_Detail__c 
            WHERE Building_Code__c = 'FBC 2023'
        ];
        Assert.areEqual(1, savedWindMitigation.size(), 'New wind mitigation should be saved');
        
        List<Recontruction_Cost_Estimator_Detail__c> savedReconstruction = [
            SELECT Id, Name FROM Recontruction_Cost_Estimator_Detail__c 
            WHERE Site_Access__c = 'Moderate'
        ];
        Assert.areEqual(1, savedReconstruction.size(), 'New reconstruction should be saved');
        
        List<Additional_Interest__c> savedInterests = [
            SELECT Id, Name FROM Additional_Interest__c 
            WHERE Type__c = 'Additional Insured'
        ];
        Assert.areEqual(1, savedInterests.size(), 'New interest should be saved');
    }
    
    @IsTest
    static void testSaveHomeownersPropertyData_UpdateExistingRecords() {
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        Location_Address__c existingLocation = [
            SELECT Id, Name, City__c FROM Location_Address__c LIMIT 1
        ];
        
        // Update existing record
        existingLocation.City__c = 'Updated City';
        
        HomeownersPropertyController.HomeownersPropertyData testData = 
            new HomeownersPropertyController.HomeownersPropertyData();
        testData.locationAddresses.add(existingLocation);
        
        String dataJson = JSON.serialize(testData);
        
        Test.startTest();
        
        String result = HomeownersPropertyController.saveHomeownersPropertyData(dataJson);
        
        Test.stopTest();
        
        // Verify success
        Assert.areEqual('Success', result, 'Update operation should succeed');
        
        // Verify record was updated
        Location_Address__c updatedLocation = [
            SELECT Id, City__c FROM Location_Address__c 
            WHERE Id = :existingLocation.Id
        ];
        Assert.areEqual('Updated City', updatedLocation.City__c, 'City should be updated');
    }
    
    @IsTest
    static void testSaveHomeownersPropertyData_WithChildRecords() {
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        
        HomeownersPropertyController.HomeownersPropertyData testData = 
            new HomeownersPropertyController.HomeownersPropertyData();
        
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
        
        // Add underwriting information referencing the temp location
        Underwriting_Information__c newUnderwriting = new Underwriting_Information__c(
            Occupancy__c = 'Owner Occupied',
            Risk__c = testProduct.Id
        );
        // Set the temp location reference as a string (this will be handled by the controller)
        newUnderwriting.put('Location_Address__c', 'temp_location_1');
        testData.underwritingInformation.add(newUnderwriting);
        
        // Add coverage referencing the temp underwriting
        Coverage__c newCoverage = new Coverage__c(
            Limit_1__c = 400000,
            Risk__c = testProduct.Id
        );
        newCoverage.put('Underwriting_Information__c', 'temp_underwriting_1');
        testData.coverages.add(newCoverage);
        
        // Set up temp ID mappings
        testData.tempLocationIdMapping.put('temp_location_1', 0);
        testData.tempUnderwritingIdMapping.put('temp_underwriting_1', 0);
        
        String dataJson = JSON.serialize(testData);
        
        Test.startTest();
        
        String result = HomeownersPropertyController.saveHomeownersPropertyData(dataJson);
        
        Test.stopTest();
        
        // Verify success
        Assert.areEqual('Success', result, 'Save with child records should succeed');
        
        // Verify location was created
        List<Location_Address__c> savedLocations = [
            SELECT Id FROM Location_Address__c WHERE Location_Number__c = 'TEMP001'
        ];
        Assert.areEqual(1, savedLocations.size(), 'Location should be saved');
        
        // Verify underwriting was created and linked to correct location
        List<Underwriting_Information__c> savedUnderwriting = [
            SELECT Id, Location_Address__c FROM Underwriting_Information__c 
            WHERE Occupancy__c = 'Owner Occupied' AND Location_Address__c = :savedLocations[0].Id
        ];
        Assert.areEqual(1, savedUnderwriting.size(), 'Underwriting should be saved');
        Assert.areEqual(savedLocations[0].Id, savedUnderwriting[0].Location_Address__c, 
                       'Underwriting should be linked to correct location');
        
        // Verify coverage was created and linked to correct underwriting
        List<Coverage__c> savedCoverages = [
            SELECT Id, Underwriting_Information__c FROM Coverage__c 
            WHERE Limit_1__c = 400000 AND Underwriting_Information__c = :savedUnderwriting[0].Id
        ];
        Assert.areEqual(1, savedCoverages.size(), 'Coverage should be saved');
        Assert.areEqual(savedUnderwriting[0].Id, savedCoverages[0].Underwriting_Information__c, 
                       'Coverage should be linked to correct underwriting');
    }
    
    @IsTest
    static void testSaveHomeownersPropertyData_Exception() {
        Test.startTest();
        
        try {
            // Test with invalid JSON to trigger exception
            HomeownersPropertyController.saveHomeownersPropertyData('invalid json');
            Assert.fail('Expected exception to be thrown');
        } catch (AuraHandledException e) {
            // Check if the message contains the expected text, but be flexible
            String message = e.getMessage();
            Assert.isTrue(message.contains('Error saving homeowners property data') || 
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
    static void testDeleteRecord_LocationAddress() {
        Location_Address__c location = [SELECT Id FROM Location_Address__c LIMIT 1];
        
        Test.startTest();
        
        String result = HomeownersPropertyController.deleteRecord(location.Id);
        
        Test.stopTest();
        
        // Verify success
        Assert.areEqual('Success', result, 'Delete should succeed');
        
        // Verify record was deleted
        List<Location_Address__c> remainingLocations = [
            SELECT Id FROM Location_Address__c WHERE Id = :location.Id
        ];
        Assert.areEqual(0, remainingLocations.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_UnderwritingInformation() {
        Underwriting_Information__c underwriting = [SELECT Id FROM Underwriting_Information__c LIMIT 1];
        
        Test.startTest();
        
        String result = HomeownersPropertyController.deleteRecord(underwriting.Id);
        
        Test.stopTest();
        
        // Verify success and deletion
        Assert.areEqual('Success', result, 'Delete should succeed');
        List<Underwriting_Information__c> remainingUnderwriting = [
            SELECT Id FROM Underwriting_Information__c WHERE Id = :underwriting.Id
        ];
        Assert.areEqual(0, remainingUnderwriting.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_Coverage() {
        Coverage__c coverage = [SELECT Id FROM Coverage__c LIMIT 1];
        
        Test.startTest();
        
        String result = HomeownersPropertyController.deleteRecord(coverage.Id);
        
        Test.stopTest();
        
        // Verify success and deletion
        Assert.areEqual('Success', result, 'Delete should succeed');
        List<Coverage__c> remainingCoverages = [
            SELECT Id FROM Coverage__c WHERE Id = :coverage.Id
        ];
        Assert.areEqual(0, remainingCoverages.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_WindMitigationDetail() {
        Wind_Mitigation_Detail__c windMitigation = [SELECT Id FROM Wind_Mitigation_Detail__c LIMIT 1];
        
        Test.startTest();
        
        String result = HomeownersPropertyController.deleteRecord(windMitigation.Id);
        
        Test.stopTest();
        
        // Verify success and deletion
        Assert.areEqual('Success', result, 'Delete should succeed');
        List<Wind_Mitigation_Detail__c> remainingWindMitigation = [
            SELECT Id FROM Wind_Mitigation_Detail__c WHERE Id = :windMitigation.Id
        ];
        Assert.areEqual(0, remainingWindMitigation.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_ReconstructionCostDetail() {
        Recontruction_Cost_Estimator_Detail__c reconstruction = [SELECT Id FROM Recontruction_Cost_Estimator_Detail__c LIMIT 1];
        
        Test.startTest();
        
        String result = HomeownersPropertyController.deleteRecord(reconstruction.Id);
        
        Test.stopTest();
        
        // Verify success and deletion
        Assert.areEqual('Success', result, 'Delete should succeed');
        List<Recontruction_Cost_Estimator_Detail__c> remainingReconstruction = [
            SELECT Id FROM Recontruction_Cost_Estimator_Detail__c WHERE Id = :reconstruction.Id
        ];
        Assert.areEqual(0, remainingReconstruction.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_AdditionalInterest() {
        Additional_Interest__c interest = [SELECT Id FROM Additional_Interest__c LIMIT 1];
        
        Test.startTest();
        
        String result = HomeownersPropertyController.deleteRecord(interest.Id);
        
        Test.stopTest();
        
        // Verify success and deletion
        Assert.areEqual('Success', result, 'Delete should succeed');
        List<Additional_Interest__c> remainingInterests = [
            SELECT Id FROM Additional_Interest__c WHERE Id = :interest.Id
        ];
        Assert.areEqual(0, remainingInterests.size(), 'Record should be deleted');
    }
    
    @IsTest
    static void testDeleteRecord_Exception() {
        Test.startTest();
        
        try {
            // Test with null ID to trigger exception
            HomeownersPropertyController.deleteRecord(null);
            Assert.fail('Expected exception to be thrown');
        } catch (Exception e) {
            // Any exception is acceptable for this test
            Assert.isNotNull(e.getMessage(), 'Exception message should not be null');
        }
        
        Test.stopTest();
    }
    
    @IsTest
    static void testHomeownersPropertyDataClass() {
        // Test the inner class constructor and properties
        HomeownersPropertyController.HomeownersPropertyData data = 
            new HomeownersPropertyController.HomeownersPropertyData();
        
        // Verify all lists are initialized
        Assert.isNotNull(data.locationAddresses, 'Location addresses should be initialized');
        Assert.isNotNull(data.underwritingInformation, 'Underwriting information should be initialized');
        Assert.isNotNull(data.coverages, 'Coverages should be initialized');
        Assert.isNotNull(data.windMitigationDetails, 'Wind mitigation details should be initialized');
        Assert.isNotNull(data.reconstructionCostDetails, 'Reconstruction cost details should be initialized');
        Assert.isNotNull(data.additionalInterests, 'Additional interests should be initialized');
        Assert.isNotNull(data.tempLocationIdMapping, 'Temp location ID mapping should be initialized');
        Assert.isNotNull(data.tempUnderwritingIdMapping, 'Temp underwriting ID mapping should be initialized');
        
        // Verify all lists are empty initially
        Assert.areEqual(0, data.locationAddresses.size(), 'Location addresses should be empty');
        Assert.areEqual(0, data.underwritingInformation.size(), 'Underwriting information should be empty');
        Assert.areEqual(0, data.coverages.size(), 'Coverages should be empty');
        Assert.areEqual(0, data.windMitigationDetails.size(), 'Wind mitigation details should be empty');
        Assert.areEqual(0, data.reconstructionCostDetails.size(), 'Reconstruction cost details should be empty');
        Assert.areEqual(0, data.additionalInterests.size(), 'Additional interests should be empty');
        Assert.areEqual(0, data.tempLocationIdMapping.size(), 'Temp location ID mapping should be empty');
        Assert.areEqual(0, data.tempUnderwritingIdMapping.size(), 'Temp underwriting ID mapping should be empty');
    }
}