import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class GenericAcordManager extends LightningElement {
    // Public properties - to be set by parent or configuration
    @api recordId;
    @api componentTitle = 'ACORD Management';
    @api componentIcon = 'standard:home';
    @api controllerName = 'GenericAcordController'; // Override in child classes
    
    // Data structure - override in child classes
    @track data = {};
    @track isLoading = false;
    @track error;
    
    // Validation state
    @track validationErrors = {};
    @track hasValidationErrors = false;
    
    // Original data for cancel functionality
    @track originalData = {};
    
    // Configuration - override in child classes
    get componentConfig() {
        return {
            sections: [
                // Example structure:
                // {
                //     name: 'locations',
                //     label: 'Locations',
                //     icon: 'standard:location',
                //     allowAdd: true,
                //     allowDelete: true,
                //     children: [
                //         {
                //             name: 'underwriting',
                //             label: 'Underwriting Information',
                //             allowAdd: true,
                //             allowDelete: true
                //         }
                //     ]
                // }
            ]
        };
    }
    
    // Picklist options - override in child classes
    get picklistOptions() {
        return {
            // Example:
            // statusOptions: [
            //     { label: 'Active', value: 'Active' },
            //     { label: 'Inactive', value: 'Inactive' }
            // ]
        };
    }
    
    // Field validation rules - override in child classes
    get validationRules() {
        return {
            // Example:
            // locations: {
            //     required: ['Name', 'Address'],
            //     custom: []
            // }
        };
    }
    
    // Lifecycle methods
    connectedCallback() {
        this.loadData();
    }
    
    // Data loading - override in child classes
    async loadData() {
        if (!this.recordId) return;
        
        this.isLoading = true;
        this.error = null;
        
        try {
            // This should be overridden in child classes to call appropriate Apex method
            const result = await this.callApexMethod('getData', { recordId: this.recordId });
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
    
    // Helper method to call Apex - override in child classes
    async callApexMethod(methodName, params) {
        throw new Error('callApexMethod must be implemented in child class');
    }
    
    // Update data with metadata (IDs, display names, etc.)
    updateDataWithMetadata() {
        // Override in child classes to add metadata like recordIdForValidation, displayName, etc.
    }
    
    // Store original data for cancel functionality
    storeOriginalData() {
        this.originalData = JSON.parse(JSON.stringify(this.data));
    }
    
    // Title generation methods - override in child classes
    getSectionTitle(section, item, index) {
        return item.displayName || item.Name || `New ${section.label} ${index + 1}`;
    }
    
    // Event handlers
    handleAddItem(event) {
        const sectionName = event.target.dataset.section;
        const parentId = event.target.dataset.parentId;
        
        const section = this.componentConfig.sections.find(s => s.name === sectionName);
        if (!section) return;
        
        const newItem = this.createNewItem(sectionName, parentId);
        
        if (parentId) {
            // Adding child item
            const parentSection = this.findParentSection(sectionName);
            const parentArray = this.data[parentSection.name];
            const parent = parentArray?.find(p => p.recordIdForValidation === parentId);
            if (parent) {
                if (!parent[sectionName]) parent[sectionName] = [];
                parent[sectionName].push(newItem);
            }
        } else {
            // Adding root item
            if (!this.data[sectionName]) this.data[sectionName] = [];
            this.data[sectionName].push(newItem);
        }
        
        this.clearValidationErrors();
    }
    
    handleItemChange(event) {
        const sectionName = event.target.dataset.section;
        const itemId = event.target.dataset.itemId;
        const fieldName = event.target.dataset.field || event.target.name;
        const value = event.target.type === 'checkbox' ? event.target.checked : event.target.value;
        
        const item = this.findItem(sectionName, itemId);
        if (item) {
            item[fieldName] = value;
            
            // Update display name if Name field changes
            if (fieldName === 'Name') {
                item.displayName = value || item.displayName;
            }
            
            // Clear validation errors for this field
            this.clearFieldValidationError(sectionName, itemId, fieldName);
        }
    }
    
    handleDeleteItem(event) {
        const sectionName = event.target.dataset.section;
        const itemId = event.target.dataset.itemId;
        const parentId = event.target.dataset.parentId;
        
        if (parentId) {
            // Deleting child item
            const parentSection = this.findParentSection(sectionName);
            const parentArray = this.data[parentSection.name];
            const parent = parentArray?.find(p => p.recordIdForValidation === parentId);
            if (parent && parent[sectionName]) {
                const index = parent[sectionName].findIndex(item => item.recordIdForValidation === itemId);
                if (index !== -1) {
                    const item = parent[sectionName][index];
                    if (item.Id) {
                        this.deleteRecord(item.Id);
                    } else {
                        parent[sectionName].splice(index, 1);
                    }
                }
            }
        } else {
            // Deleting root item
            const array = this.data[sectionName];
            if (array) {
                const index = array.findIndex(item => item.recordIdForValidation === itemId);
                if (index !== -1) {
                    const item = array[index];
                    if (item.Id) {
                        this.deleteRecord(item.Id);
                    } else {
                        array.splice(index, 1);
                    }
                }
            }
        }
        
        this.clearValidationErrors();
    }
    
    // Save functionality
    async handleSave() {
        if (!this.validateForm()) {
            this.showToast('Error', 'Please fix validation errors before saving', 'error');
            return;
        }
        
        this.isLoading = true;
        
        try {
            const dataToSave = this.prepareDataForSave();
            await this.callApexMethod('saveData', { dataJson: JSON.stringify(dataToSave) });
            this.showToast('Success', 'Data saved successfully', 'success');
            this.clearValidationErrors();
            this.loadData();
        } catch (error) {
            console.error('Error saving data:', error);
            this.showToast('Error', 'Error saving data: ' + error.body.message, 'error');
        } finally {
            this.isLoading = false;
        }
    }
    
    // Cancel functionality
    handleCancel() {
        if (this.originalData && Object.keys(this.originalData).length > 0) {
            this.data = JSON.parse(JSON.stringify(this.originalData));
            this.clearValidationErrors();
            this.showToast('Info', 'Changes have been cancelled', 'info');
        } else {
            this.loadData();
        }
    }
    
    // Validation methods
    validateForm() {
        this.clearValidationErrors();
        let isValid = true;
        
        for (const section of this.componentConfig.sections) {
            const array = this.data[section.name];
            if (array) {
                array.forEach((item, index) => {
                    if (!this.validateItem(section.name, item, index)) {
                        isValid = false;
                    }
                    
                    // Validate child sections
                    if (section.children) {
                        section.children.forEach(childSection => {
                            const childArray = item[childSection.name];
                            if (childArray) {
                                childArray.forEach((childItem, childIndex) => {
                                    if (!this.validateItem(childSection.name, childItem, childIndex, item.recordIdForValidation)) {
                                        isValid = false;
                                    }
                                });
                            }
                        });
                    }
                });
            }
        }
        
        this.hasValidationErrors = !isValid;
        return isValid;
    }
    
    validateItem(sectionName, item, index, parentId = null) {
        const rules = this.validationRules[sectionName];
        if (!rules) return true;
        
        let isValid = true;
        
        // Check required fields
        if (rules.required) {
            rules.required.forEach(fieldName => {
                if (!item[fieldName] || (typeof item[fieldName] === 'string' && item[fieldName].trim() === '')) {
                    this.setFieldValidationError(sectionName, item.recordIdForValidation, fieldName, 'This field is required');
                    isValid = false;
                }
            });
        }
        
        // Check custom validation rules
        if (rules.custom) {
            rules.custom.forEach(validator => {
                if (!validator.validate(item)) {
                    this.setFieldValidationError(sectionName, item.recordIdForValidation, validator.field, validator.message);
                    isValid = false;
                }
            });
        }
        
        return isValid;
    }
    
    // Validation error management
    setFieldValidationError(section, recordId, field, message) {
        const key = `${section}_${recordId}_${field}`;
        this.validationErrors[key] = message;
    }
    
    clearFieldValidationError(section, recordId, field) {
        const key = `${section}_${recordId}_${field}`;
        delete this.validationErrors[key];
    }
    
    clearValidationErrors() {
        this.validationErrors = {};
        this.hasValidationErrors = false;
    }
    
    getFieldError(section, recordId, field) {
        const key = `${section}_${recordId}_${field}`;
        return this.validationErrors[key] || '';
    }
    
    hasFieldError(section, recordId, field) {
        return !!this.getFieldError(section, recordId, field);
    }
    
    // Utility methods
    createNewItem(sectionName, parentId = null) {
        // Override in child classes to create appropriate new items
        const tempId = this.generateTempId();
        return {
            Id: null,
            recordIdForValidation: tempId,
            displayName: `New ${sectionName}`,
            isNew: true
        };
    }
    
    generateTempId() {
        return 'temp_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);
    }
    
    findItem(sectionName, itemId) {
        // Find item in root sections
        const rootArray = this.data[sectionName];
        if (rootArray) {
            const item = rootArray.find(i => i.recordIdForValidation === itemId);
            if (item) return item;
        }
        
        // Find item in child sections
        for (const section of this.componentConfig.sections) {
            const array = this.data[section.name];
            if (array) {
                for (const parent of array) {
                    if (section.children) {
                        for (const childSection of section.children) {
                            const childArray = parent[childSection.name];
                            if (childArray && childSection.name === sectionName) {
                                const item = childArray.find(i => i.recordIdForValidation === itemId);
                                if (item) return item;
                            }
                        }
                    }
                }
            }
        }
        
        return null;
    }
    
    findParentSection(childSectionName) {
        for (const section of this.componentConfig.sections) {
            if (section.children) {
                const childSection = section.children.find(c => c.name === childSectionName);
                if (childSection) return section;
            }
        }
        return null;
    }
    
    prepareDataForSave() {
        // Override in child classes to prepare data for save
        return {
            recordId: this.recordId,
            ...this.data
        };
    }
    
    async deleteRecord(recordId) {
        this.isLoading = true;
        try {
            await this.callApexMethod('deleteRecord', { recordId });
            this.showToast('Success', 'Record deleted successfully', 'success');
            // Don't automatically reload data - let child components handle data updates manually
            // This prevents losing unsaved changes in other records
        } catch (error) {
            this.showToast('Error', 'Error deleting record: ' + error.body.message, 'error');
            throw error; // Re-throw so child components can handle the error
        } finally {
            this.isLoading = false;
        }
    }
    
    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title,
            message,
            variant
        });
        this.dispatchEvent(event);
    }
    
    // Computed properties for labels
    get sectionsWithCounts() {
        return this.componentConfig.sections.map(section => ({
            ...section,
            count: this.data[section.name]?.length || 0,
            label: `${section.label} (${this.data[section.name]?.length || 0})`,
            items: (this.data[section.name] || []).map(item => ({
                ...item,
                childSections: section.children ? section.children.map(childSection => ({
                    ...childSection,
                    items: item[childSection.name] || [],
                    count: item[childSection.name]?.length || 0,
                    label: `${childSection.label} (${item[childSection.name]?.length || 0})`
                })) : []
            }))
        }));
    }
}