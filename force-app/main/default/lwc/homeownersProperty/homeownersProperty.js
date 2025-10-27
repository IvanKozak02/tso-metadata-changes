import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getHomeownersPropertyData from '@salesforce/apex/HomeownersPropertyController.getHomeownersPropertyData';
import saveHomeownersPropertyData from '@salesforce/apex/HomeownersPropertyController.saveHomeownersPropertyData';
import deleteRecord from '@salesforce/apex/HomeownersPropertyController.deleteRecord';

export default class HomeownersProperty extends LightningElement {
    @track data = {};
    @track isLoading = false;
    @track error;
    
    // Validation state
    @track validationErrors = {};
    @track hasValidationErrors = false;
    
    // Picklist options
    occupancyOptions = [
        { label: 'Owner Occupied', value: 'Owner Occupied' },
        { label: 'Tenant Occupied', value: 'Tenant Occupied' },
        { label: 'Vacant', value: 'Vacant' },
        { label: 'Secondary Home', value: 'Secondary Home' }
    ];
    
    roofTypeOptions = [
        { label: 'Asphalt Shingles', value: 'Asphalt Shingles' },
        { label: 'Metal', value: 'Metal' },
        { label: 'Tile', value: 'Tile' },
        { label: 'Slate', value: 'Slate' }
    ];
    
    valuationOptions = [
        { label: 'ACV', value: 'ACV' },
        { label: 'RCV', value: 'RCV' },
        { label: 'Repair / Replacement Amount', value: 'Repair / Replacement Amount' }
    ];

    // Reconstruction Cost picklist options
    siteAccessOptions = [
        { label: 'Normal', value: 'Normal' },
        { label: 'Island Bridge', value: 'Island Bridge' },
        { label: 'Island Boat', value: 'Island Boat' },
        { label: 'Rural/Remote', value: 'Rural/Remote' }
    ];

    foundationShapeOptions = [
        { label: '4-5 Corners', value: '4-5 Corners' },
        { label: '6-7 Corners', value: '6-7 Corners' },
        { label: '8-10 Corners', value: '8-10 Corners' },
        { label: '11-12 Corners', value: '11-12 Corners' },
        { label: '13+ Corners', value: '13+ Corners' }
    ];

    avgWallHeightOptions = [
        { label: '8 Feet', value: '8 Feet' },
        { label: '9 Feet', value: '9 Feet' },
        { label: '10 Feet', value: '10 Feet' },
        { label: '11 Feet', value: '11 Feet' },
        { label: '12 Feet', value: '12 Feet' },
        { label: '13 Feet', value: '13 Feet' },
        { label: '14 Feet', value: '14 Feet' },
        { label: '15 Feet', value: '15 Feet' },
        { label: '16 Feet', value: '16 Feet' },
        { label: '17 Feet', value: '17 Feet' },
        { label: '18 Feet', value: '18 Feet' },
        { label: '19 Feet', value: '19 Feet' },
        { label: '20 Feet', value: '20 Feet' }
    ];

    qualityGradeOptions = [
        { label: 'Basic', value: 'Basic' },
        { label: 'Builders Grade', value: 'Builders Grade' },
        { label: 'Semi-Custom', value: 'Semi-Custom' },
        { label: 'Custom', value: 'Custom' },
        { label: 'Designer', value: 'Designer' }
    ];

    typeOptions = [
        { label: 'Porch', value: 'Porch' },
        { label: 'Deck', value: 'Deck' },
        { label: 'Patio', value: 'Patio' },
        { label: 'Balcony', value: 'Balcony' }
    ];

    garageTypeOptions = [
        { label: 'Attached', value: 'Attached' },
        { label: 'Detached', value: 'Detached' },
        { label: 'Carport', value: 'Carport' }
    ];

    capacityOptions = [
        { label: '1 Car', value: '1 Car' },
        { label: '2 Car', value: '2 Car' },
        { label: '3 Car', value: '3 Car' },
        { label: '4 Car', value: '4 Car' },
        { label: '5+ Cars', value: '5+ Cars' }
    ];

    kitchenTypeOptions = [
        { label: 'Basic', value: 'Basic' },
        { label: 'Builders Grade', value: 'Builders Grade' },
        { label: 'Semi-Custom', value: 'Semi-Custom' },
        { label: 'Custom', value: 'Custom' },
        { label: 'Designer', value: 'Designer' }
    ];
    
    tempIdCounter = 0;
    _recordId;

    // Original data for cancel functionality
    originalData = {};


    // Accordion labels
    get locationAddressesLabel() {
        const count = this.data.locationAddresses ? this.data.locationAddresses.length : 0;
        return `Location Addresses (${count})`;
    }

    get additionalInterestsLabel() {
        const count = this.data.additionalInterests ? this.data.additionalInterests.length : 0;
        return `Additional Interests (${count})`;
    }

    // Helper methods for accordion titles with fallbacks
    getLocationTitle(location) {
        return location.Name || 'New Location Address';
    }

    getUnderwritingTitle(underwriting) {
        return underwriting.Name || 'New Underwriting Information';
    }

    getCoverageTitle(coverage) {
        return coverage.Name || 'New Coverage';
    }

    getWindMitigationTitle(windMitigation) {
        return windMitigation.Name || 'New Wind Mitigation Detail';
    }

    getReconstructionCostTitle(reconstructionCost) {
        return reconstructionCost.Name || 'New Reconstruction Cost Detail';
    }

    getAdditionalInterestTitle(interest) {
        return interest.Name || 'New Additional Interest';
    }

    // Picklist options
    get occupancyOptions() {
        return [
            { label: 'Owner Occupied', value: 'Owner Occupied' },
            { label: 'Tenant Occupied', value: 'Tenant Occupied' },
            { label: 'Vacant', value: 'Vacant' },
            { label: 'Secondary Home', value: 'Secondary Home' }
        ];
    }

    get roofTypeOptions() {
        return [
            { label: 'Asphalt Shingles', value: 'Asphalt Shingles' },
            { label: 'Metal', value: 'Metal' },
            { label: 'Tile', value: 'Tile' },
            { label: 'Slate', value: 'Slate' },
            { label: 'Wood Shingles', value: 'Wood Shingles' },
            { label: 'Other', value: 'Other' }
        ];
    }

    connectedCallback() {
        this.loadData();
    }

    @api
    get recordId() {
        return this._recordId;
    }
    set recordId(value) {
        this._recordId = value;
        if (value) {
            this.loadData();
        }
    }

    loadData() {
        if (!this.recordId) return;
        
        this.isLoading = true;
        this.error = undefined;
        
        getHomeownersPropertyData({ productId: this.recordId })
            .then(result => {
                this.data = JSON.parse(JSON.stringify(result));
                this.updateLocationAddressesWithChildren();
                this.updateLocationAddressesWithRecordIds();
                this.updateAdditionalInterestsWithRecordIds();
                
                // Store original data for cancel functionality
                this.storeOriginalData();
            })
            .catch(error => {
                this.error = error;
                this.data = {};
            })
            .finally(() => {
                this.isLoading = false;
            });
    }


