import { api } from 'lwc';
import GenericAcordManager from 'c/genericAcordManager';
import { PropertyValidationMixin } from 'c/propertyValidationMixin';
import getWatercraftPropertyData from '@salesforce/apex/WatercraftPropertyController.getWatercraftPropertyData';
import saveWatercraftPropertyData from '@salesforce/apex/WatercraftPropertyController.saveWatercraftPropertyData';
import deleteRecord from '@salesforce/apex/WatercraftPropertyController.deleteRecord';

export default class Watercraft extends PropertyValidationMixin(GenericAcordManager) {
    
    // Override component configuration
    componentTitle = 'Watercraft Management';
    componentIcon = 'standard:location';
    
    // Override recordId property to handle undefined values
    @api
    get recordId() {
        return this._recordId;
    }
    set recordId(value) {
        const previousValue = this._recordId;
        this._recordId = value;
        
        // Only load data if we have a valid recordId and it's different from the previous value
        if (value && value !== previousValue) {
            this.loadData();
        }
    }
    
    // Override connectedCallback to prevent premature data loading
    connectedCallback() {
        // Don't call super.connectedCallback() which would call loadData() with null recordId
        // We'll load data when recordId is properly set via the setter
        if (this._recordId) {
            this.loadData();
        }
    }

    // Apply required field asterisks after component renders
    renderedCallback() {
        // Required field asterisks are now handled natively by Lightning components
        // using the required={...} attribute in the HTML template
    }
    
    // Component configuration
    get componentConfig() {
        return {
            sections: [
                {
                    name: 'watercrafts',
                    label: 'Watercraft',
                    addLabel: 'Add Watercraft',
                    allowAdd: true,
                    allowDelete: true,
                    children: [
                        {
                            name: 'engines',
                            label: 'Engines',
                            addLabel: 'Add Engine',
                            allowAdd: true,
                            allowDelete: true
                        },
                        {
                            name: 'trailers',
                            label: 'Trailers',
                            addLabel: 'Add Trailer',
                            allowAdd: true,
                            allowDelete: true
                                },
                                {
                                    name: 'watercraftJunctions',
                                    label: 'Watercraft Junctions',
                                    addLabel: 'Add Watercraft Junction',
                                    allowAdd: true,
                                    allowDelete: true
                                },
                                {
                                    name: 'additionalInterests',
                                    label: 'Additional Interests',
                                    addLabel: 'Add Additional Interest',
                            allowAdd: true,
                            allowDelete: true
                        }
                    ]
                },
                {
                    name: 'drivers',
                    label: 'Drivers',
                    addLabel: 'Add Driver',
                    allowAdd: true,
                    allowDelete: true
                },
                {
                    name: 'coverages',
                    label: 'Coverage',
                    addLabel: 'Add Coverage',
                    allowAdd: true,
                    allowDelete: true
                },
            ]
        };
    }
    
