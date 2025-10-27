import { LightningElement, track, wire, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord, getFieldValue, updateRecord } from 'lightning/uiRecordApi';
import HIGH_RISK from '@salesforce/schema/Account.High_Risk_Country_Check__c';
import CADisclaimerMessage from '@salesforce/label/c.CADisclaimerMessage';
import CADisclaimerMessageforHighRisk from '@salesforce/label/c.CADisclaimerMessageforHighRisk';
const MESSAGE=CADisclaimerMessage;
const MESSAGE1=CADisclaimerMessageforHighRisk;
const FIELDS=[HIGH_RISK];
export default class CaDisclaimerPopupCmp extends LightningElement {
    label = {
		screenedMessage : MESSAGE,
        highRiskMessage : MESSAGE1
	};
    @api recordId;
    messageforHighRisk=false;
    messageforScreeningResults=false;
    @track isModalOpen;
    connectedCallback() {

        this.isModalOpen = true;
    }
    @wire(getRecord, { recordId: '$recordId', fields: [HIGH_RISK] })
    wiredRecord({ error, data }) {
        const paramField1 = getFieldValue(data, HIGH_RISK);
        if(paramField1 && paramField1 != undefined)
        {
      this.messageforHighRisk=true;
      this.messageforScreeningResults=false;
        }
        if(!paramField1 && paramField1 != undefined)
        {
            this.messageforScreeningResults=true;
            this.messageforHighRisk=false;
        }
    }

    closeModal() {
        this.isModalOpen = false;
    }
    
}