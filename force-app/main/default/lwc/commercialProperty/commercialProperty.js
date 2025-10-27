import { LightningElement, api, track, wire } from 'lwc';
import { createRecord, updateRecord, deleteRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';

// Apex imports
import getCommercialPropertyData from '@salesforce/apex/CommercialPropertyController.getCommercialPropertyData';
import saveCommercialPropertyData from '@salesforce/apex/CommercialPropertyController.saveCommercialPropertyData';
import deleteRecordApex from '@salesforce/apex/CommercialPropertyController.deleteRecord';

// Object imports
import ADDITIONAL_COVERAGE_OBJECT from '@salesforce/schema/Additional_Coverages_Endorsements__c';
import ADDITIONAL_INTEREST_OBJECT from '@salesforce/schema/Additional_Interest__c';
import SUBJECTS_INSURANCE_OBJECT from '@salesforce/schema/Subjects_of_Insurance__c';
import LOCATION_ADDRESS_OBJECT from '@salesforce/schema/Location_Address__c';
import SUBLOCATION_OBJECT from '@salesforce/schema/Sublocation__c';

export default class CommercialProperty extends LightningElement {
    @api recordId; // HPC Product record ID
    @track isLoading = false;
    @track error;
    
    // Data arrays for each object type
    @track additionalCoverages = [];
    @track additionalInterests = [];
    @track subjectsOfInsurance = [];
    @track locationAddresses = [];
    @track sublocations = {};  // keyed by Location_Address__c ID
    
    // Object info and field metadata
    @track objectFields = {};
    @track picklistValues = {};
    
    // UI State
    @track openSections = {
        additionalCoverages: false,
        additionalInterests: false,
        subjectsOfInsurance: false,
        locationAddresses: false
    };
    @track openSublocations = {}; // keyed by location address ID

    // Original data for cancel functionality
    originalData = {};
    
    // Validation state
    @track validationErrors = {};
    @track hasValidationErrors = false;

    // Object configurations with complete metadata
    objectConfigs = [
        {
            key: 'additionalCoverages',
            objectName: 'Additional_Coverages_Endorsements__c',
            label: 'Additional Coverages/Endorsements',
            icon: 'standard:coverage',
            fields: ['Form__c', 'Deductible__c', 'Limit__c'],
            requiredFields: [] // Name is autonumber, no required fields for validation
        },
        {
            key: 'additionalInterests',
            objectName: 'Additional_Interest__c',
            label: 'Additional Interest',
            icon: 'standard:person_account',
            fields: ['Type__c', 'Address_Street_1__c', 'Address_Street_2__c', 'Address_City__c', 'Address_State__c', 'Address_Zip__c'],
            requiredFields: ['Type__c'] // Name is autonumber, removed from required fields
        },
        {
            key: 'subjectsOfInsurance',
            objectName: 'Subjects_of_Insurance__c',
            label: 'Subjects of Insurance',
            icon: 'standard:product',
            fields: ['Coverage_Code__c', 'Coinsurance__c', 'Amount_1__c', 'Valuation_1__c', 'Inflation_Guard_Percent1__c', 'Amount_2__c', 'Valuation_2__c', 'Inflation_Guard_Percent2__c', 'Amount_3__c', 'Valuation_3__c', 'Inflation_Guard_Percent3__c', 'Amount_4__c', 'Valuation_4__c', 'Inflation_Guard_Percent4__c'],
            requiredFields: [] // Custom validation logic handles grouped conditional requirements
        },
        {
            key: 'locationAddresses',
            objectName: 'Location_Address__c',
            label: 'Location Address',
            icon: 'standard:location',
            fields: ['Location_Number__c', 'Address_Line_1__c', 'Address_Line_2__c', 'City__c', 'State__c', 'Zip__c', 'County__c'],
            requiredFields: ['Location_Number__c', 'Address_Line_1__c', 'City__c', 'State__c', 'Zip__c'] // Name is autonumber, not included
        }
    ];

    // Wire object info for each object
    @wire(getObjectInfo, { objectApiName: ADDITIONAL_COVERAGE_OBJECT })
    additionalCoverageObjectInfo({ error, data }) {
        if (data) {
            this.objectFields['Additional_Coverages_Endorsements__c'] = data.fields;
        }
    }

    @wire(getObjectInfo, { objectApiName: ADDITIONAL_INTEREST_OBJECT })
    additionalInterestObjectInfo({ error, data }) {
        if (data) {
            this.objectFields['Additional_Interest__c'] = data.fields;
        }
    }

    @wire(getObjectInfo, { objectApiName: SUBJECTS_INSURANCE_OBJECT })
    subjectsInsuranceObjectInfo({ error, data }) {
        if (data) {
            this.objectFields['Subjects_of_Insurance__c'] = data.fields;
        }
    }

    @wire(getObjectInfo, { objectApiName: LOCATION_ADDRESS_OBJECT })
    locationAddressObjectInfo({ error, data }) {
        if (data) {
            this.objectFields['Location_Address__c'] = data.fields;
        }
    }

    @wire(getObjectInfo, { objectApiName: SUBLOCATION_OBJECT })
    sublocationObjectInfo({ error, data }) {
        if (data) {
            this.objectFields['Sublocation__c'] = data.fields;
        }
    }

    connectedCallback() {
        this.loadData();
    }

    async loadData() {
        this.isLoading = true;
        try {
            if (this.recordId) {
                const data = await getCommercialPropertyData({ 
                    productId: this.recordId,
                    cacheBuster: Date.now()
                });
                
                // Use spread syntax to ensure reactivity
                this.additionalCoverages = [...(data.additionalCoverages || [])];
                this.additionalInterests = [...(data.additionalInterests || [])];
                this.subjectsOfInsurance = [...(data.subjectsOfInsurance || [])];
                this.locationAddresses = [...(data.locationAddresses || [])];
                
                // Process sublocations by location - create new object for reactivity
                const newSublocations = {};
                if (data.sublocations) {
                    data.sublocations.forEach(sublocation => {
                        const locationId = sublocation.Location_Address__c;
                        if (!newSublocations[locationId]) {
                            newSublocations[locationId] = [];
                        }
                        newSublocations[locationId].push(sublocation);
                    });
                }
                this.sublocations = newSublocations;
                
                this.updateLocationAddressesWithSublocations();
                
                // Store original data for cancel functionality
                this.storeOriginalData();
            }
        } catch (error) {
            this.error = error;
            this.showToast('Error', 'Failed to load data: ' + error.body?.message || error.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }


    // Section toggle handlers
    handleSectionToggle(event) {
        const sectionName = event.currentTarget.dataset.section;
        this.openSections = {
            ...this.openSections,
            [sectionName]: !this.openSections[sectionName]
        };
    }

    handleSublocationToggle(event) {
        const locationId = event.currentTarget.dataset.locationId;
        this.openSublocations = {
            ...this.openSublocations,
            [locationId]: !this.openSublocations[locationId]
        };
    }

    // Add new record handlers
    handleAddRecord(event) {
        const objectType = event.currentTarget.dataset.objectType;
        const locationId = event.currentTarget.dataset.locationId;
        
        const newRecord = this.createEmptyRecord(objectType, locationId);
        
        switch(objectType) {
            case 'Additional_Coverages_Endorsements__c':
                this.additionalCoverages = [...this.additionalCoverages, newRecord];
                break;
            case 'Additional_Interest__c':
                this.additionalInterests = [...this.additionalInterests, newRecord];
                break;
            case 'Subjects_of_Insurance__c':
                this.subjectsOfInsurance = [...this.subjectsOfInsurance, newRecord];
                break;
            case 'Location_Address__c':
                this.locationAddresses = [...this.locationAddresses, newRecord];
                this.updateLocationAddressesWithSublocations();
                break;
            case 'Sublocation__c':
                if (!this.sublocations[locationId]) {
                    this.sublocations[locationId] = [];
                }
                this.sublocations = {
                    ...this.sublocations,
                    [locationId]: [...this.sublocations[locationId], newRecord]
                };
                this.updateLocationAddressesWithSublocations();
                break;
        }
    }

    createEmptyRecord(objectType, locationId = null) {
        const record = {
            Id: 'temp_' + Date.now() + '_' + Math.random(),
            Risk__c: this.recordId,
            isNew: true,
            Name: this.generatePlaceholderName(objectType)
        };

        if (objectType === 'Sublocation__c' && locationId) {
            record.Location_Address__c = locationId;
        }

        return record;
    }

    generatePlaceholderName(objectType) {
        switch(objectType) {
            case 'Additional_Coverages_Endorsements__c':
                return 'New Coverage';
            case 'Additional_Interest__c':
                return 'New Interest';
            case 'Subjects_of_Insurance__c':
                return 'New Subject';
            case 'Location_Address__c':
                return 'New Location';
            case 'Sublocation__c':
                return 'New Sublocation';
            default:
                return 'New Record';
        }
    }

    // Delete record handlers
    async handleDeleteRecord(event) {
        const recordId = event.currentTarget.dataset.recordId;
        const objectType = event.currentTarget.dataset.objectType;
        const locationId = event.currentTarget.dataset.locationId;

        // Check if this is a saved record (not a temp ID)
        const isStoredRecord = !recordId.startsWith('temp_');
        
        // Show confirmation dialog for stored records
        if (isStoredRecord) {
            const confirmed = await this.showDeleteConfirmation(objectType);
            if (!confirmed) {
                return; // User cancelled
            }
        }

        try {
            if (isStoredRecord) {
                await deleteRecordApex({ recordId: recordId });
            }

            // Remove from local arrays
            switch(objectType) {
                case 'Additional_Coverages_Endorsements__c':
                    this.additionalCoverages = this.additionalCoverages.filter(item => item.Id !== recordId);
                    break;
                case 'Additional_Interest__c':
                    this.additionalInterests = this.additionalInterests.filter(item => item.Id !== recordId);
                    break;
                case 'Subjects_of_Insurance__c':
                    this.subjectsOfInsurance = this.subjectsOfInsurance.filter(item => item.Id !== recordId);
                    break;
                case 'Location_Address__c':
                    this.locationAddresses = this.locationAddresses.filter(item => item.Id !== recordId);
                    // Also remove associated sublocations
                    delete this.sublocations[recordId];
                    this.sublocations = { ...this.sublocations };
                    this.updateLocationAddressesWithSublocations();
                    break;
                case 'Sublocation__c':
                    if (this.sublocations[locationId]) {
                        this.sublocations[locationId] = this.sublocations[locationId].filter(item => item.Id !== recordId);
                        this.sublocations = { ...this.sublocations };
                        this.updateLocationAddressesWithSublocations();
                    }
                    break;
            }

            this.showToast('Success', 'Record deleted successfully', 'success');
        } catch (error) {
            this.showToast('Error', 'Failed to delete record: ' + error.body?.message || error.message, 'error');
        }
    }

    // Field change handlers
    handleFieldChange(event) {
        const fieldName = event.target.dataset.field;
        const recordId = event.target.dataset.recordId;
        const objectType = event.target.dataset.objectType;
        const locationId = event.target.dataset.locationId;
        const value = event.target.type === 'checkbox' ? event.target.checked : event.target.value;

        // Clear validation error for this field when user starts typing
        this.clearFieldValidationError(recordId, objectType, fieldName);

        // Update the record in the appropriate array
        switch(objectType) {
            case 'Additional_Coverages_Endorsements__c':
                this.updateRecordInArray('additionalCoverages', recordId, fieldName, value);
                break;
            case 'Additional_Interest__c':
                this.updateRecordInArray('additionalInterests', recordId, fieldName, value);
                break;
            case 'Subjects_of_Insurance__c':
                this.updateRecordInArray('subjectsOfInsurance', recordId, fieldName, value);
                break;
            case 'Location_Address__c':
                this.updateRecordInArray('locationAddresses', recordId, fieldName, value);
                this.updateLocationAddressesWithSublocations();
                break;
            case 'Sublocation__c':
                this.updateSublocationRecord(locationId, recordId, fieldName, value);
                break;
        }
    }

    updateRecordInArray(arrayName, recordId, fieldName, value) {
        const array = this[arrayName];
        const index = array.findIndex(record => record.Id === recordId);
        if (index !== -1) {
            array[index] = { ...array[index], [fieldName]: value };
            this[arrayName] = [...array];
        }
    }

    updateSublocationRecord(locationId, recordId, fieldName, value) {
        if (this.sublocations[locationId]) {
            const index = this.sublocations[locationId].findIndex(record => record.Id === recordId);
            if (index !== -1) {
                this.sublocations[locationId][index] = { 
                    ...this.sublocations[locationId][index], 
                    [fieldName]: value 
                };
                this.sublocations = { ...this.sublocations };
                this.updateLocationAddressesWithSublocations();
            }
        }
    }

    // Save all changes
    async handleSaveAll() {
        // Validate all records before saving
        if (!this.validateAllRecords()) {
            this.showToast('Validation Error', 'Please fill in all required fields before saving.', 'error');
            return;
        }

        this.isLoading = true;
        try {
            // Store current UI state before save
            const currentOpenSections = { ...this.openSections };
            const currentOpenSublocations = { ...this.openSublocations };
            
            // Prepare data structure for Apex with temp ID mapping
            const { locationAddresses, tempIdMapping } = this.prepareLocationAddressesForSave(this.locationAddresses);
            
            const dataToSave = {
                additionalCoverages: this.prepareRecordsForSave(this.additionalCoverages),
                additionalInterests: this.prepareRecordsForSave(this.additionalInterests),
                subjectsOfInsurance: this.prepareRecordsForSave(this.subjectsOfInsurance),
                locationAddresses: locationAddresses,
                sublocations: this.prepareSublocationsForSave(),
                tempIdMapping: tempIdMapping
            };

            await saveCommercialPropertyData({ dataJson: JSON.stringify(dataToSave) });
            
            this.showToast('Success', 'All records saved successfully', 'success');
            
            // Clear validation errors on successful save
            this.clearValidationErrors();
            
            // Query fresh data from database after save (bypass cache with timestamp)
            const freshData = await getCommercialPropertyData({ 
                productId: this.recordId,
                cacheBuster: Date.now() // Add timestamp to bypass LWC caching
            });
            
            // Update with fresh data from database
            this.additionalCoverages = [...(freshData.additionalCoverages || [])];
            this.additionalInterests = [...(freshData.additionalInterests || [])];
            this.subjectsOfInsurance = [...(freshData.subjectsOfInsurance || [])];
            this.locationAddresses = [...(freshData.locationAddresses || [])];
            
            // Process sublocations by location
            const newSublocations = {};
            if (freshData.sublocations) {
                freshData.sublocations.forEach(sublocation => {
                    const locationId = sublocation.Location_Address__c;
                    if (!newSublocations[locationId]) {
                        newSublocations[locationId] = [];
                    }
                    newSublocations[locationId].push(sublocation);
                });
            }
            this.sublocations = newSublocations;
            
            // Update location addresses with their sublocations
            this.updateLocationAddressesWithSublocations();
            
            // Store fresh data as original data for cancel functionality
            this.storeOriginalData();
            
            // Restore UI state after refresh
            this.openSections = currentOpenSections;
            // For sublocations, we need to map old temp IDs to new real IDs
            this.restoreSubLocationOpenState(currentOpenSublocations);
            
        } catch (error) {
            this.showToast('Error', 'Failed to save records: ' + error.body?.message || error.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    prepareRecordsForSave(records) {
        return records.map(record => {
            const cleanRecord = { ...record };
            // Remove temp ID for new records - check for both temp_ and temp patterns
            if (cleanRecord.Id && (cleanRecord.Id.startsWith('temp_') || cleanRecord.Id.startsWith('temp'))) {
                delete cleanRecord.Id;
            }
            delete cleanRecord.isNew;
            delete cleanRecord.sublocationsData; // Remove computed property
            return cleanRecord;
        });
    }

    prepareLocationAddressesForSave(records) {
        const tempIdMapping = {};
        let newLocationIndex = 0;
        
        const cleanedRecords = records.map(record => {
            const cleanRecord = { ...record };
            
            // Track temp ID mapping for new records
            if (cleanRecord.Id && (cleanRecord.Id.startsWith('temp_') || cleanRecord.Id.startsWith('temp'))) {
                tempIdMapping[cleanRecord.Id] = newLocationIndex;
                newLocationIndex++;
                delete cleanRecord.Id;
            }
            
            delete cleanRecord.isNew;
            delete cleanRecord.sublocationsData; // Remove computed property
            return cleanRecord;
        });
        
        return { locationAddresses: cleanedRecords, tempIdMapping };
    }

    prepareSublocationsForSave() {
        const allSublocations = [];
        Object.keys(this.sublocations).forEach(locationId => {
            const sublocations = this.sublocations[locationId] || [];
            sublocations.forEach(record => {
                const cleanRecord = { ...record };
                
                // Only remove temp ID for new records, preserve real IDs for existing records
                if (cleanRecord.Id && (cleanRecord.Id.startsWith('temp_') || cleanRecord.Id.startsWith('temp'))) {
                    delete cleanRecord.Id;
                }
                
                // Remove UI-specific properties
                delete cleanRecord.isNew;
                delete cleanRecord.sublocationsData;
                
                // Ensure Location_Address__c is properly set
                if (!cleanRecord.Location_Address__c) {
                    cleanRecord.Location_Address__c = locationId;
                }
                
                allSublocations.push(cleanRecord);
            });
        });
        return allSublocations;
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }

    // Utility methods
    getFieldType(objectName, fieldName) {
        const fields = this.objectFields[objectName];
        if (fields && fields[fieldName]) {
            return fields[fieldName].dataType;
        }
        return 'TEXT';
    }

    getFieldLabel(objectName, fieldName) {
        const fields = this.objectFields[objectName];
        if (fields && fields[fieldName]) {
            return fields[fieldName].label;
        }
        return fieldName;
    }

    isFieldRequired(objectName, fieldName) {
        const fields = this.objectFields[objectName];
        if (fields && fields[fieldName]) {
            return fields[fieldName].required;
        }
        return false;
    }

    getPicklistOptions(objectName, fieldName) {
        const fields = this.objectFields[objectName];
        if (fields && fields[fieldName] && fields[fieldName].picklistValues) {
            return fields[fieldName].picklistValues.map(option => ({
                label: option.label,
                value: option.value
            }));
        }
        return [];
    }

    // Getter for Subject of Insurance picklist options
    get subjectOfInsuranceOptions() {
        return [
            { label: 'Building', value: 'Building' },
            { label: 'Business Personal Property', value: 'Business Personal Property' },
            { label: 'Business Income', value: 'Business Income' },
            { label: 'Business Income 12 Mos ALS', value: 'Business Income 12 Mos ALS' },
            { label: 'Business Income w/ EE 12 Mos ALS', value: 'Business Income w/ EE 12 Mos ALS' },
            { label: 'Business Income w/ Extra Expense', value: 'Business Income w/ Extra Expense' },
            { label: 'Business Income w/ Extra Expense ALS', value: 'Business Income w/ Extra Expense ALS' },
            { label: 'Extra Expense', value: 'Extra Expense' },
            { label: 'Outdoor Property', value: 'Outdoor Property' },
            { label: 'Swimming Pool', value: 'Swimming Pool' },
            { label: 'Fence', value: 'Fence' },
            { label: 'Lights', value: 'Lights' },
            { label: 'Electronic Data Processing', value: 'Electronic Data Processing' },
            { label: 'Flood', value: 'Flood' },
            { label: 'Earthquake', value: 'Earthquake' }
        ];
    }

    // Getter for Valuation picklist options
    get valuationOptions() {
        return [
            { label: 'Replacement Cost', value: 'Replacement Cost' },
            { label: 'Actual Cash Value', value: 'Actual Cash Value' },
            { label: 'Guaranteed Replacement Cost', value: 'Guaranteed Replacement Cost' },
            { label: 'Functional Replacement Cost', value: 'Functional Replacement Cost' },
            { label: 'Agreed Amount', value: 'Agreed Amount' }
        ];
    }

    // Getter for Construction Type picklist options
    get constructionTypeOptions() {
        return [
            { label: 'Frame', value: 'Frame' },
            { label: 'Joisted Masonry', value: 'Joisted Masonry' },
            { label: 'Non-Combustible', value: 'Non-Combustible' },
            { label: 'Masonry Non-Combustible', value: 'Masonry Non-Combustible' },
            { label: 'Modified Fire Resistive', value: 'Modified Fire Resistive' },
            { label: 'Fire Resistive', value: 'Fire Resistive' }
        ];
    }

    // Getter for Interest Type picklist options
    get interestOptions() {
        return [
            { label: 'Owner', value: 'Owner' },
            { label: 'Tenant', value: 'Tenant' },
            { label: 'Other', value: 'Other' }
        ];
    }

    // Store original data for cancel functionality
    storeOriginalData() {
        this.originalData = {
            additionalCoverages: JSON.parse(JSON.stringify(this.additionalCoverages)),
            additionalInterests: JSON.parse(JSON.stringify(this.additionalInterests)),
            subjectsOfInsurance: JSON.parse(JSON.stringify(this.subjectsOfInsurance)),
            locationAddresses: JSON.parse(JSON.stringify(this.locationAddresses)),
            sublocations: JSON.parse(JSON.stringify(this.sublocations))
        };
    }
    
    // Cancel changes and revert to original data
    handleCancel() {
        if (this.originalData && Object.keys(this.originalData).length > 0) {
            this.additionalCoverages = JSON.parse(JSON.stringify(this.originalData.additionalCoverages));
            this.additionalInterests = JSON.parse(JSON.stringify(this.originalData.additionalInterests));
            this.subjectsOfInsurance = JSON.parse(JSON.stringify(this.originalData.subjectsOfInsurance));
            this.locationAddresses = JSON.parse(JSON.stringify(this.originalData.locationAddresses));
            this.sublocations = JSON.parse(JSON.stringify(this.originalData.sublocations));
            
            this.updateLocationAddressesWithSublocations();
            
            this.showToast('Info', 'Changes have been cancelled', 'info');
        } else {
            // If no original data, reload from server
            this.loadData();
        }
    }

    // Update location addresses with their sublocations
    updateLocationAddressesWithSublocations() {
        // Create new array to ensure reactivity
        this.locationAddresses = [...this.locationAddresses.map(location => {
            const sublocationsData = [...(this.sublocations[location.Id] || [])].map(sublocation => {
                // Use Name for existing records (autonumber always exists), "New Sublocation" for new records
                const accordionLabel = sublocation.isNew ? 'New Sublocation' : sublocation.Name;
                
                return {
                    ...sublocation,
                    accordionLabel: accordionLabel
                };
            });
            const sublocationCount = sublocationsData.length;
            return {
                ...location,
                sublocationsData: sublocationsData,
                sublocationLabel: `Sublocations (${sublocationCount})`
            };
        })];
    }

    // Restore sublocation open state after save, handling ID changes from temp to real IDs
    restoreSubLocationOpenState(previousOpenSublocations) {
        const newOpenSublocations = {};
        
        // For each location address, check if it was previously open
        this.locationAddresses.forEach(location => {
            // Check if this location (or its temp version) was previously open
            const wasOpen = previousOpenSublocations[location.Id] || 
                           Object.keys(previousOpenSublocations).some(tempId => 
                               tempId.startsWith('temp_') && previousOpenSublocations[tempId]
                           );
            
            if (wasOpen) {
                newOpenSublocations[location.Id] = true;
            }
        });
        
        this.openSublocations = newOpenSublocations;
    }


    // Validation methods
    validateAllRecords() {
        this.clearValidationErrors();
        let isValid = true;

        // Validate each object type
        this.objectConfigs.forEach(config => {
            const records = this[config.key] || [];
            records.forEach(record => {
                // Use custom validation for Subjects of Insurance
                if (config.key === 'subjectsOfInsurance') {
                    if (!this.validateSubjectsOfInsurance(record)) {
                        isValid = false;
                    }
                } else {
                    if (!this.validateRecord(record, config)) {
                        isValid = false;
                    }
                }
            });
        });

        // Validate sublocations
        Object.keys(this.sublocations).forEach(locationId => {
            const sublocations = this.sublocations[locationId] || [];
            sublocations.forEach(sublocation => {
                if (!this.validateSublocation(sublocation)) {
                    isValid = false;
                }
            });
        });

        this.hasValidationErrors = !isValid;
        
        // Apply visual error styling
        if (!isValid) {
            this.applyValidationErrorStyling();
        }
        
        return isValid;
    }

    validateRecord(record, config) {
        let isValid = true;
        const recordKey = `${config.objectName}_${record.Id}`;

        config.requiredFields.forEach(fieldName => {
            const fieldValue = record[fieldName];
            if (!fieldValue || (typeof fieldValue === 'string' && fieldValue.trim() === '')) {
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        return isValid;
    }

    validateSublocation(sublocation) {
        let isValid = true;
        const recordKey = `Sublocation__c_${sublocation.Id}`;
        const requiredFields = [
            'Building_Number__c',
            'Building_Description__c',
            'Interest__c'
        ];

        requiredFields.forEach(fieldName => {
            const fieldValue = sublocation[fieldName];
            if (!fieldValue || (typeof fieldValue === 'string' && fieldValue.trim() === '')) {
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        return isValid;
    }

    // Custom validation for Subjects of Insurance with grouped conditional logic
    validateSubjectsOfInsurance(record) {
        let isValid = true;
        const recordKey = `Subjects_of_Insurance__c_${record.Id}`;

        // Basic Information fields - Always mandatory
        const basicFields = [
            'Coverage_Code__c',
            'Coinsurance__c'
        ];

        // Group 1 fields - Always mandatory
        const group1Fields = [
            'Amount_1__c',
            'Valuation_1__c',
            'Inflation_Guard_Percent1__c'
        ];

        // Group 2 fields
        const group2Fields = [
            'Amount_2__c',
            'Valuation_2__c',
            'Inflation_Guard_Percent2__c'
        ];

        // Group 3 fields  
        const group3Fields = [
            'Amount_3__c',
            'Valuation_3__c',
            'Inflation_Guard_Percent3__c'
        ];

        // Group 4 fields
        const group4Fields = [
            'Amount_4__c',
            'Valuation_4__c',
            'Inflation_Guard_Percent4__c'
        ];

        // Validate Basic Information fields - Always required
        basicFields.forEach(fieldName => {
            const fieldValue = record[fieldName];
            if (!fieldValue || (typeof fieldValue === 'string' && fieldValue.trim() === '')) {
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        // Validate Group 1 - Always required
        group1Fields.forEach(fieldName => {
            const fieldValue = record[fieldName];
            if (!fieldValue || (typeof fieldValue === 'string' && fieldValue.trim() === '')) {
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        // Helper function to check if any field in a group has a value
        const hasAnyValueInGroup = (fields) => {
            return fields.some(fieldName => {
                const fieldValue = record[fieldName];
                return fieldValue && (typeof fieldValue !== 'string' || fieldValue.trim() !== '');
            });
        };

        // Helper function to validate all fields in a group if any has a value
        const validateGroupConditionally = (fields, groupName) => {
            if (hasAnyValueInGroup(fields)) {
                fields.forEach(fieldName => {
                    const fieldValue = record[fieldName];
                    if (!fieldValue || (typeof fieldValue === 'string' && fieldValue.trim() === '')) {
                        this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required when any ${groupName} field is filled`);
                        isValid = false;
                    }
                });
            }
        };

        // Validate conditional groups
        validateGroupConditionally(group2Fields, 'Group 2');
        validateGroupConditionally(group3Fields, 'Group 3');
        validateGroupConditionally(group4Fields, 'Group 4');

        return isValid;
    }

    addValidationError(recordKey, fieldName, message) {
        if (!this.validationErrors[recordKey]) {
            this.validationErrors[recordKey] = {};
        }
        this.validationErrors[recordKey][fieldName] = message;
    }

    clearValidationErrors() {
        this.validationErrors = {};
        this.hasValidationErrors = false;
        this.clearValidationErrorStyling();
    }

    getFieldLabel(fieldName) {
        // Convert API names to user-friendly labels
        const labelMap = {
            'Name': 'Name',
            'Type__c': 'Type',
            'Coverage_Code__c': 'Coverage Code',
            'Coinsurance__c': 'Coinsurance %',
            'Amount_1__c': 'Amount 1',
            'Valuation_1__c': 'Valuation 1',
            'Inflation_Guard_Percent1__c': 'Inflation Guard % 1',
            'Amount_2__c': 'Amount 2',
            'Valuation_2__c': 'Valuation 2',
            'Inflation_Guard_Percent2__c': 'Inflation Guard % 2',
            'Amount_3__c': 'Amount 3',
            'Valuation_3__c': 'Valuation 3',
            'Inflation_Guard_Percent3__c': 'Inflation Guard % 3',
            'Amount_4__c': 'Amount 4',
            'Valuation_4__c': 'Valuation 4',
            'Inflation_Guard_Percent4__c': 'Inflation Guard % 4',
            'Location_Number__c': 'Location Number',
            'Address_Line_1__c': 'Address Line 1',
            'City__c': 'City',
            'State__c': 'State',
            'Zip__c': 'Zip',
            // Sublocation fields
            'Building_Number__c': 'Building #',
            'Building_Description__c': 'Building Description',
            'Interest__c': 'Interest'
        };
        return labelMap[fieldName] || fieldName;
    }

    // Check if a specific field has validation errors
    hasFieldError(recordId, objectType, fieldName) {
        const recordKey = `${objectType}_${recordId}`;
        return this.validationErrors[recordKey] && this.validationErrors[recordKey][fieldName];
    }

    // Get validation error message for a specific field
    getFieldErrorMessage(recordId, objectType, fieldName) {
        const recordKey = `${objectType}_${recordId}`;
        return this.validationErrors[recordKey] && this.validationErrors[recordKey][fieldName];
    }

    // Apply validation error styling using DOM manipulation
    applyValidationErrorStyling() {
        // Clear any existing error styling first
        this.clearValidationErrorStyling();
        
        // Apply error styling to all fields with validation errors
        Object.keys(this.validationErrors).forEach(recordKey => {
            const fieldErrors = this.validationErrors[recordKey];
            Object.keys(fieldErrors).forEach(fieldName => {
                const errorMessage = fieldErrors[fieldName];
                this.applyFieldErrorStyling(recordKey, fieldName, errorMessage);
            });
        });
    }

    // Apply error styling to a specific field
    applyFieldErrorStyling(recordKey, fieldName, errorMessage) {
        // Parse recordKey to get objectType and recordId
        // recordKey format: "ObjectType__c_RecordId" where RecordId might be temp ID with underscores
        // For standard objects: "Location_Address__c_a03XXXXXXX"
        // For temp objects: "Location_Address__c_temp_1234567890_0.123456789"
        
        // Find the object type by looking for the pattern ending with "__c_"
        const objectTypeMatch = recordKey.match(/^(.+__c)_(.+)$/);
        if (!objectTypeMatch) {
            return;
        }
        
        const objectType = objectTypeMatch[1]; // "Location_Address__c"
        const recordId = objectTypeMatch[2];   // "temp_1756978910504_0.7648989223740499"
        
        // Find the input element using data attributes
        const selector = `lightning-input[data-field="${fieldName}"][data-record-id="${recordId}"][data-object-type="${objectType}"], lightning-combobox[data-field="${fieldName}"][data-record-id="${recordId}"][data-object-type="${objectType}"]`;
        const inputElement = this.template.querySelector(selector);
        
        if (inputElement) {
            // Add error class to the input element
            inputElement.classList.add('field-error');
            
            // Add standard SLDS error class
            inputElement.classList.add('slds-has-error');
            
            // Also add to parent container for better targeting
            const parentContainer = inputElement.closest('.slds-col');
            if (parentContainer) {
                parentContainer.classList.add('field-error-container');
                parentContainer.classList.add('slds-has-error');
            }
            
            // Find and add error class to the form element container
            const formElement = inputElement.closest('.slds-form-element');
            if (formElement) {
                formElement.classList.add('slds-has-error');
            }
            
            // Create and insert error message element
            const errorMessageElement = document.createElement('div');
            errorMessageElement.className = 'error-message-field slds-form-element__help';
            errorMessageElement.textContent = errorMessage;
            errorMessageElement.setAttribute('data-error-for', `${recordId}_${fieldName}`);
            
            // Apply field-type specific styling with inline styles (the working approach)
            errorMessageElement.style.color = '#c23934';
            errorMessageElement.style.fontSize = '0.75rem';
            errorMessageElement.style.display = 'block';
            
            if (inputElement.tagName === 'LIGHTNING-INPUT') {
                errorMessageElement.style.marginTop = '-0.75rem';
            } else if (inputElement.tagName === 'LIGHTNING-COMBOBOX') {
                errorMessageElement.style.marginTop = '0';
            } else {
                errorMessageElement.style.marginTop = '-0.25rem';
            }
            
            // Insert error message after the input element
            if (inputElement.nextSibling) {
                inputElement.parentNode.insertBefore(errorMessageElement, inputElement.nextSibling);
            } else {
                inputElement.parentNode.appendChild(errorMessageElement);
            }
        }
    }

    // Clear all validation error styling
    clearValidationErrorStyling() {
        // Remove error classes from all input elements
        const errorInputs = this.template.querySelectorAll('.field-error');
        errorInputs.forEach(input => {
            input.classList.remove('field-error');
            input.classList.remove('slds-has-error');
        });
        
        // Remove error container classes
        const errorContainers = this.template.querySelectorAll('.field-error-container');
        errorContainers.forEach(container => {
            container.classList.remove('field-error-container');
            container.classList.remove('slds-has-error');
        });
        
        // Remove SLDS error classes from form elements
        const formElements = this.template.querySelectorAll('.slds-has-error');
        formElements.forEach(element => {
            element.classList.remove('slds-has-error');
        });
        
        // Remove all error message elements
        const errorMessages = this.template.querySelectorAll('.error-message-field');
        errorMessages.forEach(message => {
            message.remove();
        });
    }

    // Clear validation error for a specific field
    clearFieldValidationError(recordId, objectType, fieldName) {
        // Remove from validation errors object
        const recordKey = `${objectType}_${recordId}`;
        if (this.validationErrors[recordKey] && this.validationErrors[recordKey][fieldName]) {
            delete this.validationErrors[recordKey][fieldName];
            
            // If no more errors for this record, remove the record key
            if (Object.keys(this.validationErrors[recordKey]).length === 0) {
                delete this.validationErrors[recordKey];
            }
        }

        // Remove visual styling for this specific field
        const selector = `lightning-input[data-field="${fieldName}"][data-record-id="${recordId}"][data-object-type="${objectType}"], lightning-combobox[data-field="${fieldName}"][data-record-id="${recordId}"][data-object-type="${objectType}"]`;
        const inputElement = this.template.querySelector(selector);
        
        if (inputElement) {
            inputElement.classList.remove('field-error');
        }

        // Remove error message for this field
        const errorMessage = this.template.querySelector(`[data-error-for="${recordId}_${fieldName}"]`);
        if (errorMessage) {
            errorMessage.remove();
        }

        // Update hasValidationErrors flag
        this.hasValidationErrors = Object.keys(this.validationErrors).length > 0;
    }

    // Getters for record counts in each section
    get additionalCoveragesCount() {
        return this.additionalCoverages ? this.additionalCoverages.length : 0;
    }

    get additionalInterestsCount() {
        return this.additionalInterests ? this.additionalInterests.length : 0;
    }

    get subjectsOfInsuranceCount() {
        return this.subjectsOfInsurance ? this.subjectsOfInsurance.length : 0;
    }

    get locationAddressesCount() {
        return this.locationAddresses ? this.locationAddresses.length : 0;
    }

    // Get total sublocation count across all locations
    get sublocationsCount() {
        let totalCount = 0;
        if (this.sublocations) {
            Object.keys(this.sublocations).forEach(locationId => {
                const sublocations = this.sublocations[locationId] || [];
                totalCount += sublocations.length;
            });
        }
        return totalCount;
    }

    // Get sublocation count for a specific location
    getSublocationCountForLocation(locationId) {
        return this.sublocations && this.sublocations[locationId] ? this.sublocations[locationId].length : 0;
    }

    // Show delete confirmation dialog
    async showDeleteConfirmation(objectType) {
        const objectLabels = {
            'Additional_Coverages_Endorsements__c': 'Additional Coverage/Endorsement',
            'Additional_Interest__c': 'Additional Interest',
            'Subjects_of_Insurance__c': 'Subject of Insurance',
            'Location_Address__c': 'Location Address',
            'Sublocation__c': 'Sublocation'
        };

        const objectLabel = objectLabels[objectType] || 'record';
        
        return new Promise((resolve) => {
            const confirmed = confirm(`Are you sure you want to delete this ${objectLabel}? This action cannot be undone.`);
            resolve(confirmed);
        });
    }

    // Getters for accordion section labels with counts
    get additionalCoveragesLabel() {
        return `Additional Coverages/Endorsements (${this.additionalCoveragesCount})`;
    }

    get additionalInterestsLabel() {
        return `Additional Interests (${this.additionalInterestsCount})`;
    }

    get subjectsOfInsuranceLabel() {
        return `Subjects of Insurance (${this.subjectsOfInsuranceCount})`;
    }

    get locationAddressesLabel() {
        return `Location Addresses (${this.locationAddressesCount})`;
    }

}