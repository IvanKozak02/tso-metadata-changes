public with sharing class WatercraftPropertyController {
    
    @AuraEnabled(cacheable=false)
    public static WatercraftPropertyData getWatercraftPropertyData(String recordId) {
        Id productId = (Id) recordId;
        
        try {
            WatercraftPropertyData data = new WatercraftPropertyData();
            
            // Query Watercrafts (master record)
            data.watercrafts = [
                SELECT Id, Name, Year__c, Manufacturer__c, Model__c, Hull_ID__c, Type__c, Power__c,
                       Hull_Material__c, Hull_Design__c, Length__c, Max_Speed__c, Date_Purchased__c,
                       Valuation__c, Cost_New__c, Present_Value__c, Primary_Berth_City__c,
                       Primary_Berth_State__c, Primary_Berth_Zip__c, Primary_Berth_Summer_Winter__c,
                       Secondary_Berth_City__c, Secondary_Berth_State__c, Secondary_Berth_Zip__c,
                       Secondary_Berth_Summer_Winter__c, Risk__c
                FROM Watercraft__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            // Get Watercraft IDs for child queries
            Set<Id> watercraftIds = new Set<Id>();
            for(Watercraft__c watercraft : data.watercrafts) {
                watercraftIds.add(watercraft.Id);
            }
            
            // Query Engines (child of Watercraft)
            if(!watercraftIds.isEmpty()) {
                data.engines = [
                    SELECT Id, Name, Engine_Year__c, Engine_Manufacturer__c, Engine_Model__c, 
                           Engine_Horsepower__c, Engine_Serial__c, Engine_Fuel__c, 
                           Engine_Cost_New__c, Engine_Present_Value__c, Watercraft__c, Risk__c
                    FROM Engine__c 
                    WHERE Risk__c = :productId
                    ORDER BY CreatedDate
                ];
            } else {
                data.engines = new List<Engine__c>();
            }
            
            // Query Trailers (child of Watercraft)
            if(!watercraftIds.isEmpty()) {
                data.trailers = [
                    SELECT Id, Name, Trailer_Year__c, Trailer_Manufacturer__c, Trailer_Model__c,
                           Trailer_Serial__c, Trailer_Axles__c, Trailer_Capacity_lbs__c,
                           Trailer_Date_Purchased__c, Trailer_Cost__c, Liability__c, Medical_Payments__c,
                           Uninsured_Boaters__c, Underinsured_Boaters__c, Comprehensive__c,
                           Comprehensive_Deductible__c, Collision__c, Collision_Deductible__c,
                           Portable_Accessories__c, Towing_Labor__c, Personal_Effects__c,
                           Hurricane_Haul_Out__c, Watercraft__c, Risk__c
                    FROM Trailer__c 
                    WHERE Risk__c = :productId
                    ORDER BY CreatedDate
                ];
            } else {
                data.trailers = new List<Trailer__c>();
            }
            
            // Query Drivers (independent, linked to Risk)
            data.drivers = [
                SELECT Id, Name__c, Birth_Date__c, License_Permit_Number__c, Drivers_License_State__c,
                       Driver_Excluded__c, Gender__c, Marital_Status__c, Certification_Date__c,
                       Certification_Expiration_Date__c, Risk__c
                FROM Driver__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            
            // Query Coverage (independent, linked to Risk)
            data.coverages = [
                SELECT Id, Name, Liability_CSL__c, Bodily_Injury_Each_Person__c, 
                       Bodily_Injury_Each_Accident__c, Property_Damage__c, Medical_Payments__c,
                       Uninsured_Boaters_Liability_CSL__c, Uninsured_Boaters_BI_Each_Person__c,
                       Uninsured_Boaters_BI_Each_Accident__c, Uninsured_Boaters_Property_Damage__c,
                       PD_Deductible__c, Underinsured_Boaters_Liability_CSL__c,
                       Underinsured_Boaters_BI_Each_Person__c, Underinsured_Boaters_BI_Each_Accident__c,
                       Underinsured_Boaters_Property_Damage__c, Risk__c
                FROM Coverage__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            // Query Additional Interests (independent, linked to Risk)
            data.additionalInterests = [
        SELECT Id, Name, Type__c, Address_Street_1__c, City__c,
            State__c, Zip__c, Ref_Number__c, Watercraft__c, Active__c, Risk__c
                FROM Additional_Interest__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];

            // Query Watercraft Junctions (independent, linked to Risk)
            data.watercraftJunctions = [
                SELECT Id, Name, Liability__c, Medical_Payments__c, Uninsured_Boaters__c,
                       Underinsured_Boaters__c, Comprehensive__c, Comprehensive_Deductible__c,
                       Collision__c, Collision_Deductible__c, Portable_Accessories__c,
                       Towing_Labor__c, Personal_Effects__c, Hurricane_Haul_Out__c,
                       Watercraft__c, Risk__c
                FROM Watercraft_Junctions__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            return data;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving watercraft property data: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String saveWatercraftPropertyData(String dataJson) {
        try {
            System.debug('=== WATERCRAFT SAVE START ===');
            System.debug('Received dataJson length: ' + dataJson.length());
            System.debug('Received dataJson: ' + dataJson);
            
            WatercraftPropertyData data = (WatercraftPropertyData) JSON.deserialize(dataJson, WatercraftPropertyData.class);
            System.debug('Deserialized data successfully');
            System.debug('Data watercrafts count: ' + (data.watercrafts != null ? data.watercrafts.size() : 0));
            System.debug('Data engines count: ' + (data.engines != null ? data.engines.size() : 0));
            System.debug('Data trailers count: ' + (data.trailers != null ? data.trailers.size() : 0));
            
            // Create maps to track temporary IDs to real IDs
            Map<String, Id> tempWatercraftIdToRealIdMap = new Map<String, Id>();
            
            // Collect all temporary watercraft IDs from child records
            Set<String> tempWatercraftIds = new Set<String>();
            
            // Check engines for temp watercraft IDs
            if(data.engines != null) {
                for(Engine__c engine : data.engines) {
                    if(engine.Watercraft__c != null) {
                        String watercraftRef = String.valueOf(engine.Watercraft__c);
                        if(watercraftRef.startsWith('temp_')) {
                            tempWatercraftIds.add(watercraftRef);
                        }
                    }
                }
            }
            
            // Check trailers for temp watercraft IDs
            if(data.trailers != null) {
                for(Trailer__c trailer : data.trailers) {
                    if(trailer.Watercraft__c != null) {
                        String watercraftRef = String.valueOf(trailer.Watercraft__c);
                        if(watercraftRef.startsWith('temp_')) {
                            tempWatercraftIds.add(watercraftRef);
                        }
                    }
                }
            }
            
            // Check additional interests for temp watercraft IDs
            if(data.additionalInterests != null) {
                for(Additional_Interest__c interest : data.additionalInterests) {
                    if(interest.Watercraft__c != null) {
                        String watercraftRef = String.valueOf(interest.Watercraft__c);
                        if(watercraftRef.startsWith('temp_')) {
                            tempWatercraftIds.add(watercraftRef);
                        }
                    }
                }
            }
            
            // Check watercraft junctions for temp watercraft IDs
            if(data.watercraftJunctions != null) {
                for(Watercraft_Junctions__c junction : data.watercraftJunctions) {
                    if(junction.Watercraft__c != null) {
                        String watercraftRef = String.valueOf(junction.Watercraft__c);
                        if(watercraftRef.startsWith('temp_')) {
                            tempWatercraftIds.add(watercraftRef);
                        }
                    }
                }
            }
            
            System.debug('Found temporary watercraft IDs: ' + tempWatercraftIds);
            
            // Save Watercrafts first (master records)
            System.debug('=== PROCESSING WATERCRAFTS ===');
            if(data.watercrafts != null && !data.watercrafts.isEmpty()) {
                System.debug('Processing ' + data.watercrafts.size() + ' watercrafts');
                List<Watercraft__c> newWatercrafts = new List<Watercraft__c>();
                List<Watercraft__c> existingWatercrafts = new List<Watercraft__c>();
                
                for(Integer i = 0; i < data.watercrafts.size(); i++) {
                    Watercraft__c watercraft = data.watercrafts[i];
                    System.debug('Watercraft ' + i + ': ' + JSON.serialize(watercraft));
                    System.debug('Watercraft ' + i + ' Id: ' + watercraft.Id);
                    System.debug('Watercraft ' + i + ' Name: ' + watercraft.Name);
                    
                    if(watercraft.Id == null) {
                        System.debug('Adding watercraft ' + i + ' to newWatercrafts');
                        newWatercrafts.add(watercraft);
                    } else {
                        System.debug('Adding watercraft ' + i + ' to existingWatercrafts');
                        existingWatercrafts.add(watercraft);
                    }
                }
                
                System.debug('New watercrafts count: ' + newWatercrafts.size());
                System.debug('Existing watercrafts count: ' + existingWatercrafts.size());
                
                // Update existing watercrafts
                if(!existingWatercrafts.isEmpty()) {
                    System.debug('=== UPDATING EXISTING WATERCRAFTS ===');
                    System.debug('About to update ' + existingWatercrafts.size() + ' existing watercrafts');
                    
                    for(Integer j = 0; j < existingWatercrafts.size(); j++) {
                        Watercraft__c wc = existingWatercrafts[j];
                        System.debug('Processing existing watercraft ' + j + ': ' + JSON.serialize(wc));
                    }
                    
                    try {
                        update existingWatercrafts;
                        System.debug('Successfully updated existing watercrafts');
                    } catch (Exception updateEx) {
                        System.debug('ERROR updating existing watercrafts: ' + updateEx.getMessage());
                        System.debug('ERROR stack trace: ' + updateEx.getStackTraceString());
                        throw updateEx;
                    }
                }
                
                // Insert new watercrafts and track their IDs
                if(!newWatercrafts.isEmpty()) {
                    System.debug('=== INSERTING NEW WATERCRAFTS ===');
                    System.debug('About to insert ' + newWatercrafts.size() + ' new watercrafts');
                    
                    try {
                        insert newWatercrafts;
                        System.debug('Successfully inserted new watercrafts');
                        
                        // Map temporary IDs to real IDs
                        // Since we have the same number of temp IDs and new watercrafts, map them in order
                        List<String> tempIdsList = new List<String>(tempWatercraftIds);
                        for(Integer i = 0; i < newWatercrafts.size() && i < tempIdsList.size(); i++) {
                            tempWatercraftIdToRealIdMap.put(tempIdsList[i], newWatercrafts[i].Id);
                            System.debug('Mapped temp ID ' + tempIdsList[i] + ' to real ID ' + newWatercrafts[i].Id);
                        }
                    } catch (Exception insertEx) {
                        System.debug('ERROR inserting new watercrafts: ' + insertEx.getMessage());
                        System.debug('ERROR stack trace: ' + insertEx.getStackTraceString());
                        throw insertEx;
                    }
                }
            } else {
                System.debug('No watercrafts to process');
            }
            
            // Save Engines (child records)
            if(data.engines != null && !data.engines.isEmpty()) {
                List<Engine__c> enginesToSave = new List<Engine__c>();
                
                for(Engine__c engine : data.engines) {
                    Engine__c engineToSave = engine.clone(false, true, false, false);
                    
                    // Handle temporary watercraft ID references if needed
                    if(engine.Watercraft__c != null) {
                        String watercraftRef = String.valueOf(engine.Watercraft__c);
                        System.debug('Engine watercraft reference: ' + watercraftRef);
                        if(watercraftRef != null && watercraftRef.startsWith('temp_')) {
                            if(tempWatercraftIdToRealIdMap.containsKey(watercraftRef)) {
                                Id realWatercraftId = tempWatercraftIdToRealIdMap.get(watercraftRef);
                                engineToSave.Watercraft__c = realWatercraftId;
                                System.debug('Mapped engine temp watercraft ID ' + watercraftRef + ' to real ID ' + realWatercraftId);
                            } else {
                                System.debug('WARNING: No mapping found for temp watercraft ID: ' + watercraftRef);
                            }
                        }
                    }
                    
                    enginesToSave.add(engineToSave);
                }
                
                if(!enginesToSave.isEmpty()) {
                    upsert enginesToSave;
                }
            }
            
            // Save Trailers (child records)
            if(data.trailers != null && !data.trailers.isEmpty()) {
                List<Trailer__c> trailersToSave = new List<Trailer__c>();
                
                for(Trailer__c trailer : data.trailers) {
                    Trailer__c trailerToSave = trailer.clone(false, true, false, false);
                    
                    // Handle temporary watercraft ID references if needed
                    if(trailer.Watercraft__c != null) {
                        String watercraftRef = String.valueOf(trailer.Watercraft__c);
                        System.debug('Trailer watercraft reference: ' + watercraftRef);
                        if(watercraftRef != null && watercraftRef.startsWith('temp_')) {
                            if(tempWatercraftIdToRealIdMap.containsKey(watercraftRef)) {
                                Id realWatercraftId = tempWatercraftIdToRealIdMap.get(watercraftRef);
                                trailerToSave.Watercraft__c = realWatercraftId;
                                System.debug('Mapped trailer temp watercraft ID ' + watercraftRef + ' to real ID ' + realWatercraftId);
                            } else {
                                System.debug('WARNING: No mapping found for temp watercraft ID: ' + watercraftRef);
                            }
                        }
                    }
                    
                    trailersToSave.add(trailerToSave);
                }
                
                if(!trailersToSave.isEmpty()) {
                    upsert trailersToSave;
                }
            }
            
            // Save Drivers (independent records)
            if(data.drivers != null && !data.drivers.isEmpty()) {
                upsert data.drivers;
            }
            
            // Save Coverage (independent records)
            if(data.coverages != null && !data.coverages.isEmpty()) {
                upsert data.coverages;
            }
            
            // Save Additional Interests (independent records)
            if(data.additionalInterests != null && !data.additionalInterests.isEmpty()) {
                List<Additional_Interest__c> additionalInterestsToSave = new List<Additional_Interest__c>();
                
                for(Additional_Interest__c interest : data.additionalInterests) {
                    Additional_Interest__c interestToSave = interest.clone(false, true, false, false);
                    
                    // Handle temporary watercraft ID references if needed
                    if(interest.Watercraft__c != null) {
                        String watercraftRef = String.valueOf(interest.Watercraft__c);
                        System.debug('Additional Interest watercraft reference: ' + watercraftRef);
                        if(watercraftRef != null && watercraftRef.startsWith('temp_')) {
                            if(tempWatercraftIdToRealIdMap.containsKey(watercraftRef)) {
                                Id realWatercraftId = tempWatercraftIdToRealIdMap.get(watercraftRef);
                                interestToSave.Watercraft__c = realWatercraftId;
                                System.debug('Mapped additional interest temp watercraft ID ' + watercraftRef + ' to real ID ' + realWatercraftId);
                            } else {
                                System.debug('WARNING: No mapping found for temp watercraft ID: ' + watercraftRef);
                            }
                        }
                    }
                    
                    additionalInterestsToSave.add(interestToSave);
                }
                
                if(!additionalInterestsToSave.isEmpty()) {
                    upsert additionalInterestsToSave;
                }
            }

            // Save Watercraft Junctions (independent records)
            if(data.watercraftJunctions != null && !data.watercraftJunctions.isEmpty()) {
                List<Watercraft_Junctions__c> watercraftJunctionsToSave = new List<Watercraft_Junctions__c>();
                
                for(Watercraft_Junctions__c junction : data.watercraftJunctions) {
                    Watercraft_Junctions__c junctionToSave = junction.clone(false, true, false, false);
                    
                    // Handle temporary watercraft ID references if needed
                    if(junction.Watercraft__c != null) {
                        String watercraftRef = String.valueOf(junction.Watercraft__c);
                        System.debug('Watercraft Junction watercraft reference: ' + watercraftRef);
                        if(watercraftRef != null && watercraftRef.startsWith('temp_')) {
                            if(tempWatercraftIdToRealIdMap.containsKey(watercraftRef)) {
                                Id realWatercraftId = tempWatercraftIdToRealIdMap.get(watercraftRef);
                                junctionToSave.Watercraft__c = realWatercraftId;
                                System.debug('Mapped watercraft junction temp watercraft ID ' + watercraftRef + ' to real ID ' + realWatercraftId);
                            } else {
                                System.debug('WARNING: No mapping found for temp watercraft ID: ' + watercraftRef);
                            }
                        }
                    }
                    
                    watercraftJunctionsToSave.add(junctionToSave);
                }
                
                if(!watercraftJunctionsToSave.isEmpty()) {
                    upsert watercraftJunctionsToSave;
                }
            }
            
            System.debug('=== WATERCRAFT SAVE SUCCESS ===');
            return 'Success';
            
        } catch (Exception e) {
            System.debug('=== WATERCRAFT SAVE ERROR ===');
            System.debug('ERROR message: ' + e.getMessage());
            System.debug('ERROR type: ' + e.getTypeName());
            System.debug('ERROR stack trace: ' + e.getStackTraceString());
            System.debug('ERROR line number: ' + e.getLineNumber());
            throw new AuraHandledException('Error saving watercraft property data: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String deleteRecord(Id recordId) {
        try {
            List<SObject> recordsToDelete = new List<SObject>();
            
            // Determine object type and delete
            String objectType = recordId.getSObjectType().getDescribe().getName();
            
            switch on objectType {
                when 'Watercraft__c' {
                    // First delete all child records that reference this watercraft
                    List<SObject> childRecordsToDelete = new List<SObject>();
                    
                    // Query and delete Engines
                    List<Engine__c> engines = [SELECT Id FROM Engine__c WHERE Watercraft__c = :recordId];
                    childRecordsToDelete.addAll(engines);
                    
                    // Query and delete Trailers
                    List<Trailer__c> trailers = [SELECT Id FROM Trailer__c WHERE Watercraft__c = :recordId];
                    childRecordsToDelete.addAll(trailers);
                    
                    // Query and delete Watercraft Junctions
                    List<Watercraft_Junctions__c> junctions = [SELECT Id FROM Watercraft_Junctions__c WHERE Watercraft__c = :recordId];
                    childRecordsToDelete.addAll(junctions);
                    
                    // Query and delete Additional Interests
                    List<Additional_Interest__c> additionalInterests = [SELECT Id FROM Additional_Interest__c WHERE Watercraft__c = :recordId];
                    childRecordsToDelete.addAll(additionalInterests);
                    
                    // Delete child records first
                    if(!childRecordsToDelete.isEmpty()) {
                        delete childRecordsToDelete;
                    }
                    
                    // Then delete the watercraft record
                    recordsToDelete.add(new Watercraft__c(Id = recordId));
                }
                when 'Engine__c' {
                    recordsToDelete.add(new Engine__c(Id = recordId));
                }
                when 'Trailer__c' {
                    recordsToDelete.add(new Trailer__c(Id = recordId));
                }
                when 'Driver__c' {
                    recordsToDelete.add(new Driver__c(Id = recordId));
                }
                when 'Coverage__c' {
                    recordsToDelete.add(new Coverage__c(Id = recordId));
                }
                when 'Additional_Interest__c' {
                    recordsToDelete.add(new Additional_Interest__c(Id = recordId));
                }
                when 'Watercraft_Junctions__c' {
                    recordsToDelete.add(new Watercraft_Junctions__c(Id = recordId));
                }
                when else {
                    throw new AuraHandledException('Unsupported object type for deletion: ' + objectType);
                }
            }
            
            if(!recordsToDelete.isEmpty()) {
                delete recordsToDelete;
            }
            
            return 'Success';
            
        } catch (Exception e) {
            throw new AuraHandledException('Error deleting record: ' + e.getMessage());
        }
    }
    
    // Data wrapper class for watercraft property data
    public class WatercraftPropertyData {
        @AuraEnabled public List<Watercraft__c> watercrafts { get; set; }
        @AuraEnabled public List<Engine__c> engines { get; set; }
        @AuraEnabled public List<Trailer__c> trailers { get; set; }
        @AuraEnabled public List<Driver__c> drivers { get; set; }
        @AuraEnabled public List<Coverage__c> coverages { get; set; }
        @AuraEnabled public List<Additional_Interest__c> additionalInterests { get; set; }
        @AuraEnabled public List<Watercraft_Junctions__c> watercraftJunctions { get; set; }
        @AuraEnabled public Map<String, Integer> tempWatercraftIdMapping { get; set; }
        
        public WatercraftPropertyData() {
            this.watercrafts = new List<Watercraft__c>();
            this.engines = new List<Engine__c>();
            this.trailers = new List<Trailer__c>();
            this.drivers = new List<Driver__c>();
            this.coverages = new List<Coverage__c>();
            this.additionalInterests = new List<Additional_Interest__c>();
            this.watercraftJunctions = new List<Watercraft_Junctions__c>();
            this.tempWatercraftIdMapping = new Map<String, Integer>();
        }
    }
}