    // Picklist options
    get picklistOptions() {
        return {
            typeOptions: [
                { label: 'Cabin Cruiser', value: 'Cabin Cruiser' },
                { label: 'Open Cockpit', value: 'Open Cockpit' },
                { label: 'Sailboat', value: 'Sailboat' },
                { label: 'Pontoon', value: 'Pontoon' },
                { label: 'Bass', value: 'Bass' },
                { label: 'Personal Watercraft', value: 'Personal Watercraft' },
                { label: 'Ski', value: 'Ski' }
            ],
            powerOptions: [
                { label: 'Inboard', value: 'Inboard' },
                { label: 'Outboard', value: 'Outboard' },
                { label: 'Inboard/Outdrive', value: 'Inboard/Outdrive' },
                { label: 'Waterjet', value: 'Waterjet' },
                { label: 'Sail', value: 'Sail' }
            ],
            hullMaterialOptions: [
                { label: 'Fiberglass', value: 'Fiberglass' },
                { label: 'Metal', value: 'Metal' },
                { label: 'Wood', value: 'Wood' }
            ],
            hullDesignOptions: [
                { label: 'Flat Bottom', value: 'Flat Bottom' },
                { label: 'Round Bottom', value: 'Round Bottom' },
                { label: 'Vee Bottom', value: 'Vee Bottom' },
                { label: 'Catamaran', value: 'Catamaran' }
            ],
            valuationOptions: [
                { label: 'Actual Cash Value', value: 'Actual Cash Value' },
                { label: 'Agreed Amount', value: 'Agreed Amount' },
                { label: 'Replacement Cost', value: 'Replacement Cost' }
            ],
            primaryBerthSummerWinterOptions: [
                { label: 'Primary Berth/Storage Location', value: 'Primary Berth/Storage Location' }
            ],
            secondaryBerthSummerWinterOptions: [
                { label: 'Secondary Berth/Storage Location', value: 'Secondary Berth/Storage Location' }
            ],
            engineFuelOptions: [
                { label: 'Gasoline', value: 'Gasoline' },
                { label: 'Diesel', value: 'Diesel' },
                { label: 'Battery', value: 'Battery' }
            ],
            sexOptions: [
                { label: 'Male', value: 'Male' },
                { label: 'Female', value: 'Female' }
            ],
            maritalStatusOptions: [
                { label: 'Married', value: 'Married' },
                { label: 'Single', value: 'Single' },
                { label: 'Divorced', value: 'Divorced' },
                { label: 'Widowed', value: 'Widowed' }
            ],
            driversLicenseStateOptions: [
                { label: 'AL', value: 'AL' },
                { label: 'AK', value: 'AK' },
                { label: 'AZ', value: 'AZ' },
                { label: 'AR', value: 'AR' },
                { label: 'CA', value: 'CA' },
                { label: 'CO', value: 'CO' },
                { label: 'CT', value: 'CT' },
                { label: 'DE', value: 'DE' },
                { label: 'FL', value: 'FL' },
                { label: 'GA', value: 'GA' },
                { label: 'HI', value: 'HI' },
                { label: 'ID', value: 'ID' },
                { label: 'IL', value: 'IL' },
                { label: 'IN', value: 'IN' },
                { label: 'IA', value: 'IA' },
                { label: 'KS', value: 'KS' },
                { label: 'KY', value: 'KY' },
                { label: 'LA', value: 'LA' },
                { label: 'ME', value: 'ME' },
                { label: 'MD', value: 'MD' },
                { label: 'MA', value: 'MA' },
                { label: 'MI', value: 'MI' },
                { label: 'MN', value: 'MN' },
                { label: 'MS', value: 'MS' },
                { label: 'MO', value: 'MO' },
                { label: 'MT', value: 'MT' },
                { label: 'NE', value: 'NE' },
                { label: 'NV', value: 'NV' },
                { label: 'NH', value: 'NH' },
                { label: 'NJ', value: 'NJ' },
                { label: 'NM', value: 'NM' },
                { label: 'NY', value: 'NY' },
                { label: 'NC', value: 'NC' },
                { label: 'ND', value: 'ND' },
                { label: 'OH', value: 'OH' },
                { label: 'OK', value: 'OK' },
                { label: 'OR', value: 'OR' },
                { label: 'PA', value: 'PA' },
                { label: 'RI', value: 'RI' },
                { label: 'SC', value: 'SC' },
                { label: 'SD', value: 'SD' },
                { label: 'TN', value: 'TN' },
                { label: 'TX', value: 'TX' },
                { label: 'UT', value: 'UT' },
                { label: 'VT', value: 'VT' },
                { label: 'VA', value: 'VA' },
                { label: 'WA', value: 'WA' },
                { label: 'WV', value: 'WV' },
                { label: 'WI', value: 'WI' },
                { label: 'WY', value: 'WY' },
                { label: 'DC', value: 'DC' }
            ],
            interestTypeOptions: [
                { label: 'Additional Insured', value: 'Additional Insured' },
                { label: 'Lenders Loss Payable', value: 'Lenders Loss Payable' },
                { label: 'Lienholder', value: 'Lienholder' },
                { label: 'Loss Payee', value: 'Loss Payee' },
                { label: 'Mortgagee', value: 'Mortgagee' },
                { label: 'Trustee', value: 'Trustee' }
            ]
        };
    }
    
    // Override validation rules for both base class and mixin
    get validationRules() {
        return {
            watercrafts: {
                required: ['Year__c', 'Manufacturer__c', 'Model__c', 'Type__c'],
                custom: [
                    {
                        field: 'Year__c',
                        validate: (item) => {
                            const year = parseInt(item.Year__c);
                            const currentYear = new Date().getFullYear();
                            return year >= 1900 && year <= currentYear + 1;
                        },
                        message: 'Year must be between 1900 and next year'
                    }
                ]
            },
            engines: {
                required: ['Engine_Manufacturer__c', 'Engine_Model__c'],
                custom: []
            },
            trailers: {
                required: ['Trailer_Manufacturer__c', 'Trailer_Model__c'],
                custom: []
            },
            drivers: {
                required: ['Name__c', 'Birth_Date__c'],
                custom: [
                    {
                        field: 'Birth_Date__c',
                        validate: (item) => {
                            return item.Birth_Date__c !== null && item.Birth_Date__c !== undefined && item.Birth_Date__c !== '';
                        },
                        message: 'Date of Birth is required'
                    }
                ]
            },
            coverages: {
                required: ['Name'],
                custom: []
            },
            additionalInterests: {
                required: ['Type__c'], // Name is autonumber, not required for validation
                custom: []
            },
            watercraftJunctions: {
                required: [],
                custom: []
            }
        };
    }

    // Helper method to check if a field is required for a specific section
    isFieldRequired(sectionName, fieldName) {
        const rules = this.validationRules[sectionName];
        if (!rules || !rules.required) {
            return false;
        }
        return rules.required.includes(fieldName);
    }

    // Computed properties for required field status
    get isWatercraftYearRequired() {
        return this.isFieldRequired('watercrafts', 'Year__c');
    }

