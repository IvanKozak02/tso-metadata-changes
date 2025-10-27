public with sharing class CommercialPropertyController {
    
    @AuraEnabled(cacheable=false)
    public static CommercialPropertyData getCommercialPropertyData(Id productId, Long cacheBuster) {
        try {
            CommercialPropertyData data = new CommercialPropertyData();
            
            // Query Additional Coverages/Endorsements
            data.additionalCoverages = [
        SELECT Id, Name, Form__c, Deductible__c,
            Limit__c, Risk__c
                FROM Additional_Coverages_Endorsements__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            // Query Additional Interests
            data.additionalInterests = [
                SELECT Id, Name, Type__c, Address_Street_1__c, City__c, 
                       State__c, Zip__c, Risk__c
                FROM Additional_Interest__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            // Query Subjects of Insurance
            data.subjectsOfInsurance = [
                SELECT Id, Name, Coverage_Code__c, Amount_1__c, Amount_2__c, 
                       Amount_3__c, Amount_4__c, Inflation_Guard_Percent1__c, 
                       Inflation_Guard_Percent2__c, Inflation_Guard_Percent3__c, 
                       Inflation_Guard_Percent4__c, Coinsurance__c, 
                       Valuation_1__c, Valuation_2__c, Valuation_3__c, Valuation_4__c, Risk__c
                FROM Subjects_of_Insurance__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            // Query Location Addresses
            data.locationAddresses = [
                SELECT Id, Name, Location_Number__c, Address_Line_1__c, Address_Line_2__c, 
                       City__c, State__c, Zip__c, County__c, Risk__c
                FROM Location_Address__c 
                WHERE Risk__c = :productId
                ORDER BY CreatedDate
            ];
            
            // Query Sublocations
            Set<Id> locationIds = new Set<Id>();
            for(Location_Address__c loc : data.locationAddresses) {
                locationIds.add(loc.Id);
            }
            
            if(!locationIds.isEmpty()) {
                data.sublocations = [
                    SELECT Id, Name, Location_Address__c, Building_Number__c, Building_Description__c,
                           Year_Built__c, Number_of_Stories__c, Construction_Type__c, Interest__c,
                           Full_Time_Employees__c, Part_Time_Employees__c, Occupied_Area_sq_ft__c, 
                           Open_to_Public_Area_sq_ft__c, Total_Building_Area_sq_ft__c, Sprinkler_Device__c,
                           Any_Area_Leased_to_Others__c, Description_of_Operations__c, Basement__c,
                           Protection_Class__c, Distance_to_Fire_Hydrant_in_Feet__c, Distance_to_Fire_Station__c,
                           Sprinklered__c, Roofing_Material__c, Building_Code_Effectiveness_Grade__c,
                           Total_Number_of_Baths__c, Wiring_Type_Code__c, Fuses_Indicator__c,
                           Circuit_Breakers_Indicator__c, Occupancy_Type_Length__c, Premium_Group__c,
                           Vacant_Percent__c, Number_of_Vacant_Units__c, Construction_Cost__c,
                           Construction_Financed_Description__c, Building_Type_Code__c, Building_Use_Code__c,
                           Full_Occupancy_Date__c, Type_of_Business__c, Fire_District_Name__c,
                           Square_Footage_Occupied__c, Class_Code__c, Rate_Number_Code__c, Rate_Group_Code__c,
                           Rating_Territory__c, Annual_Gross_Receipts_Prior_Year__c, Building_Market_Value__c,
                           Building_Actual_Cash_Value__c, Insurable_Value__c, Purchase_Price_Amount__c,
                           Contents_Market_Value__c, Contents_Actual_Cash_Value__c, Land_Market_Value__c,
                           Improvements_Amount__c, Building_Post_Construction_Value__c, Foundation_Code__c,
                           Exterior_Wall_Construction_Code__c, Roof_Geometry__c, Roof_Wall_Attachment_Code__c,
                           Roof_Deck_Attachment_Code__c, Construction_Building_Number__c, Construction_Phase_Number__c,
                           Housekeeping_Condition_Code__c, Structure_Condition_Code__c, Heating_Unit_Type__c,
                           Means_Off_Ground__c, Number_of_Amps_Electrical_System__c, Roof_Condition_Code__c,
                           Service_Installation_Percent__c, Off_Premises_Operations_Percent__c, Rental_Income__c,
                           Number_of_Swimming_Pools__c, Interest_Code__c, Risk__c, Vaccant__c,
                           Number_of_Families__c, Ground_Floor_Square_Footage__c, Estimated_Replacement_Cost__c,
                           Wiring_Year__c, Roofing_Year__c, Plumbing_Year__c, Heating_Year__c, Other_Improvements__c,
                           Other_Year__c, Date_of_Purchase__c, Death_Date__c, Construction_Began_Date__c,
                           Construction_Estimated_Date_of_Comple__c, Future_Occupancy_Description__c,
                           Franchised_Indicator__c, Number_of_Fire_Extinguishers__c, Fire_Extinguisher_Location__c,
                           Blanket_Rate_Requested_Indicator__c
                    FROM Sublocation__c 
                    WHERE Location_Address__c IN :locationIds
                    ORDER BY Building_Number__c, CreatedDate
                ];
            } else {
                data.sublocations = new List<Sublocation__c>();
            }
            
            return data;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving commercial property data: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String saveCommercialPropertyData(String dataJson) {
        try {
            CommercialPropertyData data = (CommercialPropertyData) JSON.deserialize(dataJson, CommercialPropertyData.class);
            
            // Create a map to track temporary IDs to real IDs for location addresses
            Map<String, Id> tempIdToRealIdMap = new Map<String, Id>();
            
            // First, save all non-dependent records
            List<SObject> firstBatchRecords = new List<SObject>();
            
            if(data.additionalCoverages != null) {
                firstBatchRecords.addAll(data.additionalCoverages);
            }
            
            if(data.additionalInterests != null) {
                firstBatchRecords.addAll(data.additionalInterests);
            }
            
            if(data.subjectsOfInsurance != null) {
                firstBatchRecords.addAll(data.subjectsOfInsurance);
            }
            
            // Save location addresses and track temp ID mappings
            if(data.locationAddresses != null && !data.locationAddresses.isEmpty()) {
                // Separate new and existing location addresses, tracking temp IDs
                List<Location_Address__c> newLocationAddresses = new List<Location_Address__c>();
                List<Location_Address__c> existingLocationAddresses = new List<Location_Address__c>();
                List<String> tempLocationIds = new List<String>();
                
                for(Location_Address__c loc : data.locationAddresses) {
                    if(loc.Id == null) {
                        newLocationAddresses.add(loc);
                        // We need to track which temp ID this location had before we removed it
                        // Since we can't access the original temp ID here, we'll use the order
                    } else {
                        existingLocationAddresses.add(loc);
                    }
                }
                
                // Add existing location addresses to first batch
                firstBatchRecords.addAll(existingLocationAddresses);
                
                // Insert new location addresses separately to get their IDs
                if(!newLocationAddresses.isEmpty()) {
                    insert newLocationAddresses;
                    
                    // Store the mapping for later use with sublocations
                    for(Integer i = 0; i < newLocationAddresses.size(); i++) {
                        Location_Address__c loc = newLocationAddresses[i];
                        tempIdToRealIdMap.put('location_index_' + i, loc.Id);
                    }
                }
            }
            
            // Save first batch of records
            if(!firstBatchRecords.isEmpty()) {
                upsert firstBatchRecords;
            }
            
            // Now handle sublocations with updated location address references
            if(data.sublocations != null && !data.sublocations.isEmpty()) {
                List<Sublocation__c> sublocationsToSave = new List<Sublocation__c>();
                
                for(Sublocation__c sublocation : data.sublocations) {
                    // Don't clone - work with the original object to preserve IDs properly
                    Sublocation__c sublocationToSave = sublocation;
                    
                    // Check if this sublocation references a newly created location (temp ID)
                    String locationRef = sublocation.Location_Address__c;
                    if(locationRef != null && locationRef.startsWith('temp_') && data.tempIdMapping != null) {
                        // Use the temp ID mapping to find the correct new location
                        Integer locationIndex = data.tempIdMapping.get(locationRef);
                        if(locationIndex != null) {
                            String mappingKey = 'location_index_' + locationIndex;
                            if(tempIdToRealIdMap.containsKey(mappingKey)) {
                                sublocationToSave.Location_Address__c = tempIdToRealIdMap.get(mappingKey);
                            }
                        }
                    }
                    
                    sublocationsToSave.add(sublocationToSave);
                }
                
                upsert sublocationsToSave;
            }
            
            return 'Success';
            
        } catch (Exception e) {
            throw new AuraHandledException('Error saving commercial property data: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String deleteRecord(Id recordId) {
        try {
            List<SObject> recordsToDelete = new List<SObject>();
            
            // Determine object type and delete
            String objectType = recordId.getSObjectType().getDescribe().getName();
            
            switch on objectType {
                when 'Additional_Coverages_Endorsements__c' {
                    recordsToDelete.add(new Additional_Coverages_Endorsements__c(Id = recordId));
                }
                when 'Additional_Interest__c' {
                    recordsToDelete.add(new Additional_Interest__c(Id = recordId));
                }
                when 'Subjects_of_Insurance__c' {
                    recordsToDelete.add(new Subjects_of_Insurance__c(Id = recordId));
                }
                when 'Location_Address__c' {
                    recordsToDelete.add(new Location_Address__c(Id = recordId));
                    // Note: Sublocations will be automatically deleted due to master-detail relationship
                }
                when 'Sublocation__c' {
                    recordsToDelete.add(new Sublocation__c(Id = recordId));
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
    
    public class CommercialPropertyData {
        @AuraEnabled public List<Additional_Coverages_Endorsements__c> additionalCoverages { get; set; }
        @AuraEnabled public List<Additional_Interest__c> additionalInterests { get; set; }
        @AuraEnabled public List<Subjects_of_Insurance__c> subjectsOfInsurance { get; set; }
        @AuraEnabled public List<Location_Address__c> locationAddresses { get; set; }
        @AuraEnabled public List<Sublocation__c> sublocations { get; set; }
        @AuraEnabled public Map<String, Integer> tempIdMapping { get; set; }
        
        public CommercialPropertyData() {
            this.additionalCoverages = new List<Additional_Coverages_Endorsements__c>();
            this.additionalInterests = new List<Additional_Interest__c>();
            this.subjectsOfInsurance = new List<Subjects_of_Insurance__c>();
            this.locationAddresses = new List<Location_Address__c>();
            this.sublocations = new List<Sublocation__c>();
            this.tempIdMapping = new Map<String, Integer>();
        }
    }
}