    updateLocationAddressesWithChildren() {
        if (this.data.locationAddresses) {
            this.data.locationAddresses = this.data.locationAddresses.map((location, index) => {
                const locationWithChildren = { ...location };
                
                // Find underwriting information for this location
                locationWithChildren.underwritingInformation = this.data.underwritingInformation ? 
                    this.data.underwritingInformation.filter(uw => uw.Location_Address__c === location.Id) : [];
                
                // For each underwriting info, find its children
                locationWithChildren.underwritingInformation = locationWithChildren.underwritingInformation.map((uw, uwIndex) => {
                    const uwWithChildren = { ...uw };
                    
                    // Find coverages for this underwriting info
                    uwWithChildren.coverages = this.data.coverages ? 
                        this.data.coverages.filter(coverage => coverage.Underwriting_Information__c === uw.Id) : [];
                    
                    // Find wind mitigation details for this underwriting info
                    uwWithChildren.windMitigationDetails = this.data.windMitigationDetails ? 
                        this.data.windMitigationDetails.filter(wind => wind.Underwriting_Information__c === uw.Id) : [];
                    
                    // Find reconstruction cost details for this underwriting info
                    uwWithChildren.reconstructionCostDetails = this.data.reconstructionCostDetails ? 
                        this.data.reconstructionCostDetails.filter(recon => recon.Underwriting_Information__c === uw.Id) : [];
                    
                    return uwWithChildren;
                });
                
                return locationWithChildren;
            });
        }
    }

    generateTempId() {
        return `temp_${++this.tempIdCounter}`;
    }


    // Location Address handlers

    handleAddLocationAddress() {
        if (!this.data.locationAddresses) {
            this.data.locationAddresses = [];
        }
        
        const newLocation = {
            Id: null,
            Name: '',
            Location_Number__c: '',
            Address_Line_1__c: '',
            Address_Line_2__c: '',
            City__c: '',
            State__c: '',
            Zip__c: '',
            County__c: '',
            Risk__c: this.recordId,
            underwritingInformation: [],
            isNew: true,
            displayName: 'New Location Address'
        };
        
        this.data.locationAddresses.push(newLocation);
        
        // Update record IDs for validation
        this.updateLocationAddressesWithRecordIds();
        this.updateAdditionalInterestsWithRecordIds();
    }

    handleLocationAddressChange(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const fieldName = event.target.dataset.fieldName;
        const value = event.target.value;
        
        // Clear validation error for this field when user starts typing
        const location = this.data.locationAddresses[locationIndex];
        if (location) {
            // Use actual Id or index for new records
            const recordId = location.Id || locationIndex;
            this.clearFieldValidationError(recordId, 'Location_Address__c', fieldName);
        }
        
        this.data.locationAddresses[locationIndex][fieldName] = value;
        
        // Update display name when Name field changes
        if (fieldName === 'Name') {
            this.data.locationAddresses[locationIndex].displayName = value || 'New Location Address';
        }
    }

    handleDeleteLocationAddress(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const location = this.data.locationAddresses[locationIndex];
        
        if (location.Id) {
            this.deleteRecordById(location.Id);
        } else {
            this.data.locationAddresses.splice(locationIndex, 1);
        }
    }

    // Underwriting Information handlers

    handleDeleteUnderwritingInfo(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const underwriting = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex];
        