    get isWatercraftManufacturerRequired() {
        return this.isFieldRequired('watercrafts', 'Manufacturer__c');
    }

    get isWatercraftModelRequired() {
        return this.isFieldRequired('watercrafts', 'Model__c');
    }

    get isWatercraftTypeRequired() {
        return this.isFieldRequired('watercrafts', 'Type__c');
    }

    get isDriverNameRequired() {
        return this.isFieldRequired('drivers', 'Name__c');
    }

    get isDriverBirthDateRequired() {
        return this.isFieldRequired('drivers', 'Birth_Date__c');
    }

    get isEngineManufacturerRequired() {
        return this.isFieldRequired('engines', 'Engine_Manufacturer__c');
    }

    get isEngineModelRequired() {
        return this.isFieldRequired('engines', 'Engine_Model__c');
    }

    get isTrailerManufacturerRequired() {
        return this.isFieldRequired('trailers', 'Trailer_Manufacturer__c');
    }

    get isTrailerModelRequired() {
        return this.isFieldRequired('trailers', 'Trailer_Model__c');
    }

    // Override validateForm to check for empty watercraft
    validateForm() {
        console.log('=== WATERCRAFT VALIDATION DEBUG ===');
        console.log('Validation rules:', this.validationRules);
        
        // First check if there are any watercrafts at all
        const watercrafts = this.data.watercrafts || [];
        console.log('Watercrafts found:', watercrafts.length);
        
        if (watercrafts.length === 0) {
            // No watercrafts exist - this is a validation error
            this.clearValidationErrors();
            this.setValidationError('watercrafts', 'empty', 'required', 'At least one watercraft is required');
            this.hasValidationErrors = true;
            
            // Show visual indication that watercraft is required
            setTimeout(() => {
                this.highlightAddWatercraftButton();
            }, 100);
            
            console.log('No watercrafts - validation failed');
            return false;
        }
        
        // Log watercraft details
        watercrafts.forEach((watercraft, index) => {
            console.log(`Watercraft ${index}:`, {
                recordIdForValidation: watercraft.recordIdForValidation,
                Year__c: watercraft.Year__c,
                Manufacturer__c: watercraft.Manufacturer__c,
                Model__c: watercraft.Model__c,
                Type__c: watercraft.Type__c
            });
        });
        
        console.log('Calling super.validateForm()...');
        const result = super.validateForm();
        console.log('super.validateForm() result:', result);
        console.log('Final validation errors:', this.validationErrors);
        console.log('hasValidationErrors:', this.hasValidationErrors);
        console.log('=== END WATERCRAFT VALIDATION DEBUG ===');
        
        return result;
    }
    
    // Helper method to highlight the Add Watercraft button when no watercrafts exist
    highlightAddWatercraftButton() {
        const addButton = this.template.querySelector('[data-section="watercrafts"] lightning-button');
        if (addButton) {
            // Add error styling to the button container
            const buttonContainer = addButton.closest('.add-button-container');
            if (buttonContainer) {
                buttonContainer.classList.add('field-error-container', 'slds-has-error');
                
                // Create error message
                const existingError = buttonContainer.querySelector('.error-message-field');
                if (!existingError) {
                    const errorMessage = document.createElement('div');
                    errorMessage.className = 'error-message-field slds-form-element__help';
                    errorMessage.textContent = 'At least one watercraft is required';
                    errorMessage.style.color = '#c23934';
                    errorMessage.style.fontSize = '0.75rem';
                    errorMessage.style.display = 'block';
                    errorMessage.style.marginTop = '0.25rem';
                    buttonContainer.appendChild(errorMessage);
                }
            }
        }
    }
    
    // Override clearValidationErrors to also clear Add Watercraft button highlighting
    clearValidationErrors() {
        super.clearValidationErrors();
        this.clearAddWatercraftButtonHighlight();
    }
    
    // Helper method to clear Add Watercraft button highlighting
    clearAddWatercraftButtonHighlight() {
        const addButton = this.template.querySelector('[data-section="watercrafts"] lightning-button');
        if (addButton) {
            const buttonContainer = addButton.closest('.add-button-container');
            if (buttonContainer) {
                buttonContainer.classList.remove('field-error-container', 'slds-has-error');
                
                // Remove error message
                const errorMessage = buttonContainer.querySelector('.error-message-field');
                if (errorMessage) {
                    errorMessage.remove();
                }
            }
        }
    }

