import { api, LightningElement, track } from 'lwc';
import getCommentsfromCA from '@salesforce/apex/CACommentsController.getCommentsfromCAMethod';
import { refreshApex } from '@salesforce/apex';
export default class CaTooltipCmp extends LightningElement {
    @api text;
    @api tooltip;
    @api date;
    refreshTable;
    @api noComments;
    @api displayComments = false;
    @api displayMessagefornoComments = false;
    @api errorMessage = false;
    @track mapData=[];
    @track conts=[];
    @track isModalOpen = false;
    @api id;
    @api CAComments;
    @api CAUpdatedDate;
    isRendered = false;
    @api error = 'No Response from CA, please try after sometime';
    tooltipText;
    showTooltip = false;
    connectedCallback() {
        this.showTooltip = false;
        if (this.tooltip === 'Potential Match' ||
            this.tooltip === 'No Match' || this.tooltip === 'True Positive' ||
            this.tooltip === 'False Positive' || this.tooltip === 'True Positive - Approve' ||
            this.tooltip === 'True Positive - Reject' || this.tooltip === 'Unknown') {
            this.showTooltip = true;
        }
    }
    handleClick(event) {
        const recId = this.id.substring(0, 18);
        getCommentsfromCA({ complianceId: recId })
            .then(result => { 
                this.conts=result.caCommentsList;   
                console.log('contsca----'+JSON.stringify(this.conts));              
                var listResult = result.commentlist;
                this.displayComments = true;
                this.errorMessage = false;
                this.displayMessagefornoComments = false;

                if (this.conts != null) {
                    this.mapData=this.conts;
                    console.log('conts--'+JSON.stringify(this.mapData));
                    this.isModalOpen = true;
                }
                if (listResult != '') {
                    this.displayMessagefornoComments = true;
                    this.displayComments = false;
                    this.errorMessage = false;
                    this.noComments = 'No Comments from Compliance';
                    this.isModalOpen = true;
                }
            })

            .catch(error => {
                this.displayComments = false;
                this.errorMessage = true;
                this.error = error;
            });
    }
    closeModal(event) {
        this.isModalOpen = false;
        this.mapData=[];
    }
}