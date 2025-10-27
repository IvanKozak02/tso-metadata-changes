public with sharing class HomeownersPropertyController {
    
    @AuraEnabled(cacheable=false)
    public static HomeownersPropertyData getHomeownersPropertyData(Id productId) {
        try {
            HomeownersPropertyData data = new HomeownersPropertyData();
            
            // Query Location Addresses (master record)
            data.locationAddresses = [
                SELECT Id, Name, Location_Number__c, Address_Line_1__c, Address_Line_2__c, 
                       City__c, State__c, Zip__c, County__c, Risk__c
                FROM Location_Address__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            // Get Location Address IDs for child queries
            Set<Id> locationIds = new Set<Id>();
            for(Location_Address__c loc : data.locationAddresses) {
                locationIds.add(loc.Id);
            }
            
            // Query Underwriting Information (child of Location Address)
            if(!locationIds.isEmpty()) {
                data.underwritingInformation = [
                    SELECT Id, Name, Location_Address__c, Occupancy__c, Roof_Type__c, 
                           Square_Footage__c, Year_Built__c, Swimming_Pool__c, Dogs__c, Risk__c
                    FROM Underwriting_Information__c 
                    WHERE Location_Address__c IN :locationIds
                    ORDER BY CreatedDate
                ];
            } else {
                data.underwritingInformation = new List<Underwriting_Information__c>();
            }
            
            // Get Underwriting Information IDs for child queries
            Set<Id> underwritingIds = new Set<Id>();
            for(Underwriting_Information__c uw : data.underwritingInformation) {
                underwritingIds.add(uw.Id);
            }
            
            // Query Coverage (child of Underwriting Information)
            if(!underwritingIds.isEmpty()) {
                data.coverages = [
                    SELECT Id, Name, Underwriting_Information__c, Limit_1__c,
                           Limit_2__c, Valuation__c, First_Deductible__c,
                           Second_Deductible__c, Third_Deductible__c, Wind_Or_Hail__c, Theft__c,
                           Hurricane__c, Earthquake__c, Calculate_In_Percentage__c, Coverage_Picklist_Value__c,
                           Deductible_1_Type__c, Deductible_2_Type__c, Deductible_3_Type__c,
                           Deductible_Percentage__c, Deductible_Value__c, Risk__c
                    FROM Coverage__c 
                    WHERE Underwriting_Information__c IN :underwritingIds
                    ORDER BY CreatedDate
                ];
                
                // Query Wind Mitigation Details (child of Underwriting Information)
                data.windMitigationDetails = [
                    SELECT Id, Name, Underwriting_Information__c, Building_Code__c, Dwelling_Location__c,
                           Roof_Deck_Attachment__c, Roof_Wall_Connection__c, SWR__c, Wind_Speed_Design__c, Risk__c
                    FROM Wind_Mitigation_Detail__c 
                    WHERE Underwriting_Information__c IN :underwritingIds
                    ORDER BY CreatedDate
                ];
                
                // Query Reconstruction Cost Estimator Details (child of Underwriting Information)
                data.reconstructionCostDetails = [
                    SELECT Id, Name, Underwriting_Information__c, Risk__c, Site_Access__c, Foundation_Shape__c,
                           Avg_Wall_height__c, Quality_Grade__c, Square_Feet__c, Type__c, Total__c,
                           Terrazzo_Percent__c, Marble_Percent__c, Laminate_Percent__c, Vinyl_Percent__c,
                           Tile_Percent__c, Hardwood_Percent__c, Carpet_Percent__c, No_of_Fireplaces__c,
                           Central_Heating_Air__c, Capacity__c, Garage_Type__c, No_of_Half_Baths__c,
                           Half_Baths__c, No_of_Full_Baths__c, Full_Baths__c, No_of_Kitchens__c, Kitchen_Type__c
                    FROM Recontruction_Cost_Estimator_Detail__c 
                    WHERE Underwriting_Information__c IN :underwritingIds
                    ORDER BY CreatedDate
                ];
            } else {
                data.coverages = new List<Coverage__c>();
                data.windMitigationDetails = new List<Wind_Mitigation_Detail__c>();
                data.reconstructionCostDetails = new List<Recontruction_Cost_Estimator_Detail__c>();
            }
            
            // Query Additional Interests (independent, linked to Risk)
            data.additionalInterests = [
                SELECT Id, Name, Type__c, Address_Street_1__c, City__c, 
                       State__c, Zip__c, Risk__c
                FROM Additional_Interest__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            return data;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving homeowners property data: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String saveHomeownersPropertyData(String dataJson) {
        try {
            HomeownersPropertyData data = (HomeownersPropertyData) JSON.deserialize(dataJson, HomeownersPropertyData.class);
            
            // Create maps to track temporary IDs to real IDs
            Map<String, Id> tempLocationIdToRealIdMap = new Map<String, Id>();
            Map<String, Id> tempUnderwritingIdToRealIdMap = new Map<String, Id>();
            
            // Save Location Addresses first (master records)
            if(data.locationAddresses != null && !data.locationAddresses.isEmpty()) {
                List<Location_Address__c> newLocationAddresses = new List<Location_Address__c>();
                List<Location_Address__c> existingLocationAddresses = new List<Location_Address__c>();
                
                for(Location_Address__c loc : data.locationAddresses) {
                    if(loc.Id == null) {
                        newLocationAddresses.add(loc);
                    } else {
                        existingLocationAddresses.add(loc);
                    }
                }
                
                // Update existing locations
                if(!existingLocationAddresses.isEmpty()) {
                    upsert existingLocationAddresses;
                }
                
                // Insert new locations and track their IDs
                if(!newLocationAddresses.isEmpty()) {
                    insert newLocationAddresses;
                    for(Integer i = 0; i < newLocationAddresses.size(); i++) {
                        Location_Address__c loc = newLocationAddresses[i];
                        tempLocationIdToRealIdMap.put('location_index_' + i, loc.Id);
                    }
                }
            }
            
            // Save Underwriting Information (child of Location Address)
            if(data.underwritingInformation != null && !data.underwritingInformation.isEmpty()) {
                List<Underwriting_Information__c> underwritingToSave = new List<Underwriting_Information__c>();
                List<Underwriting_Information__c> newUnderwriting = new List<Underwriting_Information__c>();
                
                for(Underwriting_Information__c uw : data.underwritingInformation) {
                    Underwriting_Information__c uwToSave = uw;
                    
                    // Update location reference if it's a temp ID
                    String locationRef = String.valueOf(uw.Location_Address__c);
                    if(locationRef != null && locationRef.startsWith('temp_') && data.tempLocationIdMapping != null) {
                        Integer locationIndex = data.tempLocationIdMapping.get(locationRef);
                        if(locationIndex != null) {
                            String mappingKey = 'location_index_' + locationIndex;
                            if(tempLocationIdToRealIdMap.containsKey(mappingKey)) {
                                uwToSave.Location_Address__c = tempLocationIdToRealIdMap.get(mappingKey);
                            }
                        }
                    }
                    
                    underwritingToSave.add(uwToSave);
                    if(uw.Id == null) {
                        newUnderwriting.add(uwToSave);
                    }
                }
                
                upsert underwritingToSave;
                
                // Track new underwriting IDs
                for(Integer i = 0; i < newUnderwriting.size(); i++) {
                    Underwriting_Information__c uw = newUnderwriting[i];
                    tempUnderwritingIdToRealIdMap.put('underwriting_index_' + i, uw.Id);
                }
            }
            
            // Save child records of Underwriting Information
            List<SObject> childRecords = new List<SObject>();
            
            // Process Coverage records
            if(data.coverages != null && !data.coverages.isEmpty()) {
                for(Coverage__c coverage : data.coverages) {
                    Coverage__c coverageToSave = coverage;
                    
                    // Update underwriting reference if it's a temp ID
                    String underwritingRef = String.valueOf(coverage.Underwriting_Information__c);
                    if(underwritingRef != null && underwritingRef.startsWith('temp_') && data.tempUnderwritingIdMapping != null) {
                        Integer underwritingIndex = data.tempUnderwritingIdMapping.get(underwritingRef);
                        if(underwritingIndex != null) {
                            String mappingKey = 'underwriting_index_' + underwritingIndex;
                            if(tempUnderwritingIdToRealIdMap.containsKey(mappingKey)) {
                                coverageToSave.Underwriting_Information__c = tempUnderwritingIdToRealIdMap.get(mappingKey);
                            }
                        }
                    }
                    
                    childRecords.add(coverageToSave);
                }
            }
            
            // Process Wind Mitigation Details
            if(data.windMitigationDetails != null && !data.windMitigationDetails.isEmpty()) {
                for(Wind_Mitigation_Detail__c wind : data.windMitigationDetails) {
                    Wind_Mitigation_Detail__c windToSave = wind;
                    
                    // Update underwriting reference if it's a temp ID
                    String underwritingRef = String.valueOf(wind.Underwriting_Information__c);
                    if(underwritingRef != null && underwritingRef.startsWith('temp_') && data.tempUnderwritingIdMapping != null) {
                        Integer underwritingIndex = data.tempUnderwritingIdMapping.get(underwritingRef);
                        if(underwritingIndex != null) {
                            String mappingKey = 'underwriting_index_' + underwritingIndex;
                            if(tempUnderwritingIdToRealIdMap.containsKey(mappingKey)) {
                                windToSave.Underwriting_Information__c = tempUnderwritingIdToRealIdMap.get(mappingKey);
                            }
                        }
                    }
                    
                    childRecords.add(windToSave);
                }
            }
            
            // Process Reconstruction Cost Details
            if(data.reconstructionCostDetails != null && !data.reconstructionCostDetails.isEmpty()) {
                for(Recontruction_Cost_Estimator_Detail__c recon : data.reconstructionCostDetails) {
                    Recontruction_Cost_Estimator_Detail__c reconToSave = recon;
                    
                    // Update underwriting reference if it's a temp ID
                    String underwritingRef = String.valueOf(recon.Underwriting_Information__c);
                    if(underwritingRef != null && underwritingRef.startsWith('temp_') && data.tempUnderwritingIdMapping != null) {
                        Integer underwritingIndex = data.tempUnderwritingIdMapping.get(underwritingRef);
                        if(underwritingIndex != null) {
                            String mappingKey = 'underwriting_index_' + underwritingIndex;
                            if(tempUnderwritingIdToRealIdMap.containsKey(mappingKey)) {
                                reconToSave.Underwriting_Information__c = tempUnderwritingIdToRealIdMap.get(mappingKey);
                            }
                        }
                    }
                    
                    childRecords.add(reconToSave);
                }
            }
            
            // Save all child records
            if(!childRecords.isEmpty()) {
                upsert childRecords;
            }
            
            // Save Additional Interests (independent records)
            if(data.additionalInterests != null && !data.additionalInterests.isEmpty()) {
                upsert data.additionalInterests;
            }
            
            return 'Success';
            
        } catch (Exception e) {
            throw new AuraHandledException('Error saving homeowners property data: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String deleteRecord(Id recordId) {
        try {
            List<SObject> recordsToDelete = new List<SObject>();
            
            // Determine object type and delete
            String objectType = recordId.getSObjectType().getDescribe().getName();
            
            switch on objectType {
                when 'Location_Address__c' {
                    recordsToDelete.add(new Location_Address__c(Id = recordId));
                    // Note: Child records will be automatically deleted due to master-detail relationships
                }
                when 'Underwriting_Information__c' {
                    // First delete all child records that reference this underwriting information
                    List<SObject> childRecordsToDelete = new List<SObject>();
                    
                    // Query and delete Coverage records
                    List<Coverage__c> coverages = [SELECT Id FROM Coverage__c WHERE Underwriting_Information__c = :recordId];
                    childRecordsToDelete.addAll(coverages);
                    
                    // Delete child records first
                    if(!childRecordsToDelete.isEmpty()) {
                        delete childRecordsToDelete;
                    }
                    
                    // Then delete the underwriting information record
                    recordsToDelete.add(new Underwriting_Information__c(Id = recordId));
                }
                when 'Coverage__c' {
                    recordsToDelete.add(new Coverage__c(Id = recordId));
                }
                when 'Wind_Mitigation_Detail__c' {
                    recordsToDelete.add(new Wind_Mitigation_Detail__c(Id = recordId));
                }
                when 'Recontruction_Cost_Estimator_Detail__c' {
                    recordsToDelete.add(new Recontruction_Cost_Estimator_Detail__c(Id = recordId));
                }
                when 'Additional_Interest__c' {
                    recordsToDelete.add(new Additional_Interest__c(Id = recordId));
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
    
    public class HomeownersPropertyData {
        @AuraEnabled public List<Location_Address__c> locationAddresses { get; set; }
        @AuraEnabled public List<Underwriting_Information__c> underwritingInformation { get; set; }
        @AuraEnabled public List<Coverage__c> coverages { get; set; }
        @AuraEnabled public List<Wind_Mitigation_Detail__c> windMitigationDetails { get; set; }
        @AuraEnabled public List<Recontruction_Cost_Estimator_Detail__c> reconstructionCostDetails { get; set; }
        @AuraEnabled public List<Additional_Interest__c> additionalInterests { get; set; }
        @AuraEnabled public Map<String, Integer> tempLocationIdMapping { get; set; }
        @AuraEnabled public Map<String, Integer> tempUnderwritingIdMapping { get; set; }
        
        public HomeownersPropertyData() {
            this.locationAddresses = new List<Location_Address__c>();
            this.underwritingInformation = new List<Underwriting_Information__c>();
            this.coverages = new List<Coverage__c>();
            this.windMitigationDetails = new List<Wind_Mitigation_Detail__c>();
            this.reconstructionCostDetails = new List<Recontruction_Cost_Estimator_Detail__c>();
            this.additionalInterests = new List<Additional_Interest__c>();
            this.tempLocationIdMapping = new Map<String, Integer>();
            this.tempUnderwritingIdMapping = new Map<String, Integer>();
        }
    }
}