    // Override updateDataWithMetadata to set up record metadata
    updateDataWithMetadata() {
        console.log('Watercraft updateDataWithMetadata called');
        console.log('Current data before metadata update:', JSON.parse(JSON.stringify(this.data)));
        
        // Add metadata to watercrafts
        if (this.data.watercrafts) {
            this.data.watercrafts.forEach((watercraft, index) => {
                if (!watercraft.recordIdForValidation) {
                    watercraft.recordIdForValidation = watercraft.Id || `temp_watercraft_${index}`;
                }
                // Use Name for existing records (autonumber always exists), "New Watercraft" for new records
                watercraft.displayName = watercraft.Name || `New Watercraft ${index + 1}`;
                
                // Add metadata to engines for this watercraft
                if (watercraft.engines) {
                    watercraft.engines.forEach((engine, engineIndex) => {
                        if (!engine.recordIdForValidation) {
                            engine.recordIdForValidation = engine.Id || `temp_engine_${watercraft.recordIdForValidation}_${engineIndex}`;
                        }
                        engine.displayName = engine.Name || `New Engine ${engineIndex + 1}`;
                    });
                }
                
                // Add metadata to trailers for this watercraft
                if (watercraft.trailers) {
                    watercraft.trailers.forEach((trailer, trailerIndex) => {
                        if (!trailer.recordIdForValidation) {
                            trailer.recordIdForValidation = trailer.Id || `temp_trailer_${watercraft.recordIdForValidation}_${trailerIndex}`;
                        }
                        trailer.displayName = trailer.Name || `New Trailer ${trailerIndex + 1}`;
                    });
                }
            });
        }
        
        // Add metadata to drivers
        if (this.data.drivers) {
            this.data.drivers.forEach((driver, index) => {
                if (!driver.recordIdForValidation) {
                    driver.recordIdForValidation = driver.Id || `temp_driver_${index}`;
                }
                driver.displayName = driver.Name__c || `New Driver ${index + 1}`;
            });
        }
        
        // Add metadata to coverages
        if (this.data.coverages) {
            this.data.coverages.forEach((coverage, index) => {
                if (!coverage.recordIdForValidation) {
                    coverage.recordIdForValidation = coverage.Id || `temp_coverage_${index}`;
                }
                coverage.displayName = coverage.Name || `New Coverage ${index + 1}`;
            });
        }
        
        // Add metadata to additional interests
        if (this.data.additionalInterests) {
            this.data.additionalInterests.forEach((interest, index) => {
                if (!interest.recordIdForValidation) {
                    interest.recordIdForValidation = interest.Id || `temp_interest_${index}`;
                }
                // Use Name for existing records (autonumber always exists), "New Interest" for new records
                interest.displayName = interest.Name || `New Interest ${index + 1}`;
            });
        }
        
        // Add metadata to watercraft junctions
        if (this.data.watercraftJunctions) {
            this.data.watercraftJunctions.forEach((junction, index) => {
                if (!junction.recordIdForValidation) {
                    junction.recordIdForValidation = junction.Id || `temp_junction_${index}`;
                }
                junction.displayName = junction.Name || `New Watercraft Junction ${index + 1}`;
            });
        }
        
        // Add metadata to top-level engines
        if (this.data.engines) {
            this.data.engines.forEach((engine, index) => {
                if (!engine.recordIdForValidation) {
                    engine.recordIdForValidation = engine.Id || `temp_engine_${index}`;
                }
                engine.displayName = engine.Name || `New Engine ${index + 1}`;
            });
        }
        
        // Add metadata to top-level trailers
        if (this.data.trailers) {
            this.data.trailers.forEach((trailer, index) => {
                if (!trailer.recordIdForValidation) {
                    trailer.recordIdForValidation = trailer.Id || `temp_trailer_${index}`;
                }
                trailer.displayName = trailer.Name || `New Trailer ${index + 1}`;
            });
        }
        
    }

    // Override loadData to ensure correct recordId is passed
    async loadData() {
        if (!this._recordId) {
            return;
        }
        
        this.isLoading = true;
        this.error = null;
        
        try {
            const result = await getWatercraftPropertyData({ recordId: this._recordId });
            this.data = result || {};
            this.updateDataWithMetadata();
            this.storeOriginalData();
        } catch (error) {
            console.error('Error loading data:', error);
            this.error = error;
        } finally {
            this.isLoading = false;
        }
    }

    
    // Override Apex method calls
    async callApexMethod(methodName, params) {
        switch (methodName) {
            case 'getData':
                return await getWatercraftPropertyData(params);
            case 'saveData':
                return await saveWatercraftPropertyData(params);
            case 'deleteRecord':
                return await deleteRecord(params);
            default:
                throw new Error(`Unknown method: ${methodName}`);
        }
    }
    
