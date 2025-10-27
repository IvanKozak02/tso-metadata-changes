import { LightningElement, api, track } from 'lwc';
import checkRenewalRecords from "@salesforce/apex/UndoRenewalController.buttonvisibility";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class UndoRenewal extends LightningElement {

@api recordId;
showButton = false;
flowName = '';

connectedCallback() {
    this.checkData();
}

checkData() {
    console.log('recordId: ' + this.recordId);

    checkRenewalRecords({policyHeaderId: this.recordId})
        .then(result => {
            console.log('result: ' + result);
            if(result === true) {
                this.showButton = true;
            }
            else {
                this.showButton = false;
            }
            console.log('showbutton: ' + this.showButton);
        });
        
}


handleClick(event) {
    console.log('AfterClickrecordId: ' + this.recordId);
    this.flowName = 'Undo_Renewal_Process';

}
handleStatusChange(event) {
    this.flowName = '';
console.log(event.detail.outputVariables);
console.log(event.detail.outputVariables.length);
    if (event.detail.status === "FINISHED_SCREEN" && event.detail.outputVariables) {   
console.log(event.detail.outputVariables[0].value+'Success');
const outputVariables = event.detail.outputVariables;
      for (let i = 0; i < outputVariables.length; i++) {
        const outputVar = outputVariables[i];
			if(outputVar.value===null)
{
const evt = new ShowToastEvent({
            title: 'Success',
            message: 'Undo Renwal is successfully completed',
            variant: 'success',
        });
        this.dispatchEvent(evt);
}
else
{
const Errorevt = new ShowToastEvent({
            title: 'Error',
            message: outputVar.value,
            variant: 'error',
        });
        this.dispatchEvent(Errorevt);
}			
}
        
    } 

/*else if (event.detail.status === 'FINISHED' && event.detail.outputVariables.length>0)
{
console.log(event.detail.outputVariables[0].value+'Error Failure');
const Errorevt = new ShowToastEvent({
            title: 'Error',
            message: event.detail.outputVariables[0].value,
            variant: 'error',
        });
        this.dispatchEvent(Errorevt);
}*/
else if (event.detail.status === "ERROR") {            
        console.log('Error...!!!');
console.log(event.detail.errors[0].message);
const Errorevt = new ShowToastEvent({
            title: 'Error',
            message: event.detail.errors[0].message,
            variant: 'error',
        });
        this.dispatchEvent(Errorevt);
    }
}

get inputVariables() {
    console.log('AfterClickrecordId: ' + this.recordId);
    return [
        {
            name: 'inputId',
            type: 'String',
            value: this.recordId
        }
    ];
}
}