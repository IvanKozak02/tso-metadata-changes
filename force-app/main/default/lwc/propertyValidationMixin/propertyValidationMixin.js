/**
 * Generic Property Validation Mixin
 * Provides validation functionality that can be used across all property components
 */

import { track } from 'lwc';

export const PropertyValidationMixin = (BaseClass) => class extends BaseClass {
    // Validation state
    @track validationErrors = {};
    @track hasValidationErrors = false;

    /**
     * Validates form based on validation rules defined in child components
     * @returns {boolean} - true if valid, false if errors found
     */
    validateForm() {
        this.clearValidationErrors();
        let isValid = true;

        // Get validation rules from child component
        const validationRules = this.validationRules;
        
        if (!validationRules) {
            console.warn('No validation rules defined in component');
            return true;
        }

        // Validate each section
        Object.keys(validationRules).forEach(sectionName => {
            const rules = validationRules[sectionName];
            const sectionData = this.data[sectionName];

            if (sectionData && Array.isArray(sectionData)) {
                sectionData.forEach((item, index) => {
                    if (!this.validateItem(sectionName, item, index, rules)) {
                        isValid = false;
                    }
                });
            }
        });

        this.hasValidationErrors = !isValid;
        
        // Apply visual error styling with a slight delay to ensure DOM is updated
        if (!isValid) {
            setTimeout(() => {
                this.applyValidationErrorStyling();
            }, 100);
        }
        
        return isValid;
    }

    /**
     * Validates a single item against the rules
     * @param {string} sectionName - Name of the section (e.g., 'drivers', 'coverages')
     * @param {Object} item - The item to validate
     * @param {number} index - Index of the item in the array
     * @param {Object} rules - Validation rules for this section
     * @returns {boolean} - true if valid, false if errors found
     */
    validateItem(sectionName, item, index, rules) {
        let isValid = true;
        const recordId = item.recordIdForValidation || item.Id || `temp_${index}`;

        // Validate required fields
        if (rules.required) {
            rules.required.forEach(fieldName => {
                if (!this.isFieldValid(item[fieldName])) {
                    this.setValidationError(sectionName, recordId, fieldName, `${this.getFieldLabel(fieldName)} is required`);
                    isValid = false;
                }
            });
        }

        // Validate custom rules
        if (rules.custom) {
            rules.custom.forEach(customRule => {
                if (!customRule.validate(item)) {
                    this.setValidationError(sectionName, recordId, customRule.field, customRule.message);
                    isValid = false;
                }
            });
        }

        return isValid;
    }

    /**
     * Checks if a field value is valid (not empty)
     * @param {*} value - The field value to check
     * @returns {boolean} - true if valid, false if empty
     */
    isFieldValid(value) {
        if (value === null || value === undefined) {
            return false;
        }
        if (typeof value === 'string' && value.trim() === '') {
            return false;
        }
        return true;
    }

    /**
     * Gets a human-readable label for a field
     * @param {string} fieldName - API name of the field
     * @returns {string} - Human-readable label
     */
    getFieldLabel(fieldName) {
        // Convert API names to readable labels
        const labelMap = {
            'Name': 'Name',
            'Name__c': 'Name',
            'Birth_Date__c': 'Date of Birth',
            'Type__c': 'Type',
            'Trailer_Manufacturer__c': 'Trailer Manufacturer',
            'Trailer_Model__c': 'Trailer Model',
            'Engine_Manufacturer__c': 'Engine Manufacturer',
            'Engine_Model__c': 'Engine Model'
        };
        
        return labelMap[fieldName] || fieldName.replace(/__c$/, '').replace(/_/g, ' ');
    }

    /**
     * Sets a validation error for a specific field
     * @param {string} section - Section name
     * @param {string} recordId - Record ID
     * @param {string} field - Field name
     * @param {string} message - Error message
     */
    setValidationError(section, recordId, field, message) {
        const key = `${section}_${recordId}_${field}`;
        this.validationErrors[key] = {
            section: section,
            recordId: recordId,
            field: field,
            message: message
        };
        console.log(`Setting validation error: ${section}/${recordId}/${field} = ${message}`);
    }

    /**
     * Clears all validation errors
     */
    clearValidationErrors() {
        this.validationErrors = {};
        this.hasValidationErrors = false;
        
        // Remove visual error styling
        this.clearValidationErrorStyling();
    }

    /**
     * Clears validation errors for a specific record and its related items
     * @param {string} section - Section name (e.g., 'watercrafts')
     * @param {string} recordId - Record ID to clear errors for
     */
    clearValidationErrorsForRecord(section, recordId) {
        console.log(`Clearing validation errors for ${section}/${recordId}`);
        
        // Find and remove all validation errors for this record
        const keysToRemove = [];
        
        Object.keys(this.validationErrors).forEach(errorKey => {
            const errorData = this.validationErrors[errorKey];
            
            // Remove errors for the exact record match
            if (errorData.section === section && errorData.recordId === recordId) {
                keysToRemove.push(errorKey);
                console.log(`  -> Removing error for ${errorData.section}/${errorData.recordId}/${errorData.field}`);
            }
        });
        
        // Remove the identified error keys
        keysToRemove.forEach(key => {
            delete this.validationErrors[key];
        });
        
        // Update hasValidationErrors flag
        this.hasValidationErrors = Object.keys(this.validationErrors).length > 0;
        
        // Remove visual error styling for the cleared errors
        this.clearValidationErrorStyling();
        
        console.log(`Cleared ${keysToRemove.length} validation errors for ${section}/${recordId}`);
    }

    /**
     * Applies visual error styling to fields with validation errors
     */
    applyValidationErrorStyling() {
        console.log('PropertyValidationMixin: applyValidationErrorStyling called');
        console.log('Validation errors to apply:', this.validationErrors);
        
        Object.keys(this.validationErrors).forEach(errorKey => {
            const errorData = this.validationErrors[errorKey];
            
            console.log(`Applying error styling for: ${errorData.section}/${errorData.recordId}/${errorData.field}`);
            console.log(`  -> message: "${errorData.message}"`);
            
            this.applyFieldErrorStyling(errorData.recordId, errorData.field, errorData.message);
        });
    }

    /**
     * Applies error styling to a specific field
     * @param {string} recordId - Record ID
     * @param {string} fieldName - Field name
     * @param {string} errorMessage - Error message to display
     */
    applyFieldErrorStyling(recordId, fieldName, errorMessage) {
        // Find the input element using data attributes
        const selector = `[data-item-id="${recordId}"][data-field="${fieldName}"]`;
        console.log(`Looking for element with selector: ${selector}`);
        console.log(`  recordId: "${recordId}"`);
        console.log(`  fieldName: "${fieldName}"`);
        const inputElement = this.template.querySelector(selector);
        console.log('Found input element:', inputElement);
        
        // If not found, let's try to find any elements with similar attributes for debugging
        if (!inputElement) {
            console.log('Element not found, searching for similar elements...');
            const allWithItemId = this.template.querySelectorAll(`[data-item-id="${recordId}"]`);
            const allWithField = this.template.querySelectorAll(`[data-field="${fieldName}"]`);
            console.log(`Elements with data-item-id="${recordId}":`, allWithItemId.length);
            console.log(`Elements with data-field="${fieldName}":`, allWithField.length);
        }
        
        if (inputElement) {
            // Add error classes only to the input element itself
            inputElement.classList.add('field-error');
            inputElement.classList.add('slds-has-error');
            
            // Create and insert error message element
            this.createErrorMessage(inputElement, recordId, fieldName, errorMessage);
        }
    }

    /**
     * Creates and inserts an error message element
     * @param {Element} inputElement - The input element to add error message to
     * @param {string} recordId - Record ID
     * @param {string} fieldName - Field name
     * @param {string} errorMessage - Error message text
     */
    createErrorMessage(inputElement, recordId, fieldName, errorMessage) {
        // Remove existing error message
        const existingError = inputElement.parentNode.querySelector(`[data-error-for="${recordId}_${fieldName}"]`);
        if (existingError) {
            existingError.remove();
        }

        // Create new error message element
        const errorMessageElement = document.createElement('div');
        errorMessageElement.className = 'error-message-field slds-form-element__help';
        errorMessageElement.textContent = errorMessage;
        errorMessageElement.setAttribute('data-error-for', `${recordId}_${fieldName}`);
        
        // Apply styling
        errorMessageElement.style.color = '#c23934';
        errorMessageElement.style.fontSize = '0.75rem';
        errorMessageElement.style.display = 'block';
        errorMessageElement.style.marginTop = '0.25rem';
        
        // Insert error message after the input element
        inputElement.parentNode.insertBefore(errorMessageElement, inputElement.nextSibling);
    }

    /**
     * Clears visual error styling from all fields
     */
    clearValidationErrorStyling() {
        // Remove error classes only from input elements (not containers)
        const errorElements = this.template.querySelectorAll('.field-error');
        errorElements.forEach(element => {
            element.classList.remove('field-error', 'slds-has-error');
        });

        // Remove error message elements
        const errorMessages = this.template.querySelectorAll('.error-message-field');
        errorMessages.forEach(message => message.remove());
    }

    /**
     * Override this getter in child components to define validation rules
     * @returns {Object} - Validation rules object
     * Example:
     * get validationRules() {
     *   return {
     *     drivers: {
     *       required: ['Name__c', 'Birth_Date__c'],
     *       custom: [
     *         {
     *           field: 'Birth_Date__c',
     *           validate: (item) => item.Birth_Date__c !== null,
     *           message: 'Date of Birth is required'
     *         }
     *       ]
     *     }
     *   };
     * }
     */
    get validationRules() {
        console.warn('validationRules getter should be overridden in child component');
        return {};
    }

    /**
     * Required field asterisks are now handled natively by Lightning components
     * using the required={...} attribute in the HTML template.
     * This method is no longer needed but kept for backward compatibility.
     */
    applyRequiredFieldAsterisks() {
        // No longer needed - asterisks are handled by Lightning's native required attribute
        return;
    }
};