    // Computed property for sections with counts and child data
    get sectionsWithCounts() {
        if (this.data.watercrafts) {
            this.data.watercrafts.forEach((watercraft, index) => {
                if (!watercraft.recordIdForValidation) {
                    watercraft.recordIdForValidation = watercraft.Id || `temp_watercraft_${index}`;
                }
                // Use Name for existing records (autonumber always exists), "New Watercraft" for new records
                watercraft.displayName = watercraft.Name || `New Watercraft ${index + 1}`;
                
                // Add metadata to engines
                if (watercraft.engines) {
                    watercraft.engines.forEach((engine, engineIndex) => {
                        if (!engine.recordIdForValidation) {
                            engine.recordIdForValidation = engine.Id || `temp_engine_${watercraft.recordIdForValidation}_${engineIndex}`;
                        }
                        engine.displayName = engine.Name || `New Engine ${engineIndex + 1}`;
                    });
                }
                
                // Add metadata to trailers
                if (watercraft.trailers) {
                    watercraft.trailers.forEach((trailer, trailerIndex) => {
                        if (!trailer.recordIdForValidation) {
                            trailer.recordIdForValidation = trailer.Id || `temp_trailer_${watercraft.recordIdForValidation}_${trailerIndex}`;
                        }
                        trailer.displayName = trailer.Name || `New Trailer ${trailerIndex + 1}`;
                    });
                }
            });
        }
        
        // Add metadata to drivers
        if (this.data.drivers) {
            this.data.drivers.forEach((driver, index) => {
                if (!driver.recordIdForValidation) {
                    driver.recordIdForValidation = driver.Id || `temp_driver_${index}`;
                }
                driver.displayName = driver.Name__c || `New Driver ${index + 1}`;
            });
        }
        
        // Add metadata to coverages
        if (this.data.coverages) {
            this.data.coverages.forEach((coverage, index) => {
                if (!coverage.recordIdForValidation) {
                    coverage.recordIdForValidation = coverage.Id || `temp_coverage_${index}`;
                }
                coverage.displayName = coverage.Name || `New Coverage ${index + 1}`;
            });
        }
        
        // Add metadata to additional interests
        if (this.data.additionalInterests) {
            this.data.additionalInterests.forEach((interest, index) => {
                if (!interest.recordIdForValidation) {
                    interest.recordIdForValidation = interest.Id || `temp_interest_${index}`;
                }
                // Use Name for existing records (autonumber always exists), "New Interest" for new records
                interest.displayName = interest.Name || `New Interest ${index + 1}`;
            });
        }
    }
    
    // Override create new item
    createNewItem(sectionName, parentId = null) {
        const tempId = this.generateTempId();
        // Ensure recordId is available - log warning but allow creation for now
        if (!this.recordId) {
            console.warn('recordId is not available when creating new item for section:', sectionName);
            console.warn('Risk__c will be empty - this may cause issues');
        }
        
        const baseItem = {
            Id: null,
            recordIdForValidation: tempId,
            isNew: true,
            Risk__c: this._recordId
        };
        
        // Debug: Log recordId value
        console.log('Creating new item - recordId:', this.recordId, 'for section:', sectionName);
        
        switch (sectionName) {
            case 'watercrafts':
                return {
                    ...baseItem,
                    displayName: 'New Watercraft',
                    Year__c: null,
                    Manufacturer__c: '',
                    Model__c: '',
                    Type__c: '',
                    Hull_ID__c: '',
                    Power__c: '',
                    Hull_Material__c: '',
                    Hull_Design__c: '',
                    Length__c: null,
                    Max_Speed__c: null,
                    Date_Purchased__c: null,
                    Cost_New__c: null,
                    Present_Value__c: null,
                    Valuation__c: '',
                    Primary_Berth_City__c: '',
                    Primary_Berth_State__c: '',
                    Primary_Berth_Zip__c: '',
                    Primary_Berth_Summer_Winter__c: '',
                    Secondary_Berth_City__c: '',
                    Secondary_Berth_State__c: '',
                    Secondary_Berth_Zip__c: '',
                    Secondary_Berth_Summer_Winter__c: '',
                    engines: [],
                    trailers: []
                };
            case 'engines':
                return {
                    ...baseItem,
                    displayName: 'New Engine',
                    Engine_Year__c: null,
                    Engine_Manufacturer__c: '',
                    Engine_Model__c: '',
                    Engine_Horsepower__c: null,
                    Engine_Serial__c: '',
                    Engine_Fuel__c: '',
                    Engine_Cost_New__c: null,
                    Engine_Present_Value__c: null,
                    Watercraft__c: parentId
                };
            case 'trailers':
                return {
                    ...baseItem,
                    displayName: 'New Trailer',
                        Trailer_Year__c: null,
                    Trailer_Manufacturer__c: '',
                        Trailer_Model__c: '',
                        Trailer_Serial__c: '',
                        Trailer_Axles__c: '',
                        Trailer_Capacity_lbs__c: '',
                        Trailer_Date_Purchased__c: null,
                        Trailer_Cost__c: null,
                        Liability__c: false,
                        Medical_Payments__c: false,
                        Uninsured_Boaters__c: false,
                        Underinsured_Boaters__c: false,
                        Comprehensive__c: false,
                        Comprehensive_Deductible__c: null,
                        Collision__c: false,
                        Collision_Deductible__c: null,
                        Portable_Accessories__c: null,
                        Towing_Labor__c: false,
                        Personal_Effects__c: null,
                        Hurricane_Haul_Out__c: null,
                        Watercraft__c: parentId
                };
            case 'drivers':
                return {
                    ...baseItem,
                    displayName: 'New Driver',
                        Name__c: '',
                        Birth_Date__c: null,
                        License_Permit_Number__c: '',
                        Drivers_License_State__c: '',
                        Gender__c: '',
                        Marital_Status__c: '',
                        Certification_Date__c: null,
                        Certification_Expiration_Date__c: null,
                        Driver_Excluded__c: false
                };
            case 'coverages':
                return {
                    ...baseItem,
                    displayName: 'New Coverage',
                        Name: '',
                        Liability_CSL__c: null,
                        Bodily_Injury_Each_Person__c: null,
                        Bodily_Injury_Each_Accident__c: null,
                        Property_Damage__c: null,
                        Medical_Payments__c: null,
                        Uninsured_Boaters_Liability_CSL__c: null,
                        Uninsured_Boaters_BI_Each_Person__c: null,
                        Uninsured_Boaters_BI_Each_Accident__c: null,
                        Uninsured_Boaters_Property_Damage__c: null,
                        PD_Deductible__c: null,
                        Underinsured_Boaters_Liability_CSL__c: null,
                        Underinsured_Boaters_BI_Each_Person__c: null,
                        Underinsured_Boaters_BI_Each_Accident__c: null,
                        Underinsured_Boaters_Property_Damage__c: null
                };
            case 'additionalInterests':
                return {
                    ...baseItem,
                    displayName: 'New Additional Interest',
                    // Name is AutoNumber - will be auto-generated on save
                    Type__c: '',
                    Address_Street_1__c: '',
                    City__c: '',
                    State__c: '',
                    Zip__c: '',
                    Ref_Number__c: '',
                    Watercraft__c: parentId,
                    Active__c: false
                };
            case 'watercraftJunctions':
                return {
                    ...baseItem,
                    displayName: 'New Watercraft Junction',
                    Liability__c: false,
                    Medical_Payments__c: false,
                    Uninsured_Boaters__c: false,
                    Underinsured_Boaters__c: false,
                    Comprehensive__c: false,
                    Comprehensive_Deductible__c: null,
                    Collision__c: false,
                    Collision_Deductible__c: null,
                    Portable_Accessories__c: null,
                    Towing_Labor__c: false,
                    Personal_Effects__c: null,
                    Hurricane_Haul_Out__c: null,
                    Watercraft__c: parentId
                };
            default:
                return baseItem;
        }
    }
    
