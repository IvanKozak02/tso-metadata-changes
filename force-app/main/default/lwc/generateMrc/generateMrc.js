import { LightningElement, api } from "lwc";
import { showNotification } from "novu/util";
import { createRecord } from 'lightning/uiRecordApi';
import createDynamicForm from "@salesforce/apex/MrcGenerationService.createDynamicForm";
import callDocomotion from "@salesforce/apex/MrcGenerationService.callDocomotion";
import Successfully_Generated_the_MRC from '@salesforce/label/c.Successfully_Generated_the_MRC';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class GenerateMrc extends LightningElement {
    @api recordId;
    showSpinner = false;

    async handleProceed() {
        this.showSpinner = true;
        try {
            const fields = await createDynamicForm({ recordId: this.recordId });
            const recordInput = { apiName: 'Dynamic_Form__c', fields };
            const dynamicForm = await createRecord(recordInput);
            const response = await callDocomotion({ dynamicFormId: dynamicForm.id, recordId: this.recordId });
            const success = response && response.startsWith('068'); //prefix of ContentVersion
            let title = success ? 'Success' : 'Error';
            let variant = success ? 'success' : 'error';
            let msg = success ? Successfully_Generated_the_MRC : response;
            showNotification({ title, variant, msg, context: this });
            if (success) {
                this.handleClose();
            }
        } catch (error) {
            console.log(error.message)
            showNotification({ title: 'Error', variant: 'error', msg: error.message, context: this });
        }

        this.showSpinner = false;
    }

    handleClose() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}