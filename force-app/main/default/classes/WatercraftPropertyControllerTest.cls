@isTest
public class WatercraftPropertyControllerTest {
    
    @TestSetup
    static void makeData() {
        // Create test Product
        Novidea_HPC__Product__c testProduct = new Novidea_HPC__Product__c(
            Name = 'Test Watercraft Product'
        );
        insert testProduct;
        
        // Create test Watercraft
        Watercraft__c testWatercraft = new Watercraft__c(
            Year__c = 2020,
            Manufacturer__c = 'Test Manufacturer',
            Model__c = 'Test Model',
            Type__c = 'Sailboat',
            Risk__c = testProduct.Id
        );
        insert testWatercraft;
        
        // Create test Engine
        Engine__c testEngine = new Engine__c(
            Engine_Manufacturer__c = 'Test Engine Manufacturer',
            Engine_Model__c = 'Test Engine Model',
            Engine_Horsepower__c = 250,
            Risk__c = testProduct.Id
        );
        insert testEngine;
        
        // Create test Trailer
        Trailer__c testTrailer = new Trailer__c(
            Trailer_Manufacturer__c = 'Test Trailer Manufacturer',
            Trailer_Model__c = 'Test Trailer Model',
            Trailer_Axles__c = '2',
            Liability__c = true,
            Medical_Payments__c = true,
            Comprehensive__c = true,
            Collision__c = true,
            Watercraft__c = testWatercraft.Id,
            Risk__c = testProduct.Id
        );
        insert testTrailer;
        
        // Create test Driver
        Driver__c testDriver = new Driver__c(
            Name__c = 'Test Driver',
            Birth_Date__c = Date.newInstance(1990, 1, 1),
            Risk__c = testProduct.Id
        );
        insert testDriver;
        
        // Create test Coverage
        Coverage__c testCoverage = new Coverage__c(
            Name = 'Test Coverage',
            Risk__c = testProduct.Id
        );
        insert testCoverage;
        
        // Create test Additional Interest
        Additional_Interest__c testInterest = new Additional_Interest__c(
            Type__c = 'Additional Insured',
            Address_Street_1__c = '123 Test St',
            City__c = 'Test City',
            State__c = 'FL',
            Zip__c = '12345',
            Ref_Number__c = 'REF123',
            Active__c = true,
            Risk__c = testProduct.Id
        );
        insert testInterest;
    }
    
    @isTest
    static void testGetWatercraftPropertyData_Success() {
        // Get test product
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        
        Test.startTest();
        
        WatercraftPropertyController.WatercraftPropertyData result = 
            WatercraftPropertyController.getWatercraftPropertyData(testProduct.Id);
        
        Test.stopTest();
        
        // Verify data was retrieved
        Assert.isNotNull(result, 'Result should not be null');
        Assert.areEqual(1, result.watercrafts.size(), 'Should have 1 watercraft');
        Assert.areEqual(1, result.engines.size(), 'Should have 1 engine');
        Assert.areEqual(1, result.trailers.size(), 'Should have 1 trailer');
        Assert.areEqual(1, result.drivers.size(), 'Should have 1 driver');
        Assert.areEqual(1, result.coverages.size(), 'Should have 1 coverage');
        Assert.areEqual(1, result.additionalInterests.size(), 'Should have 1 additional interest');
        
        // Verify watercraft data - AutoNumber field should follow WC-XXXX pattern
        Watercraft__c watercraft = result.watercrafts[0];
        Assert.isTrue(watercraft.Name.startsWith('WC-'), 'Watercraft name should follow AutoNumber pattern');
        Assert.areEqual(2020, watercraft.Year__c, 'Year should match');
        Assert.areEqual('Test Manufacturer', watercraft.Manufacturer__c, 'Manufacturer should match');
    }
    