    // Override prepare data for save
    prepareDataForSave() {
        // Clean watercraft data by removing the Name field (AutoNumber) and nested children
        const cleanWatercrafts = (this.data.watercrafts || []).map(watercraft => {
            const cleanWatercraft = { ...watercraft };
            // Remove the Name field since it's AutoNumber and shouldn't be sent to backend
            delete cleanWatercraft.Name;
            // Remove nested children as they'll be sent as separate flat lists
            delete cleanWatercraft.engines;
            delete cleanWatercraft.trailers;
            delete cleanWatercraft.additionalInterests;
            delete cleanWatercraft.watercraftJunctions;
            return cleanWatercraft;
        });

        // Flatten nested engines from all watercrafts
        const allEngines = [];
        (this.data.watercrafts || []).forEach(watercraft => {
            if (watercraft.engines) {
                allEngines.push(...watercraft.engines);
            }
        });

        // Flatten nested trailers from all watercrafts
        const allTrailers = [];
        (this.data.watercrafts || []).forEach(watercraft => {
            if (watercraft.trailers) {
                allTrailers.push(...watercraft.trailers);
            }
        });

        // Flatten nested additional interests from all watercrafts
        const allAdditionalInterests = [];
        (this.data.watercrafts || []).forEach(watercraft => {
            if (watercraft.additionalInterests) {
                allAdditionalInterests.push(...watercraft.additionalInterests);
            }
        });

        // Flatten nested watercraft junctions from all watercrafts
        const allWatercraftJunctions = [];
        (this.data.watercrafts || []).forEach(watercraft => {
            if (watercraft.watercraftJunctions) {
                allWatercraftJunctions.push(...watercraft.watercraftJunctions);
            }
        });

        return {
            recordId: this._recordId,
            watercrafts: cleanWatercrafts,
            engines: allEngines,
            trailers: allTrailers,
            drivers: this.data.drivers || [],
            coverages: this.data.coverages || [],
            additionalInterests: allAdditionalInterests,
            watercraftJunctions: allWatercraftJunctions
        };
    }
    
