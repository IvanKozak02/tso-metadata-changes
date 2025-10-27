import { api, LightningElement, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import pubsub from 'c/caPubsubCmp';
import { CurrentPageReference, NavigationMixin } from "lightning/navigation";
import { subscribe, unsubscribe, onError, setDebugFlag, isEmpEnabled } from 'lightning/empApi';

//import { NavigationMixin } from 'lightning/navigation';
import TIME_ZONE from '@salesforce/i18n/timeZone';
import CACertificateURL from '@salesforce/label/c.CACertificateURL';
import CANavigationURL from '@salesforce/label/c.CANavigationURL';
import CAMessageonExceptions from '@salesforce/label/c.CAMessageonExceptions';
import CAMessageonSuccessfulEntities from '@salesforce/label/c.CAMessageonSuccessfulEntities';
import CAMessageonFailedEntities from '@salesforce/label/c.CAMessageonFailedEntities';
import CAErrorMessage from '@salesforce/label/c.CAErrorMessage';
import CAMessageonBrokerReview from '@salesforce/label/c.CAMessageonBrokerReview';
import CAMessageonEntitySize_Claims from '@salesforce/label/c.CAMessageonEntitySize_Claims';
import { refreshApex } from '@salesforce/apex';
// Importing Apex Method
import fetchAccts from "@salesforce/apex/CAScreeningResultsController.fetchLatestScreenedAccounts";
import getLatestResults from "@salesforce/apex/CAScreeningResultsController.getCALatestResults";
import getRecordTypeNameLWC from "@salesforce/apex/CAScreeningResultsController.getRecordTypeNameLWC";
import updateComplianceScreening from "@salesforce/apex/CAScreeningResultsController.updateComplianceScreening";
import updateSanctions from '@salesforce/apex/CAScreeningResultsController.updateSanctions';
import fetchUserDetails from '@salesforce/apex/CAScreeningResultsController.fetchUserDetails';
import getUserInfoDetails from '@salesforce/apex/CAScreeningResultsController.getUserInfoDetails';
import { APPLICATION_SCOPE, publish, MessageContext } from "lightning/messageService";

// Defining column configuration for the dataList table
const COLUMN_CONFIG = [
    {
        label: 'Sanctions Result',
        fieldName: 'CACertificate',
        type: 'url',
        typeAttributes: {
            label: 'CA Certificate',
            fieldName: 'ComplyAdvantage_Certificate__c',
            target: '_blank'
        }
    },
    {
        label: 'EntityTypeName',
        fieldName: 'Name',
        type: 'text'
    },
    {
        label: 'Entity Type',
        fieldName: 'Entity_Type__c',
        type: 'text'
    },

    {
        label: 'Match Status',
        fieldName: 'Match_Status__c',
        type: 'tooltip',
        typeAttributes: {
            text: { fieldName: 'Match_Status__c' },
            tooltip: { fieldName: 'Match_Status__c' },
            date: { fieldName: 'Updated_Date__c' },
            id: { fieldName: 'Id' }
        }
    },
    {
        label: 'Link to CA',
        fieldName: 'CAUrl',
        type: 'url',
        typeAttributes: {
            label: 'Link to CA',
            fieldName: 'Share_URL__c'
        }
    },
    {
        label: 'Notes/Comments',
        fieldName: 'Notes__c',
        type: 'textarea',
        editable: true
    },
    {
        label: 'Screened By',
        fieldName: 'Screened_By__c',
        type: 'text'
    },
    {
        label: 'Screened Date&Time',
        fieldName: 'ScreeningDate',
        type: 'text'
    }
];
const BUTTON_LABEL = 'Run Compliance Check';
const REVIEW_BUTTON_LABEL='Assign for Review';
const BACK_LABEL = 'Back to Record';
const BASE_URL_CA = CANavigationURL;
const CA_CERTIFICATE_URL = CACertificateURL;
const CA_CHECK_MESSAGE_EXCEPTIONS=CAMessageonExceptions;
const CA_CHECK_MESSAGE_SUCCESS=CAMessageonSuccessfulEntities;
const CA_CHECK_MESSAGE_ERROR=CAMessageonFailedEntities;
const CA_MESSAGE_BROKER_VALUE=CAMessageonBrokerReview;
const CA_MESSAGE_RECORD_SIZE=CAMessageonEntitySize_Claims;
const VIEW_ALL = 'View All';
const ERROR_MSG = CAErrorMessage;
const SANCTION_CHANNEL = "/data/CA_Screening_on_Account__ChangeEvent";
const CERTIFICATE_TYPE = 'Company';
export default class CaSanctionListViewCmp extends NavigationMixin(LightningElement) {
    // To get record id from the page
    @api recordId;
    currentRecordId;
    // To get object name from the page
    @api objectApiName;
    // To store dataList being displayed
    @track tableData = [];
    users=[];
    isTableReady = false;
    isSpinner = true;
    stopSpinner = false;
    showSuccess = false;
    showSuccessforAdditional = false;
    get disableButton() {
        return !this.isTableReady;
    }

    // To store column configuration
    @track tableColumns = [];
    @track sectionLabel;
    // To track is the record has error
    isError;
    // To store if component is in record page or not
    isInRecordPage;
    // To store text to be displayed on UI
    label = {
        // sectionLabel : SECTION_LABEL,
        buttonLabel: BUTTON_LABEL,
        reviewButton: REVIEW_BUTTON_LABEL,
        backLabel: BACK_LABEL,
        viewAllLabel: VIEW_ALL,
        error: ERROR_MSG,
    };

    isEdit;

    changeList = [];
    selectedRows = [];
    clearListData = [];
    @track draftValues = [];
    @track isModalOpen=false;
    @track currentUserName;
    @track selectedOption;
    recordsList;
    isWiredData = false;
    recordypeName;
    url;
    KYCCheckValue;
    currentPageReference;
    @api recordcheck;
    labelValue;
    @api strTitle = 'Due Diligence Screening';
    @api displayEntity = false;
    @api checkBoxEntity = false;
    displayEntityCheck = false;
    checkBoxRender = false;
    buttonCheck = false;
    objectName;
    checkBoxRenderforViewAll;
    @wire(MessageContext)
    messageContext;
    @wire(CurrentPageReference)
    setCurrentPageReference(currentPageReference) {
        this.currentPageReference = currentPageReference;
        this.isWiredData = true;
        if (this.connected) {
            this.handleDataforViewAll();
            this.isTableReady = false;
            this.isSpinner = true;
            let ColumnValues = JSON.stringify([...COLUMN_CONFIG]);
            let labelReplace;
                labelReplace = ColumnValues.replace('EntityTypeName', 'Account');
            this.labelValue = JSON.parse(labelReplace);
            this.isEdit = false;
            this.tableColumns = [...this.labelValue];
            //checking whether the section is AdditionalEntities and adding the extra coumn
            if (this.displayEntityCheck == false) {
                this.strTitle = 'Due Diligence Screening';
            }
            //calling the apex method to display all the sanction results in View all
            fetchAccts({ recordId: this.recordId, recordLimitCheck: false })
                .then((result) => {
                    this.isTableReady = true;
                    this.isSpinner = false;
                    this.recordypeName = result.recordTypeName;
                    getRecordTypeNameLWC({ accId: this.recordId })
                        .then((result) => {
                                this.sectionLabel = this.strTitle;
                                let tempColumns = [...this.tableColumns];
                                this.tableColumns = [...tempColumns];
                            
                        })
                        .catch((error) => {
                        });

                })
                .catch((error) => {
                    this.error = error;
                });

        }
        else {
            this.generateUrlOnConnected = true;
        }
    }
    
    //method for handling the data in View all
    handleDataforViewAll() {
        var pageRef = this.currentPageReference;
        var sanctionRecordId = pageRef.state.c__recordId;
        this.objectName = pageRef.state.c__objectAPIName;
        this.displayEntityCheck = pageRef.state.c__displayCheck;
        this.recordId = sanctionRecordId;
        this.checkBoxRender=true;
    }
    connectedCallback() {
        this.checkBoxRender = this.checkBoxEntity;
        this.buttonCheck = this.checkBoxEntity;
        // Register error listener
        this.registerErrorListener();
        // Subscribing to Sanctions channel to check if any new dataList is available
        this.handleSubscribe();
    
        // Calling apex method to get required record 
        if (this.objectApiName) {
            let ColumnValues = JSON.stringify([...COLUMN_CONFIG]);
            let labelReplace;
                labelReplace = ColumnValues.replace('EntityTypeName', 'Account');
            this.labelValue = JSON.parse(labelReplace);
            this.isEdit = false;
            this.tableColumns = [...this.labelValue];
            this.isInRecordPage = true;
            //calling the apex method to display the latest sanction result in the table
            fetchAccts({ recordId: this.recordId, recordLimitCheck : true })
                .then((result) => {
                    this.isSpinner = false;
                    this.isTableReady = true;
                    this.recordypeName = result.recordTypeName;
                    this.handleResults(result);
                    getRecordTypeNameLWC({ accId: this.recordId })
                        .then((result) => {
                                this.sectionLabel = this.strTitle;
                                let tempColumns = [...this.tableColumns];
                                this.tableColumns = [...tempColumns];
                        })
                        .catch((error) => {
                        });
                })
                .catch((error) => {
                    this.error = error;
                });
        }
        else {
            this.isInRecordPage = false;
            this.connected = true;
            this.isWiredData = false;
            this.handleDataforViewAll();
            let ColumnValues = JSON.stringify([...COLUMN_CONFIG]);
            let labelReplace;
                labelReplace = ColumnValues.replace('EntityTypeName', 'Account');
            this.labelValue = JSON.parse(labelReplace);
            this.isEdit = false;
            this.tableColumns = [...this.labelValue];
            //calling the apex method to display all the sanction results in view all page
            fetchAccts({ recordId: this.recordId, recordLimitCheck : false })
                .then((result) => {
                    this.isTableReady = true;
                    this.isSpinner = false;
                    this.recordypeName = result.recordTypeName;
                    this.handleResults(result);
                    getRecordTypeNameLWC({ accId: this.recordId })
                        .then((result) => {
                                this.sectionLabel = this.strTitle;
                                let tempColumns = [...this.tableColumns];
                                this.tableColumns = [...tempColumns];
                        })
                        .catch((error) => {
                        });

                })
                .catch((error) => {
                    this.error = error;
                });
        }
        // Setting up redirection link       
        let cmpDef = {
            componentDef: "c:CaSanctionListViewCmp",
            state: {
                c__recordId: this.recordId,
                c__objectAPIName: this.objectApiName,
                c__displayCheck: this.displayEntity,
                c__checkBox: this.checkBoxRender,
                c__reload: Date.now()
            }
        };
        let encodedDef = btoa(JSON.stringify(cmpDef));
        this.viewAllPage = {
            type: "standard__webPage",
            attributes: {
                url: "/one/one.app#" + encodedDef
            }
        };
        fetchUserDetails()
        .then((result) => {
            console.log('data----'+JSON.stringify(result));
            this.users=result;
        })
        .catch((error) => {
            this.error = error;
        });
        this[NavigationMixin.GenerateUrl](this.viewAllPage)
            .then(url => this.url = url);
    }
    renderedCallback() {
        if (!this.hasRendered || this.currentRecordId != this.recordId) {
            if (this.objectApiName) {
                this.isInRecordPage = true;
                fetchAccts({ recordId: this.recordId, recordLimitCheck : true})
                    .then((result) => {
                        this.handleResults(result);
                    })
                    .catch((error) => {
                        this.error = error;
                    });
            }
            else {
                this.isInRecordPage = false;
                fetchAccts({ recordId: this.recordId, recordLimitCheck : false })
                    .then((result) => {
                        this.handleResults(result);

                    })
                    .catch((error) => {
                    });
            }

        }
        this.hasRendered = true;
    }
    //method to navigate to the view all page on click of View All link
    handleViewAll() {
        this[NavigationMixin.Navigate](this.viewAllPage);

    }
     get radioOptions() {
        console.log('users---'+this.users);
        return this.users.map(user => ({ label: user, value: user }));
    }
   
    saveHandleAction(event) {
        let idValue;
        const updatedFields = event.detail.draftValues;
        console.log('updatedFields----'+JSON.stringify(updatedFields));
        // Prepare records to update
        const updatedRecords = updatedFields.map(updatedField => {
            idValue=updatedField.Notes__c;
            return { Id: updatedField.Id, ...updatedField };
        });
      
       if(idValue!=''){
        console.log('notnull----'+idValue);
        // Perform the update on the server
        updateSanctions({ updatedSanctions: updatedRecords })
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Record updated successfully',
                        variant: 'success',
                    })
                );
            })
            .catch(error => {
                console.error('Error updating Record', error);
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: 'Error updating Record',
                        variant: 'error',
                    })
                );
            });
        }
        else
        { 
            console.log('null----'+idValue);
            this.dispatchEvent(
            new ShowToastEvent({
                title: 'Warning',
                message: 'Please enter the comments to save',
                variant: 'warning',
            })
            );
            
        }
 
        // Clear draft values
        this.draftValues = [];
    }

    handleSelect(event) {
        let tempList = [];
        event.detail.selectedRows.forEach(row => {
            tempList.push(row.Id);
        });
        this.selectedRows = [...tempList];
    }
    handleRadioChange(event)
    {
        const selectedOption = event.detail.value;
        this.currentUserName=selectedOption;
    }
    handleReviewAction()
    {
        if(this.selectedRows.length===0)
        {
            let evt;
            evt = new ShowToastEvent({
                title: 'Info',
                message: 'Please select atleast one entity to send it for Review',
                duration: '5000',
                variant: 'info',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            this.isSpinner = false;
			this.isTableReady = true; 
        }
        else{
        this.isModalOpen=true;
        }

    }
    submitDetails()
    {      
        if(this.currentUserName==null)
        {
            let evt;
            evt = new ShowToastEvent({
                title: 'Info',
                message: 'Please select atleast one User to proceed',
                duration: '5000',
                variant: 'info',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
        }
        else{
        getUserInfoDetails({userName:this.currentUserName,sanctionId:this.selectedRows})
        .then((result) => {
            this.isModalOpen=false;
        })
        .catch((error) => {
            this.error = error;
        });
    }
    }
    closeModal()
    {
        this.isModalOpen=false;
        console.log('currentUserName--sasj'+this.currentUserName);
        this.currentUserName=null;
    }
    //method to initiate the rescreening on click of ComplyAdvantage Check button 
    //in Due Diligence section
    handleRecheck() {
        this.recordsList = this.recordId;
        this.isTableReady = false;
        this.isSpinner = true;
        if (this.selectedRows.length === 0) {
            let evt;
            evt = new ShowToastEvent({
                title: 'Info',
                message: CA_MESSAGE_RECORD_SIZE,
                duration: '5000',
                variant: 'info',
                mode: 'dismissable'
            });
            this.dispatchEvent(evt);
            this.isSpinner = false;
			this.isTableReady = true;
		}
        else 
        {
        this.isTableReady = false;
        this.isSpinner = true;
        getLatestResults({ recordId: this.selectedRows})
            .then((result) => {
                    let evt;
                    evt = new ShowToastEvent({
                        title: 'Success',
                        message: CA_CHECK_MESSAGE_SUCCESS,
                        duration: '5000',
                        variant: 'success',
                        mode: 'dismissable'
                    });
                    this.dispatchEvent(evt);
                    this.isSpinner = false;
                    this.isTableReady = true;
            })
            .catch((error) => {
                let evt;
                evt = new ShowToastEvent({
                    title: 'Something went wrong',
                    message: CA_CHECK_MESSAGE_EXCEPTIONS,
                    duration: '5000',
                    variant: 'error',
                    mode: 'dismissable'
                });
                this.dispatchEvent(evt);
                this.error = error;
                this.isTableReady = true;
                this.isSpinner = false;
            });
        }
    }
    //method to go back to the previous screen on click "Back to Record" button
    handleBack() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.recordId,
                objectApiName: 'Account',
                actionName: 'view'
            },
        });
    }
    //method to handle all the Sanction Results in Compliance Check tab and in View all page
    handleResults(result) {
        let tempList = [];
        result.forEach(sanction => {
            let tempObj = Object.assign({}, sanction);
            if (tempObj.Id == null) {
                tempObj.Id = tempObj.ChangeEventHeader.recordIds[0];
            }
            if (tempObj.Match_Status__c != 'Error') {
                var strDateTime = tempObj.Screening_Date__c;
                let tempColumn1 = [];
                tempObj.CAUrl = BASE_URL_CA + tempObj.SearchReference_Id__c;
                tempObj.CACertificate = CA_CERTIFICATE_URL + tempObj.Id + '&CertificateType=' + CERTIFICATE_TYPE;
                var myDateString = new Date(strDateTime);
                const timeZone = TIME_ZONE;
                var mydate = myDateString.toLocaleString("en-US", { timeZone: timeZone })
                tempObj.ScreeningDate = mydate;
                this.tableColumns.forEach(column => {
                    column.cellAttributes = {
                        class: 'slds-text-color_default'
                    }
                    tempColumn1.push(column);


                });
                this.tableColumns = tempColumn1;
                this.isError = false;
            }
            else if (tempObj.Match_Status__c === 'Error') {
                let tempColumn = [];
                var strDateTime = tempObj.Screening_Date__c;
                var myDateString = new Date(strDateTime);
                const timeZone = TIME_ZONE;
                var mydate = myDateString.toLocaleString("en-US", { timeZone: timeZone })
                tempObj.ScreeningDate = mydate;
				tempObj.CAUrl = null;
                tempObj.CACertificate = null;
                this.tableColumns.forEach(column => {
                    column.cellAttributes = {
                        class: 'slds-text-color_error'
                    }
                    tempColumn.push(column);

                });
                this.tableColumns = tempColumn;
                this.isError = true;
            }
            tempList.push(tempObj);
            console.log('tempList---'+JSON.stringify(tempList));
        });
        if (this.currentRecordId != this.recordId) {
            this.tableData = [...tempList];
            console.log('tabelDataif---'+JSON.stringify(this.tableData));
        }
        else if (!this.isInRecordPage && this.tableData.length
            && this.tableData[0].ScreeningDate !== tempList[0].ScreeningDate
            && this.currentRecordId == this.recordId) {
            tempList.push(...this.tableData);
            this.tableData = [...tempList];
            console.log('tabelDataelseif---'+JSON.stringify(this.tableData));
        }
        else {
            this.tableData = [...tempList];
            console.log('tabelDataelse---'+JSON.stringify(this.tableData));
        }
        this.currentRecordId = this.recordId;
    }

    handlePicklistChange(event) {
        this.isEdit = true;
        let changeEvt = {
            id: event.detail.data.context,
            Broker_Review__c: event.detail.data.value
        };
        this.changeList.push(changeEvt);
    }

    handleCancel() {
        this.isEdit = false;
    }
    
    //method to save the broker review values for Household recordtype in Account 
    //under the Due Diligence section 
    handleSaveEntity(event) {
        updateComplianceScreening({ records: JSON.stringify(this.changeList), accountId: this.recordId })
            .then(() => {
                const evt = new ShowToastEvent({
                    title: 'Success',
                    message: 'Record saved successfully',
                    duration: ' 5000',
                    variant: 'success',
                    mode: 'dismissable'
                });
                this.dispatchEvent(evt);
                this.recordcheck = true;
                let message = 'true';
                pubsub.fire('simplevt', message);

            })
            .catch((error) => {
                let evt;
                    evt = new ShowToastEvent({
                        title: 'Something went wrong',
                        message: CA_MESSAGE_BROKER_VALUE,
                        duration: ' 5000',
                        variant: 'error',
                        mode: 'dismissable'
                    });
                this.dispatchEvent(evt);
            });

        this.isEdit = false;
    }

    // Handles closing and opening of section panels
    handleSectionToggle(event) {
        // Querying the associated elements for which event was fired
        let targetId = event.target.dataset.sectionId;
        let section = this.template.querySelector('[data-id="' + targetId + '"]');
        let downarrow = this.template.querySelector(
            '[data-id="' + targetId + '-hide"]'
        );
        let rightarrow = this.template.querySelector(
            '[data-id="' + targetId + '-show"]'
        );

        // Toggling the state of the section
        if (section.style.display === "none") {
            section.style.display = "block";
            downarrow.style.display = "inline-block";
            rightarrow.style.display = "none";
        } else {
            section.style.display = "none";
            downarrow.style.display = "none";
            rightarrow.style.display = "inline-block";
        }
    }
    // Methods to track real time change on Sanctions object

    // Handles subscribe button click
    handleSubscribe() {
        // Callback invoked whenever a new event message is received
        let parentClass = this;
        const messageCallback = function (response) {
            let responseList = [];
            //checking whether the sobject name is Account or Claim
            if (parentClass.objectApiName == 'Account') {
               
                if (response.data.payload.ChangeEventHeader.changeType === 'CREATE'
                    && (response.data.payload.Account__c === parentClass.recordId)
                    && response.data.payload.SearchReference_Id__c != null) {
                    
                    //responseList=[...parentClass.tableData]; 
										parentClass.tableData.forEach((row) => {
												if(row.Entity_Type__c != response.data.payload.Entity_Type__c) {
														responseList.push(row);
												}
										});
                    console.log('responseListbefore---'+JSON.stringify(responseList));
                    responseList.push(response.data.payload);
                    console.log('responseList---'+JSON.stringify(responseList));
                    parentClass.handleResults(responseList);
                    parentClass.isTableReady = true;
                    parentClass.isSpinner = false;
                    if (parentClass.showSuccess === true) {
                        const evt = new ShowToastEvent({
                            title: 'Success',
                            message: CA_CHECK_MESSAGE_SUCCESS,
                            duration: ' 5000',
                            variant: 'success',
                            mode: 'dismissable'
                        });
                        parentClass.dispatchEvent(evt);
                        parentClass.isTableReady = true;
                        parentClass.isSpinner = false;
                    }
                    parentClass.showSuccess = false;
                    pubsub.fire('simplevt', 'true');

                }
                let sanctionResponseList = [];
                let remainingSanctionResponseList = [];
                    let recordId = response.data.payload.ChangeEventHeader.recordIds[0];
                if (response.data.payload.ChangeEventHeader.changeType === 'UPDATE'
                )
                 {
                    for (let obj of parentClass.tableData) {
                        if (obj.Id == recordId) {
                            if (response.data.payload.Notes__c) {
                                obj.Notes__c = response.data.payload.Notes__c;
                            }
                            
                            sanctionResponseList.push(obj);
                        }
                        else {
                            remainingSanctionResponseList.push(obj);
                        }
                    }
                    responseList.push(...sanctionResponseList);
                    responseList.push(...remainingSanctionResponseList);
                    parentClass.handleResults(responseList);
                
            }
                if (response.data.payload.ChangeEventHeader.changeType === 'CREATE'
                    && response.data.payload.Account__c === parentClass.recordId
                    && response.data.payload.Match_Status__c === 'Error') {
                    responseList.push(response.data.payload);
                    parentClass.handleResults(responseList);
                    parentClass.isTableReady = true;
                    parentClass.isSpinner = false;
                    if (parentClass.showSuccess === true) {
                        const evt = new ShowToastEvent({
                            title: 'Error',
                            message: CA_CHECK_MESSAGE_ERROR,
                            duration: ' 5000',
                            variant: 'error',
                            mode: 'dismissable'
                        });

                        parentClass.dispatchEvent(evt);
                        parentClass.isTableReady = true;
                        parentClass.isSpinner = false;
                    }
                    parentClass.showSuccess = false;
                    pubsub.fire('simplevt', 'true');

                }
            }
 
        };
        // Invoke subscribe method of empApi. Pass reference to messageCallback
        subscribe(SANCTION_CHANNEL, -1, messageCallback).then((response) => {
            // Response contains the subscription information on subscribe call
            this.subscription = response;
        });

    }
    // Handles unsubscribe button click
    handleUnsubscribe() {

        // Invoke unsubscribe method of empApi
        unsubscribe(this.subscription, (response) => {
            // Response is true for successful unsubscribe
        });
    }

    registerErrorListener() {
        // Invoke onError empApi method
        onError((error) => {
            // Error contains the server-side error
        });
    }
}