        if (underwriting.Id) {
            this.deleteRecordById(underwriting.Id);
        } else {
            this.data.locationAddresses[locationIndex].underwritingInformation.splice(underwritingIndex, 1);
        }
    }

    // Coverage handlers
    handleAddCoverage(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const underwriting = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex];
        
        if (!underwriting.coverages) {
            underwriting.coverages = [];
        }
        
        const newCoverage = {
            Id: null,
            Name: '',
            Underwriting_Information__c: underwriting.Id || this.generateTempId(),
            Limit_1__c: null,
            Limit_2__c: null,
            Valuation__c: '',
            First_Deductible__c: null,
            Second_Deductible__c: null,
            Third_Deductible__c: null,
            Coverage_Picklist_Value__c: '',
            Deductible_1_Type__c: '',
            Deductible_2_Type__c: '',
            Deductible_3_Type__c: '',
            Deductible_Percentage__c: null,
            Deductible_Value__c: null,
            Calculate_In_Percentage__c: false,
            Wind_Or_Hail__c: false,
            Theft__c: false,
            Hurricane__c: false,
            Earthquake__c: false,
            Risk__c: this.recordId,
            isNew: true,
            recordIdForValidation: `temp_coverage_${underwriting.coverages.length}`,
            displayName: 'New Coverage'
        };
        
        underwriting.coverages.push(newCoverage);
    }

    handleDeleteCoverage(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const coverageIndex = parseInt(event.target.dataset.coverageIndex, 10);
        const coverage = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].coverages[coverageIndex];
        
        if (coverage.Id) {
            this.deleteRecordById(coverage.Id);
        } else {
            this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].coverages.splice(coverageIndex, 1);
        }
    }

    // Additional Interest handlers
    handleAddAdditionalInterest() {
        if (!this.data.additionalInterests) {
            this.data.additionalInterests = [];
        }
        
        const newInterest = {
            Id: null,
            Name: '',
            Type__c: '',
            Address_Street_1__c: '',
            City__c: '',
            State__c: '',
            Zip__c: '',
            Risk__c: this.recordId,
            isNew: true,
            displayName: 'New Additional Interest'
        };
        
        this.data.additionalInterests.push(newInterest);
    }

    handleAddAdditionalInterest() {
        if (!this.data.additionalInterests) {
            this.data.additionalInterests = [];
        }
        
        const newInterest = {
            Id: null,
            Name: '',
            Type__c: '',
            Address_Street_1__c: '',
            City__c: '',
            State__c: '',
            Zip__c: '',
            Risk__c: this.recordId,
            isNew: true,
            displayName: 'New Additional Interest'
        };
        
        this.data.additionalInterests.push(newInterest);
        
        // Update record IDs for validation
        this.updateLocationAddressesWithRecordIds();
        this.updateAdditionalInterestsWithRecordIds();
    }

    handleAdditionalInterestChange(event) {
        const interestIndex = parseInt(event.target.dataset.interestIndex, 10);
        const fieldName = event.target.dataset.fieldName;
        const value = event.target.value;
        
        // Clear validation error for this field when user starts typing
        const interest = this.data.additionalInterests[interestIndex];
        if (interest) {
            // Use actual Id or index for new records
            const recordId = interest.Id || interestIndex;
            this.clearFieldValidationError(recordId, 'Additional_Interest__c', fieldName);
        }
        
        this.data.additionalInterests[interestIndex][fieldName] = value;
        
        // Update display name when Name field changes
        if (fieldName === 'Name') {
            this.data.additionalInterests[interestIndex].displayName = value || 'New Additional Interest';
        }
    }

    handleDeleteAdditionalInterest(event) {
        const interestIndex = parseInt(event.target.dataset.interestIndex, 10);
        const interest = this.data.additionalInterests[interestIndex];
        
        if (interest.Id) {
            this.deleteRecordById(interest.Id);
        } else {
            this.data.additionalInterests.splice(interestIndex, 1);
        }
    }

    // Underwriting Information handlers
    handleAddUnderwritingInfo(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const location = this.data.locationAddresses[locationIndex];
        
        if (!location.underwritingInformation) {
            location.underwritingInformation = [];
        }
        
        const underwritingIndex = location.underwritingInformation.length; // Index of the new underwriting (before adding)
        const tempId = `temp_underwriting_${locationIndex}_${underwritingIndex}`;
        const newUnderwriting = {
            Id: null,
            Name: '',
            Location_Address__c: location.Id || this.generateTempId(),
            Occupancy__c: '',
            Roof_Type__c: '',
            Square_Footage__c: null,
            Year_Built__c: null,
            Swimming_Pool__c: false,
            Dogs__c: false,
            Risk__c: this.recordId,
            coverages: [],
            windMitigationDetails: [],
            reconstructionCostDetails: [],
            isNew: true,
            tempId: tempId, // Use tempId for accordion name
            recordIdForValidation: tempId, // Keep for validation
            displayName: 'New Underwriting Information'
        };
        
        location.underwritingInformation.push(newUnderwriting);
        
        // Force reactivity by reassigning the entire data object
        this.data = { ...this.data };
        
        // Update record IDs for validation (including the new underwriting)
        console.log('Before updating record IDs - new underwriting:', newUnderwriting);
        this.updateLocationAddressesWithRecordIds();
        this.updateAdditionalInterestsWithRecordIds();
        console.log('After updating record IDs - location data:', this.data.locationAddresses[locationIndex]);
        
        // Auto-expand the newly added underwriting information accordion and its nested accordions
        this.autoExpandUnderwritingAccordions(locationIndex, underwritingIndex);
    }

    // Method to auto-expand accordions for newly added underwriting information
    autoExpandUnderwritingAccordions(locationIndex, underwritingIndex) {
        // Generate the temp ID that matches the recordIdForValidation pattern
        const tempId = `temp_underwriting_${locationIndex}_${underwritingIndex}`;
        
        console.log('Auto-expanding accordions for tempId:', tempId);
        
        // Use multiple attempts with increasing delays to ensure DOM is updated
        const attemptExpansion = (attempt = 1, maxAttempts = 5) => {
            setTimeout(() => {
                console.log(`Expansion attempt ${attempt} for tempId:`, tempId);
                
                // Debug: Check the current data state
                console.log('Current data.locationAddresses:', this.data.locationAddresses);
                if (this.data.locationAddresses && this.data.locationAddresses[locationIndex]) {
                    console.log(`Location ${locationIndex} underwriting info:`, this.data.locationAddresses[locationIndex].underwritingInformation);
                    if (this.data.locationAddresses[locationIndex].underwritingInformation) {
                        this.data.locationAddresses[locationIndex].underwritingInformation.forEach((uw, idx) => {
                            console.log(`Underwriting ${idx}: Id=${uw.Id}, tempId=${uw.tempId}, recordIdForValidation=${uw.recordIdForValidation}, Name=${uw.Name}`);
                        });
                    }
                }
                
                // Find the main underwriting accordion (the one containing underwriting sections)
                const underwritingAccordions = this.template.querySelectorAll('lightning-accordion');
                console.log('Found accordions:', underwritingAccordions.length);
                
                let foundUnderwritingSection = false;
                
                underwritingAccordions.forEach((accordion, index) => {
                    // Check if this accordion contains underwriting sections
                    const allSections = accordion.querySelectorAll('lightning-accordion-section');
                    const underwritingSections = accordion.querySelectorAll('lightning-accordion-section[name*="temp_underwriting"]');
                    const specificSection = accordion.querySelector(`lightning-accordion-section[name="${tempId}"]`);
                    
                    console.log(`Accordion ${index}:`);
                    console.log(`  - Total sections: ${allSections.length}`);
                    console.log(`  - Underwriting sections: ${underwritingSections.length}`);
                    console.log(`  - Has specific section ${tempId}: ${!!specificSection}`);
                    
                    // Debug: Log all section names in this accordion
                    allSections.forEach((section, sectionIndex) => {
                        const sectionName = section.getAttribute('name');
                        console.log(`    Section ${sectionIndex}: name="${sectionName}"`);
                    });
                    
                    if (specificSection) {
                        foundUnderwritingSection = true;
                        // This is the main underwriting accordion, expand the new section
                        let currentActive = accordion.getAttribute('active-section-name') || '';
                        let activeSections = currentActive ? currentActive.split(',') : [];
                        
                        if (!activeSections.includes(tempId)) {
                            activeSections.push(tempId);
                            accordion.setAttribute('active-section-name', activeSections.join(','));
                            console.log('Successfully expanded main underwriting section:', tempId);
                        }
                    } else {
                        // Check if this is a nested accordion (contains coverage, windMitigation, etc.)
                        const nestedSections = accordion.querySelectorAll('lightning-accordion-section[name="coverage"], lightning-accordion-section[name="windMitigation"], lightning-accordion-section[name="reconstructionCost"]');
                        
                        if (nestedSections.length > 0) {
                            // This is a nested accordion, expand all child sections
                            accordion.setAttribute('active-section-name', 'coverage,windMitigation,reconstructionCost');
                            console.log('Expanded nested accordion sections');
                        }
                    }
                });
                
                // If we haven't found the underwriting section yet and we have attempts left, try again
                if (!foundUnderwritingSection && attempt < maxAttempts) {
                    console.log(`Underwriting section not found yet, retrying in ${attempt * 500}ms...`);
                    attemptExpansion(attempt + 1, maxAttempts);
                } else if (!foundUnderwritingSection) {
                    console.log('Failed to find underwriting section after all attempts');
                } else {
                    console.log('Successfully found and expanded underwriting section');
                }
            }, attempt * 500); // Increasing delay: 500ms, 1000ms, 1500ms, etc.
        };
        
        // Start the expansion attempts
        attemptExpansion();
    }

    handleUnderwritingInfoChange(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const fieldName = event.target.dataset.fieldName;
        const value = event.target.type === 'checkbox' ? event.target.checked : event.target.value;
        
        // Clear validation error for this field when user starts typing
        const underwriting = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex];
        if (underwriting) {
            this.clearFieldValidationError(underwriting.recordIdForValidation || underwriting.Id, 'Underwriting_Information__c', fieldName);
        }
        
        this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex][fieldName] = value;
        
        // Update display name when Name field changes
        if (fieldName === 'Name') {
            this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].displayName = value || 'New Underwriting Information';
        }
    }

    handleDeleteUnderwritingInfo(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const underwriting = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex];
        
        if (underwriting.Id) {
            this.deleteRecordById(underwriting.Id, 'Underwriting_Information__c');
        }
        
        this.data.locationAddresses[locationIndex].underwritingInformation.splice(underwritingIndex, 1);
    }

    // Coverage handlers

    handleCoverageChange(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const coverageIndex = parseInt(event.target.dataset.coverageIndex, 10);
        const fieldName = event.target.dataset.fieldName;
        const value = event.target.type === 'checkbox' || event.target.type === 'toggle' ? event.target.checked : event.target.value;
        
        const coverage = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].coverages[coverageIndex];
        coverage[fieldName] = value;
        
        // Handle Calculate In Percentage toggle - clear the opposite field when toggled
        if (fieldName === 'Calculate_In_Percentage__c') {
            if (value) {
                // Toggle is ON - clear Deductible Value and keep Deductible Percentage
                coverage.Deductible_Value__c = null;
            } else {
                // Toggle is OFF - clear Deductible Percentage and keep Deductible Value
                coverage.Deductible_Percentage__c = null;
            }
        }
        
        // Update display name when Name field changes
        if (fieldName === 'Name') {
            coverage.displayName = value || 'New Coverage';
        }

        // Validate deductible amount fields for proper format and limits
        const deductibleFields = ['First_Deductible__c', 'Second_Deductible__c', 'Third_Deductible__c', 'Deductible_Value__c'];
        if (deductibleFields.includes(fieldName)) {
            const validationResult = this.validateDeductibleAmount(value, fieldName);
            const recordKey = `Coverage__c_${coverage.Id || `temp_coverage_${coverageIndex}`}`;
            
            if (!validationResult.isValid) {
                // Add validation error
                this.addValidationError(recordKey, fieldName, validationResult.message);
                this.hasValidationErrors = true;
                
                // Apply error styling immediately
                setTimeout(() => {
                    this.applyFieldErrorStyling(recordKey, fieldName, validationResult.message);
                }, 100);
                
                return; // Don't clear validation errors if validation failed
            }
        }
        
        // Clear validation errors for this field
        this.clearFieldValidationError(coverage.Id || `temp_coverage_${coverageIndex}`, 'Coverage__c', fieldName);
    }

    handleDeleteCoverage(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const coverageIndex = parseInt(event.target.dataset.coverageIndex, 10);
        const coverage = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].coverages[coverageIndex];
        
        if (coverage.Id) {
            this.deleteRecordById(coverage.Id, 'Coverage__c');
        }
        
        this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].coverages.splice(coverageIndex, 1);
    }

    // Wind Mitigation handlers
    handleAddWindMitigation(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const underwriting = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex];
        
        if (!underwriting.windMitigationDetails) {
            underwriting.windMitigationDetails = [];
        }
        
        const newWindMitigation = {
            Id: null,
            Name: '',
            Underwriting_Information__c: underwriting.Id || this.generateTempId(),
            Building_Code__c: '',
            Dwelling_Location__c: '',
            Roof_Deck_Attachment__c: '',
            Roof_Wall_Connection__c: '',
            SWR__c: '',
            Wind_Speed_Design__c: '',
            Risk__c: this.recordId,
            isNew: true,
            recordIdForValidation: `temp_wind_${underwriting.windMitigationDetails.length}`,
            displayName: 'New Wind Mitigation Detail'
        };
        
        underwriting.windMitigationDetails.push(newWindMitigation);
    }

    handleWindMitigationChange(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const windMitigationIndex = parseInt(event.target.dataset.windMitigationIndex, 10);
        const fieldName = event.target.dataset.fieldName;
        const value = event.target.type === 'checkbox' ? event.target.checked : event.target.value;
        
        // Clear validation error for this field when user starts typing
        const windMitigation = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].windMitigationDetails[windMitigationIndex];
        if (windMitigation) {
            this.clearFieldValidationError(windMitigation.recordIdForValidation || windMitigation.Id, 'Wind_Mitigation_Detail__c', fieldName);
        }
        
        this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].windMitigationDetails[windMitigationIndex][fieldName] = value;
        
        // Update display name when Name field changes
        if (fieldName === 'Name') {
            this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].windMitigationDetails[windMitigationIndex].displayName = value || 'New Wind Mitigation Detail';
        }
    }

    handleDeleteWindMitigation(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const windMitigationIndex = parseInt(event.target.dataset.windMitigationIndex, 10);
        const windMitigation = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].windMitigationDetails[windMitigationIndex];
        
        if (windMitigation.Id) {
            this.deleteRecordById(windMitigation.Id, 'Wind_Mitigation_Detail__c');
        }
        
        this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].windMitigationDetails.splice(windMitigationIndex, 1);
    }

    // Reconstruction Cost handlers
    handleAddReconstructionCost(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const underwriting = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex];
        
        if (!underwriting.reconstructionCostDetails) {
            underwriting.reconstructionCostDetails = [];
        }
        
        const newReconstructionCost = {
            Id: null,
            Name: '',
            Underwriting_Information__c: underwriting.Id || this.generateTempId(),
            Site_Access__c: '',
            Foundation_Shape__c: '',
            Avg_Wall_height__c: null,
            Quality_Grade__c: '',
            Square_Feet__c: null,
            Type__c: '',
            Total__c: null,
            Kitchen_Type__c: '',
            No_of_Kitchens__c: null,
            Full_Baths__c: '',
            No_of_Full_Baths__c: null,
            Half_Baths__c: '',
            No_of_Half_Baths__c: null,
            Garage_Type__c: '',
            Capacity__c: '',
            Central_Heating_Air__c: false,
            No_of_Fireplaces__c: null,
            Carpet_Percent__c: null,
            Hardwood_Percent__c: null,
            Tile_Percent__c: null,
            Vinyl_Percent__c: null,
            Laminate_Percent__c: null,
            Marble_Percent__c: null,
            Terrazzo_Percent__c: null,
            Risk__c: this.recordId,
            isNew: true,
            recordIdForValidation: `temp_recon_${underwriting.reconstructionCostDetails.length}`,
            displayName: 'New Reconstruction Cost Detail'
        };
        
        underwriting.reconstructionCostDetails.push(newReconstructionCost);
    }

    handleReconstructionCostChange(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const reconstructionCostIndex = parseInt(event.target.dataset.reconstructionCostIndex, 10);
        const fieldName = event.target.dataset.fieldName;
        const value = event.target.type === 'checkbox' ? event.target.checked : event.target.value;
        
        // Clear validation error for this field when user starts typing
        const reconstructionCost = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].reconstructionCostDetails[reconstructionCostIndex];
        if (reconstructionCost) {
            this.clearFieldValidationError(reconstructionCost.recordIdForValidation || reconstructionCost.Id, 'Recontruction_Cost_Estimator_Detail__c', fieldName);
        }
        
        this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].reconstructionCostDetails[reconstructionCostIndex][fieldName] = value;
        
        // Update display name when Name field changes
        if (fieldName === 'Name') {
            this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].reconstructionCostDetails[reconstructionCostIndex].displayName = value || 'New Reconstruction Cost Detail';
        }
    }

    handleDeleteReconstructionCost(event) {
        const locationIndex = parseInt(event.target.dataset.locationIndex, 10);
        const underwritingIndex = parseInt(event.target.dataset.underwritingIndex, 10);
        const reconstructionCostIndex = parseInt(event.target.dataset.reconstructionCostIndex, 10);
        const reconstructionCost = this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].reconstructionCostDetails[reconstructionCostIndex];
        
        if (reconstructionCost.Id) {
            this.deleteRecordById(reconstructionCost.Id, 'Recontruction_Cost_Estimator_Detail__c');
        }
        
        this.data.locationAddresses[locationIndex].underwritingInformation[underwritingIndex].reconstructionCostDetails.splice(reconstructionCostIndex, 1);
    }

    // Cancel functionality
    // Store original data for cancel functionality
    storeOriginalData() {
        this.originalData = {
            locationAddresses: JSON.parse(JSON.stringify(this.data.locationAddresses || [])),
            additionalInterests: JSON.parse(JSON.stringify(this.data.additionalInterests || [])),
            underwritingInformation: JSON.parse(JSON.stringify(this.data.underwritingInformation || [])),
            coverages: JSON.parse(JSON.stringify(this.data.coverages || [])),
            windMitigationDetails: JSON.parse(JSON.stringify(this.data.windMitigationDetails || [])),
            reconstructionCostDetails: JSON.parse(JSON.stringify(this.data.reconstructionCostDetails || []))
        };
    }

    // Cancel changes and revert to original data
    handleCancel() {
        if (this.originalData && Object.keys(this.originalData).length > 0) {
            // Restore original data
            this.data = {
                ...this.data,
                locationAddresses: JSON.parse(JSON.stringify(this.originalData.locationAddresses)),
                additionalInterests: JSON.parse(JSON.stringify(this.originalData.additionalInterests)),
                underwritingInformation: JSON.parse(JSON.stringify(this.originalData.underwritingInformation)),
                coverages: JSON.parse(JSON.stringify(this.originalData.coverages)),
                windMitigationDetails: JSON.parse(JSON.stringify(this.originalData.windMitigationDetails)),
                reconstructionCostDetails: JSON.parse(JSON.stringify(this.originalData.reconstructionCostDetails))
            };
            
            // Rebuild the nested structure and update record IDs
            this.updateLocationAddressesWithChildren();
            this.updateLocationAddressesWithRecordIds();
            this.updateAdditionalInterestsWithRecordIds();
            
            // Clear any validation errors
            this.clearValidationErrors();
            
            this.showToast('Info', 'Changes have been cancelled', 'info');
        } else {
            // If no original data, reload from server
            this.loadData();
        }
    }

    // Save functionality

    prepareDataForSave() {
        const dataToSave = {
            locationAddresses: [],
            underwritingInformation: [],
            coverages: [],
            windMitigationDetails: [],
            reconstructionCostDetails: [],
            additionalInterests: [],
            tempLocationIdMapping: {},
            tempUnderwritingIdMapping: {}
        };

        let locationIndex = 0;
        let underwritingIndex = 0;
        let newLocationIndex = 0;
        let newUnderwritingIndex = 0;

        if (this.data.locationAddresses) {
            this.data.locationAddresses.forEach(location => {
                const locationCopy = { ...location };
                delete locationCopy.underwritingInformation;
                delete locationCopy.isNew;
                delete locationCopy.recordIdForValidation;
                
                // For new locations, set up temp ID mapping
                let locationTempId = null;
                if (location.isNew || (location.Id && location.Id.toString().startsWith('temp_'))) {
                    locationTempId = `temp_location_${newLocationIndex}`;
                    locationCopy.Id = null;
                    dataToSave.tempLocationIdMapping[locationTempId] = newLocationIndex;
                    newLocationIndex++;
                }
                
                dataToSave.locationAddresses.push(locationCopy);

                if (location.underwritingInformation) {
                    location.underwritingInformation.forEach(uw => {
                        const uwCopy = { ...uw };
                        delete uwCopy.coverages;
                        delete uwCopy.windMitigationDetails;
                        delete uwCopy.reconstructionCostDetails;
                        delete uwCopy.isNew;
                        delete uwCopy.tempId;
                        delete uwCopy.recordIdForValidation;
                        
                        // Handle parent-child relationship for Location Address
                        if (locationTempId) {
                            // This underwriting belongs to a new location
                            uwCopy.Location_Address__c = locationTempId;
                        }
                        
                        // Set up temp ID for new underwriting records
                        let underwritingTempId = null;
                        if (uw.isNew || (uw.Id && uw.Id.toString().startsWith('temp_'))) {
                            underwritingTempId = `temp_underwriting_${newUnderwritingIndex}`;
                            uwCopy.Id = null;
                            dataToSave.tempUnderwritingIdMapping[underwritingTempId] = newUnderwritingIndex;
                            newUnderwritingIndex++;
                        }
                        
                        dataToSave.underwritingInformation.push(uwCopy);

                        if (uw.coverages) {
                            uw.coverages.forEach(coverage => {
                                const coverageCopy = { ...coverage };
                                delete coverageCopy.isNew;
                                
                                // Handle parent-child relationship for Underwriting Information
                                if (underwritingTempId) {
                                    // This coverage belongs to a new underwriting record
                                    coverageCopy.Underwriting_Information__c = underwritingTempId;
                                }
                                
                                // Set Id to null for new records
                                if (coverage.isNew || (coverage.Id && coverage.Id.toString().startsWith('temp_'))) {
                                    coverageCopy.Id = null;
                                }
                                
                                dataToSave.coverages.push(coverageCopy);
                            });
                        }

                        if (uw.windMitigationDetails) {
                            uw.windMitigationDetails.forEach(wind => {
                                const windCopy = { ...wind };
                                delete windCopy.isNew;
                                
                                // Handle parent-child relationship for Underwriting Information
                                if (underwritingTempId) {
                                    // This wind mitigation belongs to a new underwriting record
                                    windCopy.Underwriting_Information__c = underwritingTempId;
                                }
                                
                                // Set Id to null for new records
                                if (wind.isNew || (wind.Id && wind.Id.toString().startsWith('temp_'))) {
                                    windCopy.Id = null;
                                }
                                
                                dataToSave.windMitigationDetails.push(windCopy);
                            });
                        }

                        if (uw.reconstructionCostDetails) {
                            uw.reconstructionCostDetails.forEach(recon => {
                                const reconCopy = { ...recon };
                                delete reconCopy.isNew;
                                
                                // Handle parent-child relationship for Underwriting Information
                                if (underwritingTempId) {
                                    // This reconstruction cost belongs to a new underwriting record
                                    reconCopy.Underwriting_Information__c = underwritingTempId;
                                }
                                
                                // Set Id to null for new records
                                if (recon.isNew || (recon.Id && recon.Id.toString().startsWith('temp_'))) {
                                    reconCopy.Id = null;
                                }
                                
                                dataToSave.reconstructionCostDetails.push(reconCopy);
                            });
                        }

                        underwritingIndex++;
                    });
                }

                locationIndex++;
            });
        }

        // Handle Additional Interests
        if (this.data.additionalInterests) {
            this.data.additionalInterests.forEach(interest => {
                const interestCopy = { ...interest };
                delete interestCopy.isNew;
                delete interestCopy.recordIdForValidation;
                
                // Set Id to null for new records
                if (interest.isNew || (interest.Id && interest.Id.toString().startsWith('temp_'))) {
                    interestCopy.Id = null;
                }
                
                dataToSave.additionalInterests.push(interestCopy);
            });
        }

        return dataToSave;
    }

    // Delete functionality
    deleteRecordById(recordId) {
        this.isLoading = true;
        
        deleteRecord({ recordId })
            .then(() => {
                this.showToast('Success', 'Record deleted successfully', 'success');
                this.loadData();
            })
            .catch(error => {
                this.showToast('Error', 'Error deleting record: ' + error.body.message, 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title,
            message,
            variant
        });
        this.dispatchEvent(event);
    }

    // Save functionality
    handleSave() {
        // Validate form before saving
        if (!this.validateForm()) {
            this.showToast('Error', 'Please fix validation errors before saving', 'error');
            return;
        }

        this.isLoading = true;
        
        try {
            const dataToSave = this.prepareDataForSave();
            
            // Debug: Check the data structure
            console.log('=== SAVE DATA STRUCTURE ===');
            console.log('Location Addresses:', dataToSave.locationAddresses?.length || 0);
            console.log('Underwriting Information:', dataToSave.underwritingInformation?.length || 0);
            console.log('Coverages:', dataToSave.coverages?.length || 0);
            console.log('Wind Mitigation Details:', dataToSave.windMitigationDetails?.length || 0);
            console.log('Reconstruction Cost Details:', dataToSave.reconstructionCostDetails?.length || 0);
            console.log('Additional Interests:', dataToSave.additionalInterests?.length || 0);
            console.log('=== TEMP ID MAPPINGS ===');
            console.log('Temp Location ID Mapping:', dataToSave.tempLocationIdMapping);
            console.log('Temp Underwriting ID Mapping:', dataToSave.tempUnderwritingIdMapping);
            
            // Debug: Show sample records
            if (dataToSave.underwritingInformation?.length > 0) {
                console.log('Sample Underwriting Record:', dataToSave.underwritingInformation[0]);
            }
            if (dataToSave.coverages?.length > 0) {
                console.log('Sample Coverage Record:', dataToSave.coverages[0]);
            }
            
            // Check for any remaining temp IDs in actual Id fields
            const allRecords = [
                ...(dataToSave.locationAddresses || []),
                ...(dataToSave.underwritingInformation || []),
                ...(dataToSave.coverages || []),
                ...(dataToSave.windMitigationDetails || []),
                ...(dataToSave.reconstructionCostDetails || []),
                ...(dataToSave.additionalInterests || [])
            ];
            
            allRecords.forEach((record, idx) => {
                if (record.Id && record.Id.toString().startsWith('temp_')) {
                    console.error(`ERROR: Record ${idx} still has temp ID in Id field:`, record.Id);
                }
            });
            
            const dataJson = JSON.stringify(dataToSave);
            
            saveHomeownersPropertyData({ dataJson })
                .then(() => {
                    this.showToast('Success', 'Homeowners property data saved successfully', 'success');
                    this.clearValidationErrors();
                    this.loadData(); // This will call storeOriginalData() automatically
                })
                .catch(error => {
                    this.showToast('Error', 'Error saving data: ' + error.body.message, 'error');
                })
                .finally(() => {
                    this.isLoading = false;
                });
        } catch (error) {
            this.showToast('Error', 'Error preparing data for save: ' + error.message, 'error');
            this.isLoading = false;
        }
    }

    // Validation Methods (from commercial property)
    validateForm() {
        this.clearValidationErrors();
        let isValid = true;

        console.log('validateForm - starting validation');
        console.log('validateForm - locationAddresses:', this.data.locationAddresses);
        console.log('validateForm - additionalInterests:', this.data.additionalInterests);

        // Validate Location Addresses
        if (this.data.locationAddresses) {
            this.data.locationAddresses.forEach((location, locationIndex) => {
                console.log('validateForm - validating location:', location, 'at index:', locationIndex);
                if (!this.validateLocationAddress(location, locationIndex)) {
                    isValid = false;
                }
                
                // Validate nested Underwriting Information
                if (location.underwritingInformation) {
                    location.underwritingInformation.forEach((underwriting, underwritingIndex) => {
                        if (!this.validateUnderwritingInformation(underwriting, locationIndex, underwritingIndex)) {
                            isValid = false;
                        }
                        
                        // Validate nested Coverage
                        if (underwriting.coverages) {
                            underwriting.coverages.forEach((coverage, coverageIndex) => {
                                if (!this.validateCoverage(coverage, locationIndex, underwritingIndex, coverageIndex)) {
                                    isValid = false;
                                }
                            });
                        }
                        
                        // Validate nested Wind Mitigation Details
                        if (underwriting.windMitigationDetails) {
                            underwriting.windMitigationDetails.forEach((windMitigation, windMitigationIndex) => {
                                if (!this.validateWindMitigationDetail(windMitigation, locationIndex, underwritingIndex, windMitigationIndex)) {
                                    isValid = false;
                                }
                            });
                        }
                        
                        // Validate nested Reconstruction Cost Details
                        if (underwriting.reconstructionCostDetails) {
                            underwriting.reconstructionCostDetails.forEach((reconstructionCost, reconstructionCostIndex) => {
                                if (!this.validateReconstructionCostDetail(reconstructionCost, locationIndex, underwritingIndex, reconstructionCostIndex)) {
                                    isValid = false;
                                }
                            });
                        }
                    });
                }
            });
        }

        // Validate Additional Interests
        if (this.data.additionalInterests) {
            this.data.additionalInterests.forEach((interest, index) => {
                console.log('validateForm - validating interest:', interest, 'at index:', index);
                if (!this.validateAdditionalInterest(interest, index)) {
                    isValid = false;
                }
            });
        }

        // Validate Percentage Fields across all objects
        if (!this.validatePercentageFields()) {
            isValid = false;
        }

        this.hasValidationErrors = !isValid;
        
        // Apply visual error styling with a slight delay to ensure DOM is updated
        if (!isValid) {
            // Use setTimeout to ensure the template has been updated
            setTimeout(() => {
                this.applyValidationErrorStyling();
            }, 100);
        }
        
        return isValid;
    }

    validateLocationAddress(location, locationIndex) {
        let isValid = true;
        // Use index for new records (Id is null) or actual Id for existing records
        const recordId = location.Id || `temp_${locationIndex}`;
        const recordKey = `Location_Address__c_${recordId}`;
        
        console.log('validateLocationAddress - location:', location, 'locationIndex:', locationIndex, 'recordKey:', recordKey);
        
        // Required fields
        const requiredFields = ['Name', 'Location_Number__c', 'Address_Line_1__c', 'City__c', 'State__c', 'Zip__c'];
        
        requiredFields.forEach(fieldName => {
            const fieldValue = location[fieldName];
            console.log(`validateLocationAddress - checking field ${fieldName}:`, fieldValue);
            if (!fieldValue || fieldValue.toString().trim() === '') {
                console.log(`validateLocationAddress - field ${fieldName} is invalid, adding error`);
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        console.log('validateLocationAddress - result:', isValid);
        return isValid;
    }

    validateAdditionalInterest(interest, interestIndex) {
        let isValid = true;
        // Use index for new records (Id is null) or actual Id for existing records
        const recordId = interest.Id || `temp_${interestIndex}`;
        const recordKey = `Additional_Interest__c_${recordId}`;
        
        console.log('validateAdditionalInterest - interest:', interest, 'interestIndex:', interestIndex, 'recordKey:', recordKey);
        
        // Required fields
        const requiredFields = ['Name', 'Type__c'];
        
        requiredFields.forEach(fieldName => {
            const fieldValue = interest[fieldName];
            console.log(`validateAdditionalInterest - checking field ${fieldName}:`, fieldValue);
            if (!fieldValue || fieldValue.toString().trim() === '') {
                console.log(`validateAdditionalInterest - field ${fieldName} is invalid, adding error`);
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        console.log('validateAdditionalInterest - result:', isValid);
        return isValid;
    }

    validateUnderwritingInformation(underwriting, locationIndex, underwritingIndex) {
        let isValid = true;
        const recordId = underwriting.Id || `temp_underwriting_${locationIndex}_${underwritingIndex}`;
        const recordKey = `Underwriting_Information__c_${recordId}`;
        
        // Required fields
        const requiredFields = ['Name'];
        
        requiredFields.forEach(fieldName => {
            const fieldValue = underwriting[fieldName];
            if (!fieldValue || fieldValue.toString().trim() === '') {
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        return isValid;
    }

    validateCoverage(coverage, locationIndex, underwritingIndex, coverageIndex) {
        let isValid = true;
        const recordId = coverage.Id || `temp_coverage_${coverageIndex}`;
        const recordKey = `Coverage__c_${recordId}`;
        
        // Required fields
        const requiredFields = ['Name'];
        
        requiredFields.forEach(fieldName => {
            const fieldValue = coverage[fieldName];
            if (!fieldValue || fieldValue.toString().trim() === '') {
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        return isValid;
    }

    validateWindMitigationDetail(windMitigation, locationIndex, underwritingIndex, windMitigationIndex) {
        let isValid = true;
        const recordId = windMitigation.Id || `temp_wind_${windMitigationIndex}`;
        const recordKey = `Wind_Mitigation_Detail__c_${recordId}`;
        
        // Required fields
        const requiredFields = ['Name'];
        
        requiredFields.forEach(fieldName => {
            const fieldValue = windMitigation[fieldName];
            if (!fieldValue || fieldValue.toString().trim() === '') {
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        return isValid;
    }

    validateReconstructionCostDetail(reconstructionCost, locationIndex, underwritingIndex, reconstructionCostIndex) {
        let isValid = true;
        const recordId = reconstructionCost.Id || `temp_recon_${reconstructionCostIndex}`;
        const recordKey = `Recontruction_Cost_Estimator_Detail__c_${recordId}`;
        
        // Required fields
        const requiredFields = ['Name'];
        
        requiredFields.forEach(fieldName => {
            const fieldValue = reconstructionCost[fieldName];
            if (!fieldValue || fieldValue.toString().trim() === '') {
                this.addValidationError(recordKey, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                isValid = false;
            }
        });

        return isValid;
    }

    validatePercentageFields() {
        let isValid = true;
        
        // Check Coverage percentage fields
        if (this.data.locationAddresses) {
            this.data.locationAddresses.forEach((location, locationIndex) => {
                if (location.underwritingInformation) {
                    location.underwritingInformation.forEach((uw, underwritingIndex) => {
                        if (uw.coverages) {
                            uw.coverages.forEach((coverage, coverageIndex) => {
                                const recordId = coverage.Id || `temp_coverage_${coverageIndex}`;
                                const recordKey = `Coverage__c_${recordId}`;
                                
                                // Validate Deductible_Percentage__c (0-100)
                                if (coverage.Deductible_Percentage__c !== null && coverage.Deductible_Percentage__c !== undefined) {
                                    const percentage = parseFloat(coverage.Deductible_Percentage__c);
                                    if (isNaN(percentage) || percentage < 0 || percentage > 100) {
                                        this.addValidationError(recordKey, 'Deductible_Percentage__c', 'Deductible Percentage must be between 0 and 100');
                                        isValid = false;
                                    }
                                }
                            });
                        }
                        
                        // Check Reconstruction Cost percentage fields
                        if (uw.reconstructionCostDetails) {
                            uw.reconstructionCostDetails.forEach((recon, reconIndex) => {
                                const recordId = recon.Id || `temp_recon_${reconIndex}`;
                                const recordKey = `Recontruction_Cost_Estimator_Detail__c_${recordId}`;
                                
                                const percentageFields = [
                                    'Carpet_Percent__c', 'Hardwood_Percent__c', 'Tile_Percent__c', 
                                    'Vinyl_Percent__c', 'Laminate_Percent__c', 'Marble_Percent__c', 'Terrazzo_Percent__c'
                                ];
                                
                                percentageFields.forEach(fieldName => {
                                    if (recon[fieldName] !== null && recon[fieldName] !== undefined) {
                                        const percentage = parseFloat(recon[fieldName]);
                                        if (isNaN(percentage) || percentage < 0 || percentage > 100) {
                                            const fieldLabel = this.getFieldLabel(fieldName);
                                            this.addValidationError(recordKey, fieldName, `${fieldLabel} must be between 0 and 100`);
                                            isValid = false;
                                        }
                                    }
                                });
                            });
                        }
                    });
                }
            });
        }
        
        return isValid;
    }

    // Validate deductible amount fields based on actual database field specifications
    validateDeductibleAmount(value, fieldName) {
        if (!value || value === null || value === undefined || value === '') {
            return { isValid: true, message: '' };
        }

        const stringValue = value.toString();
        
        // Check for valid number format
        const numberValue = parseFloat(stringValue);
        if (isNaN(numberValue)) {
            return { 
                isValid: false, 
                message: `${this.getFieldLabel(fieldName)} must be a valid number` 
            };
        }

        // Check for negative values
        if (numberValue < 0) {
            return { 
                isValid: false, 
                message: `${this.getFieldLabel(fieldName)} cannot be negative` 
            };
        }

        // Database field specifications from metadata
        const fieldSpecs = {
            'First_Deductible__c': { precision: 9, scale: 0, maxValue: 999999999 },
            'Second_Deductible__c': { precision: 9, scale: 0, maxValue: 999999999 },
            'Third_Deductible__c': { precision: 9, scale: 0, maxValue: 999999999 },
            'Deductible_Value__c': { precision: 5, scale: 0, maxValue: 99999 }
        };

        const fieldSpec = fieldSpecs[fieldName];
        if (!fieldSpec) {
            return { isValid: true, message: '' }; // Unknown field, skip validation
        }

        // Check for maximum value based on database precision
        if (numberValue > fieldSpec.maxValue) {
            const formattedMax = fieldSpec.maxValue.toLocaleString();
            return { 
                isValid: false, 
                message: `${this.getFieldLabel(fieldName)} cannot exceed $${formattedMax}` 
            };
        }

        // Check decimal places based on database scale
        const decimalPart = stringValue.split('.')[1];
        if (decimalPart && decimalPart.length > fieldSpec.scale) {
            if (fieldSpec.scale === 0) {
                return { 
                    isValid: false, 
                    message: `${this.getFieldLabel(fieldName)} must be a whole number (no decimal places)` 
                };
            } else {
                return { 
                    isValid: false, 
                    message: `${this.getFieldLabel(fieldName)} cannot have more than ${fieldSpec.scale} decimal places` 
                };
            }
        }

        // Check total digits (precision validation)
        const totalDigits = stringValue.replace(/[.-]/g, '').length;
        if (totalDigits > fieldSpec.precision) {
            return { 
                isValid: false, 
                message: `${this.getFieldLabel(fieldName)} cannot exceed ${fieldSpec.precision} digits total` 
            };
        }

        return { isValid: true, message: '' };
    }

    addValidationError(recordKey, fieldName, message) {
        console.log('addValidationError - recordKey:', recordKey, 'fieldName:', fieldName, 'message:', message);
        if (!this.validationErrors[recordKey]) {
            this.validationErrors[recordKey] = {};
        }
        this.validationErrors[recordKey][fieldName] = message;
        console.log('addValidationError - validationErrors after:', this.validationErrors);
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
            'Location_Number__c': 'Location Number',
            'Address_Line_1__c': 'Address Line 1',
            'City__c': 'City',
            'State__c': 'State',
            'Zip__c': 'Zip',
            'Type__c': 'Interest Type',
            'Deductible_Percentage__c': 'Deductible Percentage',
            'First_Deductible__c': 'First Deductible Amount',
            'Second_Deductible__c': 'Second Deductible Amount',
            'Third_Deductible__c': 'Third Deductible Amount',
            'Deductible_Value__c': 'Deductible Value',
            'Carpet_Percent__c': 'Carpet Percentage',
            'Hardwood_Percent__c': 'Hardwood Percentage',
            'Tile_Percent__c': 'Tile Percentage',
            'Vinyl_Percent__c': 'Vinyl Percentage',
            'Laminate_Percent__c': 'Laminate Percentage',
            'Marble_Percent__c': 'Marble Percentage',
            'Terrazzo_Percent__c': 'Terrazzo Percentage'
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

    // Apply error styling to a specific field (matching commercial property approach)
    applyFieldErrorStyling(recordKey, fieldName, errorMessage) {
        // Parse recordKey to get objectType and recordId
        // recordKey format: "ObjectType__c_RecordId" where RecordId might be temp ID
        const objectTypeMatch = recordKey.match(/^(.+__c)_(.+)$/);
        if (!objectTypeMatch) {
            console.error('Invalid recordKey format:', recordKey);
            return;
        }
        
        const objectType = objectTypeMatch[1]; // "Location_Address__c" or "Additional_Interest__c"
        const recordId = objectTypeMatch[2];   // actual ID or "temp_0"
        
        console.log('applyFieldErrorStyling - recordKey:', recordKey, 'fieldName:', fieldName, 'objectType:', objectType, 'recordId:', recordId);
        
        // Find the input element using the same data attributes as commercial property
        const selector = `lightning-input[data-field="${fieldName}"][data-record-id="${recordId}"][data-object-type="${objectType}"], lightning-combobox[data-field="${fieldName}"][data-record-id="${recordId}"][data-object-type="${objectType}"]`;
        const inputElement = this.template.querySelector(selector);
        
        console.log('applyFieldErrorStyling - selector:', selector);
        console.log('applyFieldErrorStyling - found element:', inputElement);
        
        if (inputElement) {
            // Add error class to the input element (same as commercial property)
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
            
            // Create and insert error message element (same as commercial property)
            const errorMessageElement = document.createElement('div');
            errorMessageElement.className = 'error-message-field slds-form-element__help';
            errorMessageElement.textContent = errorMessage;
            errorMessageElement.setAttribute('data-error-for', `${recordId}_${fieldName}`);
            
            // Apply field-type specific styling with inline styles (the working approach from commercial property)
            errorMessageElement.style.color = '#c23934';
            errorMessageElement.style.fontSize = '0.75rem';
            errorMessageElement.style.display = 'block';
            
            if (inputElement.tagName === 'LIGHTNING-INPUT') {
                errorMessageElement.style.marginTop = '0.25rem';
            } else if (inputElement.tagName === 'LIGHTNING-COMBOBOX') {
                errorMessageElement.style.marginTop = '0.25rem';
            } else {
                errorMessageElement.style.marginTop = '0.25rem';
            }
            
            // Insert error message after the input element
            if (inputElement.nextSibling) {
                inputElement.parentNode.insertBefore(errorMessageElement, inputElement.nextSibling);
            } else {
                inputElement.parentNode.appendChild(errorMessageElement);
            }
        } else {
            console.warn('Could not find input element with selector:', selector);
        }
    }


    // Clear all validation error styling (matching commercial property)
    clearValidationErrorStyling() {
        // Remove error classes from all input elements
        const errorInputs = this.template.querySelectorAll('.field-error');
        errorInputs.forEach(input => {
            input.classList.remove('field-error');
            input.classList.remove('slds-has-error');
        });
        
        // Remove error classes from parent containers
        const errorContainers = this.template.querySelectorAll('.field-error-container');
        errorContainers.forEach(container => {
            container.classList.remove('field-error-container');
            container.classList.remove('slds-has-error');
        });
        
        // Remove error classes from form elements
        const formElements = this.template.querySelectorAll('.slds-form-element.slds-has-error');
        formElements.forEach(formElement => {
            formElement.classList.remove('slds-has-error');
        });
        
        // Remove all error messages
        const errorMessages = this.template.querySelectorAll('.error-message-field');
        errorMessages.forEach(message => {
            message.remove();
        });
    }

    // Clear validation error for a specific field
    clearFieldValidationError(recordId, objectType, fieldName) {
        // Handle both actual IDs and temp IDs for new records
        const possibleRecordKeys = [
            `${objectType}_${recordId}`,
            `${objectType}_temp_${recordId}` // for when recordId is actually an index
        ];
        
        // Try to find and remove from validation errors object
        possibleRecordKeys.forEach(recordKey => {
            if (this.validationErrors[recordKey] && this.validationErrors[recordKey][fieldName]) {
                delete this.validationErrors[recordKey][fieldName];
                
                // If no more errors for this record, remove the record key
                if (Object.keys(this.validationErrors[recordKey]).length === 0) {
                    delete this.validationErrors[recordKey];
                }
            }
        });

        // Remove visual styling for this specific field (commercial property approach)
        const selector = `lightning-input[data-field="${fieldName}"][data-record-id="${recordId}"][data-object-type="${objectType}"], lightning-combobox[data-field="${fieldName}"][data-record-id="${recordId}"][data-object-type="${objectType}"]`;
        const inputElements = this.template.querySelectorAll(selector);
        
        inputElements.forEach(inputElement => {
            inputElement.classList.remove('field-error');
            inputElement.classList.remove('slds-has-error');
            
            // Remove from parent container
            const parentContainer = inputElement.closest('.slds-col');
            if (parentContainer) {
                parentContainer.classList.remove('field-error-container');
                parentContainer.classList.remove('slds-has-error');
            }
            
            // Remove from form element
            const formElement = inputElement.closest('.slds-form-element');
            if (formElement) {
                formElement.classList.remove('slds-has-error');
            }
        });

        // Remove error message for this field
        const errorMessage = this.template.querySelector(`[data-error-for="${recordId}_${fieldName}"]`);
        if (errorMessage) {
            errorMessage.remove();
        }

        // Update hasValidationErrors flag
        this.hasValidationErrors = Object.keys(this.validationErrors).length > 0;
    }

    // Computed properties for accordion labels
    get locationAddressesLabel() {
        const count = this.data.locationAddresses ? this.data.locationAddresses.length : 0;
        return `Location Addresses (${count})`;
    }

    get additionalInterestsLabel() {
        const count = this.data.additionalInterests ? this.data.additionalInterests.length : 0;
        return `Additional Interests (${count})`;
    }

    // Update location addresses with computed record IDs for validation
    updateLocationAddressesWithRecordIds() {
        console.log('updateLocationAddressesWithRecordIds called');
        if (this.data.locationAddresses) {
            this.data.locationAddresses = this.data.locationAddresses.map((location, locationIndex) => {
                const updatedLocation = {
                    ...location,
                    recordIdForValidation: location.Id || `temp_${locationIndex}`,
                    displayName: location.Name || 'New Location Address'
                };
                
                console.log(`Location ${locationIndex}: Id=${location.Id}, recordIdForValidation=${updatedLocation.recordIdForValidation}`);
                
                // Also update underwriting information with record IDs
                if (updatedLocation.underwritingInformation) {
                    console.log(`Location ${locationIndex} has ${updatedLocation.underwritingInformation.length} underwriting records`);
                    updatedLocation.underwritingInformation = updatedLocation.underwritingInformation.map((underwriting, underwritingIndex) => {
                        const updatedUnderwriting = {
                            ...underwriting,
                            recordIdForValidation: underwriting.Id || `temp_underwriting_${locationIndex}_${underwritingIndex}`,
                            displayName: underwriting.Name || 'New Underwriting Information'
                        };
                        console.log(`  Underwriting ${underwritingIndex}: Id=${underwriting.Id}, recordIdForValidation=${updatedUnderwriting.recordIdForValidation}`);
                        
                        // Also update nested objects with record IDs
                        if (updatedUnderwriting.coverages) {
                            updatedUnderwriting.coverages = updatedUnderwriting.coverages.map((coverage, coverageIndex) => ({
                                ...coverage,
                                recordIdForValidation: coverage.Id || `temp_coverage_${coverageIndex}`,
                                displayName: coverage.Name || 'New Coverage'
                            }));
                        }
                        
                        if (updatedUnderwriting.windMitigationDetails) {
                            updatedUnderwriting.windMitigationDetails = updatedUnderwriting.windMitigationDetails.map((windMitigation, windMitigationIndex) => ({
                                ...windMitigation,
                                recordIdForValidation: windMitigation.Id || `temp_wind_${windMitigationIndex}`,
                                displayName: windMitigation.Name || 'New Wind Mitigation Detail'
                            }));
                        }
                        
                        if (updatedUnderwriting.reconstructionCostDetails) {
                            updatedUnderwriting.reconstructionCostDetails = updatedUnderwriting.reconstructionCostDetails.map((reconstructionCost, reconstructionCostIndex) => ({
                                ...reconstructionCost,
                                recordIdForValidation: reconstructionCost.Id || `temp_recon_${reconstructionCostIndex}`,
                                displayName: reconstructionCost.Name || 'New Reconstruction Cost Detail'
                            }));
                        }
                        
                        return updatedUnderwriting;
                    });
                }
                
                return updatedLocation;
            });
        }
    }

    // Update additional interests with computed record IDs for validation  
    updateAdditionalInterestsWithRecordIds() {
        if (this.data.additionalInterests) {
            this.data.additionalInterests = this.data.additionalInterests.map((interest, index) => ({
                ...interest,
                recordIdForValidation: interest.Id || `temp_${index}`,
                displayName: interest.Name || 'New Additional Interest'
            }));
        }
    }

    // Dynamic labels for child objects (used in accordion sections)
    get coveragesLabel() {
        return 'Coverage';
    }

    get windMitigationLabel() {
        return 'Wind Mitigation Details';
    }

    get reconstructionCostLabel() {
        return 'Reconstruction Cost Estimator Details';
    }


}