    // Override handleAddItem to handle parent-child relationships
    handleAddItem(event) {
        const sectionName = event.target.dataset.section;
        const parentId = event.target.dataset.parentId;
        
        console.log('Adding item to section:', sectionName, 'with parent:', parentId);
        
        // Debug: Log recordId availability
        console.log('handleAddItem - recordId available:', this.recordId);
        
        // Warn if recordId is not available but allow the operation to continue
        if (!this.recordId) {
            console.warn('recordId is not available in handleAddItem - Risk__c will be empty');
            this.showToast('Warning', 'Record ID is not available. Items will be created but Risk field may be empty.', 'warning');
        }
        
        const newItem = this.createNewItem(sectionName, parentId);
        
        // Add to appropriate data array
        if (!this.data[sectionName]) {
            this.data[sectionName] = [];
        }
        this.data[sectionName].push(newItem);
        
        // For engines, trailers, watercraftJunctions, and additionalInterests, also add to the parent watercraft's array
        if ((sectionName === 'engines' || sectionName === 'trailers' || sectionName === 'watercraftJunctions' || sectionName === 'additionalInterests') && parentId) {
            // Find the parent watercraft
            const watercraftIndex = this.data.watercrafts.findIndex(w =>
                w.Id === parentId || w.recordIdForValidation === parentId
            );

            if (watercraftIndex !== -1) {
                if (!this.data.watercrafts[watercraftIndex][sectionName]) {
                    this.data.watercrafts[watercraftIndex][sectionName] = [];
                }
                this.data.watercrafts[watercraftIndex][sectionName].push(newItem);
            }
        }
        
        // Trigger reactivity
        this.data = { ...this.data };
    }

    // Override handleDeleteItem to handle parent-child relationships with confirmation
    handleDeleteItem(event) {
        const sectionName = event.target.dataset.section;
        const itemId = event.target.dataset.itemId;
        
        console.log('Deleting item from section:', sectionName, 'with id:', itemId);
        
        // Find the item to delete from all possible arrays
        let itemToDelete = null;
        
        // Check main data array
        if (this.data[sectionName]) {
            itemToDelete = this.data[sectionName].find(item => 
                item.recordIdForValidation === itemId || item.Id === itemId
            );
        }
        
        // If not found in main array, check watercraft child arrays
        if (!itemToDelete && (sectionName === 'engines' || sectionName === 'trailers' || sectionName === 'watercraftJunctions' || sectionName === 'additionalInterests')) {
            for (const watercraft of (this.data.watercrafts || [])) {
                if (watercraft[sectionName]) {
                    itemToDelete = watercraft[sectionName].find(item => 
                        item.recordIdForValidation === itemId || item.Id === itemId
                    );
                    if (itemToDelete) break;
                }
            }
        }
        
        if (!itemToDelete) {
            console.error('Item to delete not found:', itemId);
            return;
        }
        
        // Check if this is an existing record (has real Id, not temp)
        const isExistingRecord = itemToDelete.Id && !itemToDelete.Id.startsWith('temp_');
        
        if (isExistingRecord) {
            // Show confirmation dialog for existing records
            this.showDeleteConfirmation(itemToDelete, sectionName, itemId);
        } else {
            // For new records, just remove from arrays
            this.removeItemFromArrays(sectionName, itemId);
        }
    }
    
    // Show confirmation dialog for deleting existing records
    showDeleteConfirmation(item, sectionName, itemId) {
        const itemType = this.getItemTypeLabel(sectionName);
        const itemName = item.displayName || item.Name || item.Name__c || `${itemType}`;
        
        // Use browser confirm for now - can be enhanced with a custom modal later
        const confirmed = confirm(`Are you sure you want to delete this ${itemType.toLowerCase()}: "${itemName}"?\n\nThis action cannot be undone.`);
        
        if (confirmed) {
            this.deleteExistingRecord(item.Id, sectionName, itemId);
        }
    }
    
    // Delete existing record from database
    async deleteExistingRecord(recordId, sectionName, itemId) {
        try {
            await this.deleteRecord(recordId);
            // Remove from arrays after successful deletion
            this.removeItemFromArrays(sectionName, itemId);
        } catch (error) {
            console.error('Error deleting record:', error);
            // Error is already handled by the base deleteRecord method
        }
    }
    