    @isTest
    static void testSaveWatercraftPropertyData_NewRecords() {
        // Get test product
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        
        // Create test data structure
        WatercraftPropertyController.WatercraftPropertyData testData = 
            new WatercraftPropertyController.WatercraftPropertyData();
        
        // Add new watercraft
        testData.watercrafts.add(new Watercraft__c(
            Year__c = 2023,
            Manufacturer__c = 'New Manufacturer',
            Model__c = 'New Model',
            Type__c = 'Bass',
            Risk__c = testProduct.Id
        ));
        
        // Add new driver
        testData.drivers.add(new Driver__c(
            Name__c = 'New Test Driver',
            Birth_Date__c = Date.newInstance(1985, 5, 15),
            Risk__c = testProduct.Id
        ));
        
        String dataJson = JSON.serialize(testData);
        
        Test.startTest();
        
        String result = WatercraftPropertyController.saveWatercraftPropertyData(dataJson);
        
        Test.stopTest();
        
        // Verify save was successful
        Assert.areEqual('Success', result, 'Save should be successful');
        
        // Verify records were created - Query by unique fields instead of AutoNumber name
        List<Watercraft__c> savedWatercrafts = [
            SELECT Id FROM Watercraft__c WHERE Manufacturer__c = 'New Manufacturer' AND Model__c = 'New Model'
        ];
        Assert.areEqual(1, savedWatercrafts.size(), 'New watercraft should be saved');
        
        List<Driver__c> savedDrivers = [
            SELECT Id FROM Driver__c WHERE Name__c = 'New Test Driver'
        ];
        Assert.areEqual(1, savedDrivers.size(), 'New driver should be saved');
    }
    
    @isTest
    static void testDeleteRecord_Success() {
        // Get test watercraft
        Watercraft__c testWatercraft = [SELECT Id FROM Watercraft__c LIMIT 1];
        
        Test.startTest();
        
        String result = WatercraftPropertyController.deleteRecord(testWatercraft.Id);
        
        Test.stopTest();
        
        // Verify deletion was successful
        Assert.areEqual('Success', result, 'Delete should be successful');
        
        // Verify record was deleted
        List<Watercraft__c> remainingWatercrafts = [
            SELECT Id FROM Watercraft__c WHERE Id = :testWatercraft.Id
        ];
        Assert.areEqual(0, remainingWatercrafts.size(), 'Watercraft should be deleted');
    }
    
    @isTest
    static void testGetWatercraftPropertyData_NullInput() {
        // Test with null product ID - should return empty data structure
        Test.startTest();
        
        WatercraftPropertyController.WatercraftPropertyData result = 
            WatercraftPropertyController.getWatercraftPropertyData(null);
        
        Test.stopTest();
        
        // Verify empty data structure is returned
        Assert.isNotNull(result, 'Result should not be null');
        Assert.areEqual(0, result.watercrafts.size(), 'Should have 0 watercrafts for null input');
        Assert.areEqual(0, result.engines.size(), 'Should have 0 engines for null input');
        Assert.areEqual(0, result.trailers.size(), 'Should have 0 trailers for null input');
        Assert.areEqual(0, result.drivers.size(), 'Should have 0 drivers for null input');
        Assert.areEqual(0, result.coverages.size(), 'Should have 0 coverages for null input');
        Assert.areEqual(0, result.additionalInterests.size(), 'Should have 0 additional interests for null input');
    }
    
