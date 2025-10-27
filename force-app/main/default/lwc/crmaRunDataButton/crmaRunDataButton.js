import { LightningElement } from 'lwc';
import { ingestDataConnector } from 'lightning/analyticsWaveApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

// Custom Labels
import connectorId from '@salesforce/label/c.CRMA_Data_Connector_Id'; 
import Success_Running_Data_Connector from "@salesforce/label/c.Success_Running_Data_Connector";
import Error_Running_Data_Connector from "@salesforce/label/c.Error_Running_Data_Connector";
import CRMA_Refresh_Button_Label from "@salesforce/label/c.CRMA_Refresh_Button_Label";

export default class CrmaRunDataButton extends LightningElement {
    labels = {
        CRMA_Refresh_Button_Label
    }
    async runDataRefresh() {
        try {
            const response  = await ingestDataConnector({ connectorIdOrApiName : connectorId });
            console.log(response);
            this.showToast('success', Success_Running_Data_Connector, 'success');
        } catch (error) {
            this.showToast(Error_Running_Data_Connector, error.body.message, 'error');
        }
	}

    showToast(title, message, variant) {
		this.dispatchEvent(
			new ShowToastEvent({
				title,
				message,
				variant
			})
		);
	}
}