    // Remove item from data arrays
    removeItemFromArrays(sectionName, itemId) {
        console.log(`Removing item ${itemId} from section ${sectionName}`);
        
        // If deleting a watercraft, first handle all child items
        if (sectionName === 'watercrafts') {
            console.log(`Deleting watercraft ${itemId} - cleaning up child items`);
            
            // Find and remove all child items that belong to this watercraft
            ['engines', 'trailers', 'watercraftJunctions', 'additionalInterests'].forEach(childSection => {
                if (this.data[childSection]) {
                    // Find child items that belong to this watercraft
                    const childItemsToRemove = this.data[childSection].filter(childItem => {
                        let childWatercraftId;
                        // Use the appropriate field name based on the child section
                        if (childSection === 'trailers' || childSection === 'additionalInterests') {
                            childWatercraftId = childItem.Watercraft__c;
                        } else {
                            childWatercraftId = childItem.Watercraft__c || childItem.watercraftId;
                        }
                        // Only remove items that have a valid, non-null relationship to this watercraft
                        return childWatercraftId && childWatercraftId === itemId;
                    });
                    
                    // Clear validation errors and remove each child item
                    childItemsToRemove.forEach(childItem => {
                        const childId = childItem.recordIdForValidation || childItem.Id;
                        console.log(`  -> Removing child ${childSection} item: ${childId} (belongs to watercraft ${itemId})`);
                        this.clearValidationErrorsForRecord(childSection, childId);
                    });
                    
                    // Remove child items from the main array
                    this.data[childSection] = this.data[childSection].filter(childItem => {
                        let childWatercraftId;
                        // Use the appropriate field name based on the child section
                        if (childSection === 'trailers' || childSection === 'additionalInterests') {
                            childWatercraftId = childItem.Watercraft__c;
                        } else {
                            childWatercraftId = childItem.Watercraft__c || childItem.watercraftId;
                        }
                        // Only remove items that have a valid, non-null relationship to this watercraft
                        return !(childWatercraftId && childWatercraftId === itemId);
                    });
                }
            });
            
            // Also remove from watercraft's nested arrays
            const watercraftToDelete = this.data[sectionName]?.find(item => 
                item.recordIdForValidation === itemId || item.Id === itemId
            );
            
            if (watercraftToDelete) {
                ['engines', 'trailers', 'watercraftJunctions', 'additionalInterests'].forEach(childSection => {
                    if (watercraftToDelete[childSection]) {
                        watercraftToDelete[childSection].forEach(childItem => {
                            const childId = childItem.recordIdForValidation || childItem.Id;
                            if (childId) {
                                console.log(`  -> Clearing validation for nested child ${childSection}: ${childId}`);
                                this.clearValidationErrorsForRecord(childSection, childId);
                            }
                        });
                    }
                });
            }
        }
        
        // Clear validation errors for the main item being deleted
        this.clearValidationErrorsForRecord(sectionName, itemId);
        
        // Remove from main data array
        if (this.data[sectionName]) {
            this.data[sectionName] = this.data[sectionName].filter(item => 
                item.recordIdForValidation !== itemId && item.Id !== itemId
            );
        }
        
        // For engines, trailers, watercraftJunctions, and additionalInterests, also remove from parent watercraft's array
        if (sectionName === 'engines' || sectionName === 'trailers' || sectionName === 'watercraftJunctions' || sectionName === 'additionalInterests') {
            this.data.watercrafts.forEach(watercraft => {
                if (watercraft[sectionName]) {
                    watercraft[sectionName] = watercraft[sectionName].filter(item => 
                        item.recordIdForValidation !== itemId && item.Id !== itemId
                    );
                }
            });
        }
        
        // Trigger reactivity
        this.data = { ...this.data };
        
        console.log(`Successfully removed item ${itemId} and cleared related validation errors`);
    }
    
    // Get user-friendly label for item type
    getItemTypeLabel(sectionName) {
        const labels = {
            watercrafts: 'Watercraft',
            engines: 'Engine',
            trailers: 'Trailer',
            drivers: 'Driver',
            coverages: 'Coverage',
            additionalInterests: 'Additional Interest',
            watercraftJunctions: 'Watercraft Junction'
        };
        return labels[sectionName] || 'Record';
    }

    // Override computed properties to add section type flags
    get sectionsWithCounts() {
        return this.componentConfig.sections.map(section => {
            const sectionData = {
                ...section,
                count: this.data[section.name]?.length || 0,
                label: `${section.label} (${this.data[section.name]?.length || 0})`,
                items: this.data[section.name] || [],
                isWatercrafts: section.name === 'watercrafts',
                isDrivers: section.name === 'drivers',
                isCoverages: section.name === 'coverages',
                isAdditionalInterests: section.name === 'additionalInterests'
            };

            // For watercrafts section, enhance each item with child data and labels
            if (section.name === 'watercrafts' && sectionData.items) {
                sectionData.items = sectionData.items.map(watercraft => {
                    // Get engines, trailers, and watercraft junctions for this specific watercraft
                    const watercraftEngines = this.data.engines ?
                        this.data.engines.filter(engine => engine.Watercraft__c === watercraft.Id || engine.Watercraft__c === watercraft.recordIdForValidation) : [];
                    const watercraftTrailers = this.data.trailers ?
                        this.data.trailers.filter(trailer => trailer.Watercraft__c === watercraft.Id || trailer.Watercraft__c === watercraft.recordIdForValidation) : [];
                    const watercraftJunctions = this.data.watercraftJunctions ?
                        this.data.watercraftJunctions.filter(junction => junction.Watercraft__c === watercraft.Id || junction.Watercraft__c === watercraft.recordIdForValidation) : [];
                    const watercraftAdditionalInterests = this.data.additionalInterests ?
                        this.data.additionalInterests.filter(interest => interest.Watercraft__c === watercraft.Id || interest.Watercraft__c === watercraft.recordIdForValidation) : [];

                    return {
                        ...watercraft,
                        engines: watercraftEngines,
                        trailers: watercraftTrailers,
                        watercraftJunctions: watercraftJunctions,
                        additionalInterests: watercraftAdditionalInterests,
                        enginesLabel: `Engines (${watercraftEngines.length})`,
                        trailersLabel: `Trailers (${watercraftTrailers.length})`,
                        watercraftJunctionsLabel: `Watercraft Junctions (${watercraftJunctions.length})`,
                        additionalInterestsLabel: `Additional Interests (${watercraftAdditionalInterests.length})`
                    };
                });
            }

            return sectionData;
        });
    }
}