    @isTest
    static void testSaveWatercraftPropertyData_Exception() {
        // Test with null JSON to force an exception
        Test.startTest();
        
        try {
            WatercraftPropertyController.saveWatercraftPropertyData(null);
            Assert.fail('Should have thrown an exception');
        } catch (Exception e) {
            // Exception should be thrown for null parameter
            Assert.isNotNull(e, 'Exception should be thrown');
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void testSaveWatercraftPropertyData_UpdateExisting() {
        // Get test product and watercraft
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        Watercraft__c testWatercraft = [SELECT Id, Year__c, Manufacturer__c FROM Watercraft__c LIMIT 1];
        
        // Create test data structure with updated watercraft
        WatercraftPropertyController.WatercraftPropertyData testData = 
            new WatercraftPropertyController.WatercraftPropertyData();
        
        // Update existing watercraft
        testWatercraft.Year__c = 2024;
        testWatercraft.Manufacturer__c = 'Updated Manufacturer';
        testData.watercrafts.add(testWatercraft);
        
        String dataJson = JSON.serialize(testData);
        
        Test.startTest();
        
        String result = WatercraftPropertyController.saveWatercraftPropertyData(dataJson);
        
        Test.stopTest();
        
        // Verify save was successful
        Assert.areEqual('Success', result, 'Save should be successful');
        
        // Verify record was updated
        Watercraft__c updatedWatercraft = [
            SELECT Id, Year__c, Manufacturer__c FROM Watercraft__c WHERE Id = :testWatercraft.Id
        ];
        Assert.areEqual(2024, updatedWatercraft.Year__c, 'Year should be updated');
        Assert.areEqual('Updated Manufacturer', updatedWatercraft.Manufacturer__c, 'Manufacturer should be updated');
    }
    
    @isTest
    static void testSaveWatercraftPropertyData_WithComplexData() {
        // Get test product
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        
        // Create test data structure with multiple records
        WatercraftPropertyController.WatercraftPropertyData testData = 
            new WatercraftPropertyController.WatercraftPropertyData();
        
        // Add new watercraft
        Watercraft__c newWatercraft = new Watercraft__c(
            Year__c = 2025,
            Manufacturer__c = 'Complex Test Manufacturer',
            Model__c = 'Complex Test Model',
            Type__c = 'Jet Ski',
            Risk__c = testProduct.Id
        );
        testData.watercrafts.add(newWatercraft);
        
        // Add engine without watercraft reference (will be handled by controller)
        Engine__c newEngine = new Engine__c(
            Engine_Manufacturer__c = 'Complex Engine Manufacturer',
            Engine_Model__c = 'Complex Engine Model',
            Engine_Horsepower__c = 300,
            Risk__c = testProduct.Id
        );
        testData.engines.add(newEngine);
        
        // Add trailer without watercraft reference (will be handled by controller)
        Trailer__c newTrailer = new Trailer__c(
            Trailer_Manufacturer__c = 'Complex Trailer Manufacturer',
            Trailer_Model__c = 'Complex Trailer Model',
            Trailer_Axles__c = '2',
            Risk__c = testProduct.Id
        );
        testData.trailers.add(newTrailer);
        
        // Add watercraft junction
        Watercraft_Junctions__c newJunction = new Watercraft_Junctions__c(
            Liability__c = true,
            Medical_Payments__c = true,
            Risk__c = testProduct.Id
        );
        testData.watercraftJunctions.add(newJunction);
        
        // Add additional interest
        Additional_Interest__c newInterest = new Additional_Interest__c(
            Type__c = 'Mortgagee',
            Address_Street_1__c = '456 Complex St',
            City__c = 'Complex City',
            State__c = 'CA',
            Zip__c = '54321',
            Risk__c = testProduct.Id
        );
        testData.additionalInterests.add(newInterest);
        
        String dataJson = JSON.serialize(testData);
        
        Test.startTest();
        
        String result = WatercraftPropertyController.saveWatercraftPropertyData(dataJson);
        
        Test.stopTest();
        
        // Verify save was successful
        Assert.areEqual('Success', result, 'Save should be successful');
        
        // Verify records were created
        List<Watercraft__c> savedWatercrafts = [
            SELECT Id FROM Watercraft__c WHERE Manufacturer__c = 'Complex Test Manufacturer'
        ];
        Assert.areEqual(1, savedWatercrafts.size(), 'New watercraft should be saved');
        
        List<Engine__c> savedEngines = [
            SELECT Id FROM Engine__c WHERE Engine_Manufacturer__c = 'Complex Engine Manufacturer'
        ];
        Assert.areEqual(1, savedEngines.size(), 'New engine should be saved');
        
        List<Trailer__c> savedTrailers = [
            SELECT Id FROM Trailer__c WHERE Trailer_Manufacturer__c = 'Complex Trailer Manufacturer'
        ];
        Assert.areEqual(1, savedTrailers.size(), 'New trailer should be saved');
        
        List<Watercraft_Junctions__c> savedJunctions = [
            SELECT Id FROM Watercraft_Junctions__c WHERE Liability__c = true AND Risk__c = :testProduct.Id
        ];
        Assert.isTrue(savedJunctions.size() >= 1, 'New watercraft junction should be saved');
        
        List<Additional_Interest__c> savedInterests = [
            SELECT Id FROM Additional_Interest__c WHERE Type__c = 'Mortgagee' AND City__c = 'Complex City'
        ];
        Assert.areEqual(1, savedInterests.size(), 'New additional interest should be saved');
    }
    
    @isTest
    static void testDeleteRecord_Engine() {
        // Get test engine
        Engine__c testEngine = [SELECT Id FROM Engine__c LIMIT 1];
        
        Test.startTest();
        
        String result = WatercraftPropertyController.deleteRecord(testEngine.Id);
        
        Test.stopTest();
        
        // Verify deletion was successful
        Assert.areEqual('Success', result, 'Delete should be successful');
        
        // Verify record was deleted
        List<Engine__c> remainingEngines = [
            SELECT Id FROM Engine__c WHERE Id = :testEngine.Id
        ];
        Assert.areEqual(0, remainingEngines.size(), 'Engine should be deleted');
    }
    
    @isTest
    static void testDeleteRecord_Trailer() {
        // Get test trailer
        Trailer__c testTrailer = [SELECT Id FROM Trailer__c LIMIT 1];
        
        Test.startTest();
        
        String result = WatercraftPropertyController.deleteRecord(testTrailer.Id);
        
        Test.stopTest();
        
        // Verify deletion was successful
        Assert.areEqual('Success', result, 'Delete should be successful');
        
        // Verify record was deleted
        List<Trailer__c> remainingTrailers = [
            SELECT Id FROM Trailer__c WHERE Id = :testTrailer.Id
        ];
        Assert.areEqual(0, remainingTrailers.size(), 'Trailer should be deleted');
    }
    
    @isTest
    static void testDeleteRecord_Driver() {
        // Get test driver
        Driver__c testDriver = [SELECT Id FROM Driver__c LIMIT 1];
        
        Test.startTest();
        
        String result = WatercraftPropertyController.deleteRecord(testDriver.Id);
        
        Test.stopTest();
        
        // Verify deletion was successful
        Assert.areEqual('Success', result, 'Delete should be successful');
        
        // Verify record was deleted
        List<Driver__c> remainingDrivers = [
            SELECT Id FROM Driver__c WHERE Id = :testDriver.Id
        ];
        Assert.areEqual(0, remainingDrivers.size(), 'Driver should be deleted');
    }
    
    @isTest
    static void testDeleteRecord_Coverage() {
        // Get test coverage
        Coverage__c testCoverage = [SELECT Id FROM Coverage__c LIMIT 1];
        
        Test.startTest();
        
        String result = WatercraftPropertyController.deleteRecord(testCoverage.Id);
        
        Test.stopTest();
        
        // Verify deletion was successful
        Assert.areEqual('Success', result, 'Delete should be successful');
        
        // Verify record was deleted
        List<Coverage__c> remainingCoverages = [
            SELECT Id FROM Coverage__c WHERE Id = :testCoverage.Id
        ];
        Assert.areEqual(0, remainingCoverages.size(), 'Coverage should be deleted');
    }
    
    @isTest
    static void testDeleteRecord_AdditionalInterest() {
        // Get test additional interest
        Additional_Interest__c testInterest = [SELECT Id FROM Additional_Interest__c LIMIT 1];
        
        Test.startTest();
        
        String result = WatercraftPropertyController.deleteRecord(testInterest.Id);
        
        Test.stopTest();
        
        // Verify deletion was successful
        Assert.areEqual('Success', result, 'Delete should be successful');
        
        // Verify record was deleted
        List<Additional_Interest__c> remainingInterests = [
            SELECT Id FROM Additional_Interest__c WHERE Id = :testInterest.Id
        ];
        Assert.areEqual(0, remainingInterests.size(), 'Additional Interest should be deleted');
    }
    
    @isTest
    static void testDeleteRecord_WatercraftJunction() {
        // Create test watercraft junction
        Novidea_HPC__Product__c testProduct = [SELECT Id FROM Novidea_HPC__Product__c LIMIT 1];
        Watercraft__c testWatercraft = [SELECT Id FROM Watercraft__c LIMIT 1];
        
        Watercraft_Junctions__c testJunction = new Watercraft_Junctions__c(
            Liability__c = true,
            Medical_Payments__c = true,
            Watercraft__c = testWatercraft.Id,
            Risk__c = testProduct.Id
        );
        insert testJunction;
        
        Test.startTest();
        
        String result = WatercraftPropertyController.deleteRecord(testJunction.Id);
        
        Test.stopTest();
        
        // Verify deletion was successful
        Assert.areEqual('Success', result, 'Delete should be successful');
        
        // Verify record was deleted
        List<Watercraft_Junctions__c> remainingJunctions = [
            SELECT Id FROM Watercraft_Junctions__c WHERE Id = :testJunction.Id
        ];
        Assert.areEqual(0, remainingJunctions.size(), 'Watercraft Junction should be deleted');
    }
    
    @isTest
    static void testDeleteRecord_UnsupportedObjectType() {
        // Create a test account (unsupported object type)
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        
        Test.startTest();
        
        try {
            WatercraftPropertyController.deleteRecord(testAccount.Id);
            Assert.fail('Should have thrown an exception for unsupported object type');
        } catch (Exception e) {
            // Exception should be thrown for unsupported object type
            Assert.isNotNull(e, 'Exception should be thrown for unsupported object type');
            // The exact message may vary, but an exception should be thrown
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetWatercraftPropertyData_Exception() {
        // Test with invalid ID format to force an exception
        Test.startTest();
        
        try {
            WatercraftPropertyController.getWatercraftPropertyData('invalid_id_format');
            Assert.fail('Should have thrown an exception');
        } catch (Exception e) {
            // Exception should be thrown for invalid ID
            Assert.isNotNull(e, 'Exception should be thrown');
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void testWatercraftPropertyData_Constructor() {
        // Test the data wrapper class constructor
        Test.startTest();
        
        WatercraftPropertyController.WatercraftPropertyData data = 
            new WatercraftPropertyController.WatercraftPropertyData();
        
        Test.stopTest();
        
        // Verify all lists are initialized
        Assert.isNotNull(data.watercrafts, 'Watercrafts list should be initialized');
        Assert.isNotNull(data.engines, 'Engines list should be initialized');
        Assert.isNotNull(data.trailers, 'Trailers list should be initialized');
        Assert.isNotNull(data.drivers, 'Drivers list should be initialized');
        Assert.isNotNull(data.coverages, 'Coverages list should be initialized');
        Assert.isNotNull(data.additionalInterests, 'Additional interests list should be initialized');
        Assert.isNotNull(data.watercraftJunctions, 'Watercraft junctions list should be initialized');
        Assert.isNotNull(data.tempWatercraftIdMapping, 'Temp watercraft ID mapping should be initialized');
        
        // Verify all lists are empty
        Assert.areEqual(0, data.watercrafts.size(), 'Watercrafts list should be empty');
        Assert.areEqual(0, data.engines.size(), 'Engines list should be empty');
        Assert.areEqual(0, data.trailers.size(), 'Trailers list should be empty');
        Assert.areEqual(0, data.drivers.size(), 'Drivers list should be empty');
        Assert.areEqual(0, data.coverages.size(), 'Coverages list should be empty');
        Assert.areEqual(0, data.additionalInterests.size(), 'Additional interests list should be empty');
        Assert.areEqual(0, data.watercraftJunctions.size(), 'Watercraft junctions list should be empty');
        Assert.areEqual(0, data.tempWatercraftIdMapping.size(), 'Temp watercraft ID mapping should be empty');
    }
}