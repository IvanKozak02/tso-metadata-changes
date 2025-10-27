import { api, LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
// Import message service features required for subscribing and the message channel
import { subscribe, unsubscribe, MessageContext } from 'lightning/messageService';
import additionalEntitiesDataTableMC from '@salesforce/messageChannel/caAdditionalEntitiesDataTableMessageChannel__c';
import CACertificateURL from '@salesforce/label/c.CACertificateURL';
import CANavigationURL from '@salesforce/label/c.CANavigationURL';
import CAMessageforFailedRecords_Individual from '@salesforce/label/c.CAMessageforFailedRecords_Individual';
import CAMessageonFirstTimeScreening_Individual from '@salesforce/label/c.CAMessageonFirstTimeScreening_Individual';
import CAMessageonFailedScreening_Individual from '@salesforce/label/c.CAMessageonFailedScreening_Individual';
import CAMessageonProcessingStatus_Individual from '@salesforce/label/c.CAMessageonProcessingStatus_Individual';
import CAMessageonFirstProcessing_Individual from '@salesforce/label/c.CAMessageonFirstProcessing_Individual';
import CAMessageonCombinedStatus_Individual from '@salesforce/label/c.CAMessageonCombinedStatus_Individual';
import CAMessageonEntitySize_Claims from '@salesforce/label/c.CAMessageonEntitySize_Claims';
import CAMessageonExceptions from '@salesforce/label/c.CAMessageonExceptions';
import CAMessageonSuccessfulEntities from '@salesforce/label/c.CAMessageonSuccessfulEntities';
import CAMessageonFailedEntities from '@salesforce/label/c.CAMessageonFailedEntities';
import CAMessageonBrokerReview from '@salesforce/label/c.CAMessageonBrokerReview';
import TIME_ZONE from '@salesforce/i18n/timeZone';
import { CurrentPageReference } from "lightning/navigation";
// Importing Apex Method
import getData from "@salesforce/apex/CAScreeningonIndividualController.getData";
import deleteComplianceScreening from "@salesforce/apex/CAScreeningonIndividualController.deleteComplianceScreening";
import getSanctionCheckResults from "@salesforce/apex/CAScreeningonIndividualController.getSanctionCheckResults";
import updateIndividuals from '@salesforce/apex/CAScreeningonIndividualController.updateIndividuals';
import updateComplianceScreening from "@salesforce/apex/CAScreeningonIndividualController.updateComplianceScreening";
import getComplianceHistory from "@salesforce/apex/CAScreeningonIndividualController.getComplianceHistory";
import deleteIndividualsList from "@salesforce/apex/CAScreeningonIndividualController.deleteIndividualsList";
import fetchUserDetails from '@salesforce/apex/CAScreeningonIndividualController.fetchUserDetails';
import getUserInfoDetails from '@salesforce/apex/CAScreeningonIndividualController.getUserInfoDetails';
// Defining column configuration for the data table
const COLUMN_CONFIG = [
	{ label: 'Name', fieldName: 'Name__c', type: 'text' },
	{ label: 'Type', fieldName: 'Type__c', type: 'Picklist' },
	{ label: 'Role', fieldName: 'Role__c', type: 'text' },
	{ label: 'Year', fieldName: 'Year__c', type: 'text' },
	{ label: 'Nationality/Location', fieldName: 'Nationality__c', type: 'text' },
	{
		label: 'Action', type: 'button-icon', fixedWidth: 60,
		typeAttributes: { label: '', name: 'delete', title: 'delete', iconName: 'utility:delete' }
	}
];

const ACCOUNT_FULL_COLUMN_CONFIG = [
	{
		label: 'Sanctions Result', fieldName: 'CACertificate', type: 'url',
		typeAttributes: { label: 'CA Certificate', fieldName: 'ComplyAdvantage_Certificate__c', target: '_blank' }
	},
	{ label: 'Name', fieldName: 'Name__c', type: 'text' },
	{ label: 'Role', fieldName: 'Role__c', type: 'text' },
	{ label: 'Type', fieldName: 'Type__c', type: 'Picklist' },
	{ label: 'Year', fieldName: 'Year__c', type: 'text' },
	{ label: 'Nationality', fieldName: 'Nationality__c', type: 'text' },
	{
		label: 'Match Status', fieldName: 'Match_Status__c', type: 'tooltip',
		typeAttributes: {
			text: { fieldName: 'Match_Status__c' },
			tooltip: { fieldName: 'Match_Status__c' },
			date: { fieldName: 'Updated_Date__c' },
			id: { fieldName: 'Id' }
		}
	},
	{ label: 'Link to CA', fieldName: 'CAUrl', type: 'url', typeAttributes: { label: 'Link to CA', fieldName: 'Share_URL__c' } },
	{
        label: 'Notes/Comments',
        fieldName: 'Notes__c',
        type: 'textarea',
        editable: true
    },
	{ label: 'Screened Date&Time', fieldName: 'ScreeningDate', type: 'text', },
	{ label: 'Screened by', fieldName: 'Screened_By__c', type: 'text' },
	{
		label: 'Audit History', type: 'button-icon', fixedWidth: 60,
		typeAttributes: { label: '', name: 'history', title: 'history', iconName: 'utility:forward_up' }
	}
];

const ACCOUNT_HISTORY_COLUMNS = [
	{
		label: 'Sanctions Result', fieldName: 'CACertificate', type: 'url',
		typeAttributes: { label: 'CA Certificate', fieldName: 'ComplyAdvantage_Certificate__c', target: '_blank' }
	},
	{
		label: 'Match Status', fieldName: 'Match_Status__c', type: 'tooltip',
		typeAttributes: {
			text: { fieldName: 'Match_Status__c' },
			tooltip: { fieldName: 'Match_Status__c' },
			date: { fieldName: 'Updated_Date__c' },
			id: { fieldName: 'Id' }
		}
	},
	{ label: 'Link to CA', fieldName: 'CAUrl', type: 'url', typeAttributes: { label: 'Link to CA', fieldName: 'Share_URL__c' } },
	{ label: 'Screened Date&Time', fieldName: 'ScreeningDate', type: 'text' },
	{ label: 'Screened by', fieldName: 'Screened_By__c', type: 'text' }
];

const BUTTON_LABEL = 'Run Compliance Check';
const REVIEW_BUTTON_LABEL='Assign for Review';
const BACK_LABEL = 'Back to Record';
const BASE_URL_CA = CANavigationURL;
const CA_CERTIFICATE_URL = CACertificateURL;
const VIEW_ALL = 'View Previous Screening Results';
const ERROR_MSG = CAMessageforFailedRecords_Individual;
const CA_MESSAGE_SUCCESS=CAMessageonFirstTimeScreening_Individual;
const CA_MESSAGE_ERROR=CAMessageonFailedScreening_Individual;
const CA_MESSAGE_PROCESSING=CAMessageonProcessingStatus_Individual;
const CA_MESSAGE_FIRST_PROCESSING=CAMessageonFirstProcessing_Individual;
const CA_MESSAGE_COMBINED_STATUS=CAMessageonCombinedStatus_Individual;
const CA_MESSAGE_RECORD_SIZE=CAMessageonEntitySize_Claims;
const CA_MESSAGE_RESCREENING_SUCCESS=CAMessageonSuccessfulEntities;
const CA_MESSAGE_RESCREENING_FAILED=CAMessageonFailedEntities;
const CA_MESSAGE_EXCEPTION=CAMessageonExceptions;
const CA_MESSAGE_BROKER_VALUE=CAMessageonBrokerReview;
const CERTIFICATE_TYPE = 'Individual';
const CERTIFICATE_TYPE1 = 'Individual1';
const ACCOUNT_SENCTION_LABEL = 'Enhanced Due Diligence (Only for High Risk or Life Accounts)';
export default class CaAdditionalEntitiesListViewCmp extends NavigationMixin(LightningElement) {
	subscription = null;
	currentPageReference;
	// Context object which provides information about the LWC that are using the Lightning message service.
	@wire(MessageContext)
	messageContext;
	// To get record id from the page
	@api recordId;
	status;
	currenRecordId;
	// To get object name from the page
	@api objectApiName;
	// To store data being displayed
	@track tableData = [];
	fullTableData = [];
	@track timeOut = false;
	@track showMore = true;
	// To store column configuration
	tableColumns;
	isModalOpen = false;
	historyRows;
	historyColumns;
	// To store if component is in record page or not
	isInRecordPage;
	isTableReady = true;
	isSpinner = false;
	@api shouldReload;
	@api recordIdView;
	@api isViewAll;
	@track draftValues = [];
	@track isModalOpenforReview=false;
    @track currentUserName;
    @track selectedOption;
	isPopupOpen = false;
	@track sectionLabel = '';
	@api strTitle = 'Enhanced Due Diligence (Only for High Risk Country)';
	// To store text to be displayed on UI
	label = {
		buttonLabel: BUTTON_LABEL,
		backLabel: BACK_LABEL,
		reviewButton: REVIEW_BUTTON_LABEL,
		viewAllLabel: VIEW_ALL,
		error: ERROR_MSG,
		showMoreLink: 'Show more',
		showLessLink: 'Show less'
	};

	inpRecord = {
		name: "",
		role: "",
		nationality: "",
		purchasedate: "",

	};
	url;
	viewAllPage;
	isRendered = false;
	selectedRows = [];
	changeList = [];
	isEdit;
	isLargeTable;
	localReload;
	selectedStatus = [];
	dataVisibility = false;
	get disableButton() {
		return !this.isTableReady;
	}
	@wire(CurrentPageReference)
	setCurrentPageReference(currentPageReference) {
		this.currentPageReference = currentPageReference;
		this.renderedCallback();
		if (this.connected) {
			this.strTitle = 'Enhanced Due Diligence (Only for High Risk Territory)';
			this.handleViewALLPageResults();
			this.getAddtionalEntities();
		}
			else {
			this.generateUrlOnConnected = true;
		}
	}
	//method for handling all the Compliance results in the view all page
	handleViewALLPageResults() {
		var pageRef = this.currentPageReference;
		var sanctionRecordId = pageRef.state.c__recordId;
		this.recordId = sanctionRecordId;
		this.sectionLabel = pageRef.state.c__sectionName;
		this.objectName = pageRef.state.c__objectAPIName;
	}

	// Lifecycle hook which fires when a component is inserted into the DOM
	connectedCallback() {
		fetchUserDetails()
        .then((result) => {
            console.log('data----'+JSON.stringify(result));
            this.users=result;
        })
        .catch((error) => {
            this.error = error;
        });
		this.sectionLabel = this.strTitle;
		//subscribing to the Lightning Message Service Channel from the uploadFile LWC
		if (!this.subscription) {
			this.subscription = subscribe(
				this.messageContext,
				additionalEntitiesDataTableMC,
				(message) => {
					this.tableData = message;
					this.getAddtionalEntities();
				}
			);
		}
		this.tableData = '';
	}

	showSpinnerHandler(event) {
		this.isSpinner = event.detail.data;
		this.isTableReady = !event.detail.data;
	}

	// Lifecycle hook which fires when a component is removed from the DOM
	disconnectedCallback() {
		unsubscribe(this.subscription);
		this.subscription = null;
	}

	renderedCallback() {
		if (!this.isRendered || this.currenRecordId != this.recordId || (this.shouldReload != this.localReload)) {
			this.localReload = this.shouldReload;
			this.isEdit = false;
			if (this.objectApiName) {
				this.isInRecordPage = true;
				this.tableColumns = COLUMN_CONFIG;
				this.getAddtionalEntities();
			} else {
				this.connected = true;
				this.isInRecordPage = false;
				this.tableColumns = ACCOUNT_FULL_COLUMN_CONFIG;
				//this.tableColumns = this.recordId && this.recordId.startsWith('001') ? ACCOUNT_FULL_COLUMN_CONFIG : CLAIMS_FULL_COLUMN_CONFIG;
				this.getAddtionalEntities();
			}
			// Setting up redirection link
			let cmpDef = {
				componentDef: "c:CaAdditionalEntitiesListViewCmp",
				state: {
					//Value you want to pass to the next lwc component
					c__recordId: this.recordId,
					c__objectAPIName: this.objectApiName,
					c__sectionName: this.sectionLabel
				}
			};
			let encodedDef = btoa(JSON.stringify(cmpDef));
			this.viewAllPage = {
				type: "standard__webPage",
				attributes: {
					url: "/one/one.app#" + encodedDef
				}
			};

			this[NavigationMixin.GenerateUrl](this.viewAllPage)
				.then(url => this.url = url);
			this.isRendered = true;
		}
	}

	updateInput(event) {
		this.inpRecord[event.currentTarget.dataset.field] = event.currentTarget.value;
	}
	get radioOptions() {
        console.log('users---'+this.users);
        return this.users.map(user => ({ label: user, value: user }));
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
        this.isModalOpenforReview=true;
        }

    }
    submitDetails()
    {      
        getUserInfoDetails({userName:this.currentUserName,individualId:this.selectedRows})
        .then((result) => {
            this.isModalOpenforReview=false;
        })
        .catch((error) => {
            this.error = error;
        });
        
    }
    closeModalforReview()
    {
        this.isModalOpenforReview=false;
		this.currentUserName=null;
    }
	saveHandleAction(event) {
        const updatedFields = event.detail.draftValues;
        let idValue;
        // Prepare records to update
        const updatedRecords = updatedFields.map(updatedField => {
			idValue=updatedField.Notes__c;
            return { Id: updatedField.Id, ...updatedField };
        });
 
		if(idValue!=null)
		{
        // Perform the update on the server
        updateIndividuals({ updatedIndividuals: updatedRecords })
            .then(() => {
				let tempTable=[];
				console.log('tempTable---'+JSON.stringify(this.tableData));
                tempTable.push([...this.tableData]);
				console.log('tempTablebefore---'+JSON.stringify(tempTable));
                tempTable.push([...updatedRecords]);
                console.log('tempTableafter---'+JSON.stringify(tempTable));
                this.table=[...tempTable];
				console.log('tableafter---'+JSON.stringify(this.table));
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

	//method to display all the Compliance results in Compliance check tab and 
	//in View all page
	getAddtionalEntities() {
		getData({ recordId: this.recordId })
			.then(result => {
				let tempList = [];
				result.forEach(sanction => {
					let tempObj = Object.assign({}, sanction);
					console.log('tempObjACRA---' + JSON.stringify(tempObj));
					if (!(tempObj.SearchReference_Id__c || tempObj.Match_Status__c == 'Processing' || tempObj.Match_Status__c == 'Error') && !this.objectApiName) {
						return;
					}
					if ((tempObj.SearchReference_Id__c || tempObj.Match_Status__c == 'Error') && this.objectApiName) {
						return;
					}
					if (tempObj.SearchReference_Id__c) {
						let tempColumn = [];
						var strDateTime = tempObj.Screening_Date__c;
						tempObj.CAUrl = BASE_URL_CA + tempObj.SearchReference_Id__c;
						tempObj.CACertificate = CA_CERTIFICATE_URL + tempObj.Id + '&CertificateType=' + CERTIFICATE_TYPE;
						var myDateString = new Date(strDateTime);
						const timeZone = TIME_ZONE;
						var mydate = myDateString.toLocaleString("en-US", { timeZone: timeZone })
						tempObj.ScreeningDate = mydate;
						this.tableColumns.forEach(column => {
							column.cellAttributes = { class: 'slds-text-color_default' }
							tempColumn.push(column);
						});
						this.tableColumns = tempColumn;
					}
					if (tempObj.Match_Status__c === 'Error') {
						let tempColumn = [];
						var strDateTime = tempObj.Screening_Date__c;
						var myDateString = new Date(strDateTime);
						const timeZone = TIME_ZONE;
						var mydate = myDateString.toLocaleString("en-US", { timeZone: timeZone })
						tempObj.ScreeningDate = mydate;
						this.tableColumns.forEach(column => {
							column.cellAttributes = { class: 'slds-text-color_error' }
							tempColumn.push(column);
						});
						this.tableColumns = tempColumn;
						this.isPopupOpen = true;
					}
					tempList.push(tempObj);
				});
				if (this.objectApiName) {
					this.fullTableData = tempList;
					this.tableData = tempList.slice(0, 10);
					this.isLargeTable = this.fullTableData.length > 10;
				} else {
					this.tableData = [...tempList];
					this.draftValues = [];
				}
				this.currenRecordId = this.recordId;
			})
			.catch(error => {
				console.log(error);
			});
	}

	handleclosePopup() {
		this.isPopupOpen = false;
	}

	handleRowAction(event) {
		const actionName = event.detail.action.name;
		const row = event.detail.row;
		switch (actionName) {
			case "delete":
				deleteComplianceScreening({ recordId: row.Id })
					.then(result => {
						this.inpRecord = {
							name: "",
							role: "",
							nationality: "",
							purchasedate: ""
						};
						this.showUIToast('Success', 'Record got deleted successfully', 'success', '5000', 'dismissable');
						this.getAddtionalEntities();
					})
					.catch(error => {
						console.log(error);
					});
				break;
			case "history":
				getComplianceHistory({ individualId: row.Id })
					.then(result => {
						let tempTable = [];
						result.forEach(history => {
							let tempObj = Object.assign({}, history);
							var strDateTime = tempObj.Screening_Date__c;
							tempObj.CAUrl = BASE_URL_CA + tempObj.SearchReference_Id__c;
							tempObj.CACertificate = CA_CERTIFICATE_URL + tempObj.Id + '&CertificateType=' + CERTIFICATE_TYPE1;
							var myDateString = new Date(strDateTime);
							const timeZone = TIME_ZONE;
							var mydate = myDateString.toLocaleString("en-US", { timeZone: timeZone });
							tempObj.ScreeningDate = mydate;
							tempTable.push(tempObj);
						});
						this.historyRows = tempTable;
						this.historyColumns = this.recordId && this.recordId.startsWith('001') ? ACCOUNT_HISTORY_COLUMNS : CLAIMS_FULL_COLUMN_CONFIG;
						this.isModalOpen = true;
					})
					.catch(error => {
						console.log(error);
					});
				break;
			default:
				break;
		}
	}
	//method to navigate to the View all screen on click of View Previous Screening Results
	handleViewAll() {
		this[NavigationMixin.Navigate](this.viewAllPage);
	}

	handleSelect(event) {
		let tempList = [];
		let selectedStatus = [];
		event.detail.selectedRows.forEach(row => {
			tempList.push(row.Id);
			selectedStatus.push(row.Match_Status__c);
		});
		this.selectedRows = [...tempList];
		this.selectedStatus = [...selectedStatus];
	}

	/******************************************************************************************************************************************** 
	 * @description deletes the selected rows.
	********************************************************************************************************************************************/
	handleDelete() {
		if (this.selectedRows.length === 0) {
			this.showUIToast('No records selected', 'Please select atleast one entity to delete', 'info', '5000', 'pester');
		} else {
			deleteIndividualsList({ individualId: this.selectedRows })
				.then((result) => {
					this.showUIToast('Success', 'Records got deleted successfully', 'success', '5000', 'dismissable');
					this.getAddtionalEntities();
					this.selectedRows=[];
					this.localReload=true;
				})
				.catch((error) => {
					this.showUIToast('Error', 'Something went wrong', 'error', '5000', 'dismissable');
					console.log('error: ' + error);
				});
		}
	}
	
	/******************************************************************************************************************************************** 
	 * @description Handle the Comply Advantage Check for the selected rows.
	********************************************************************************************************************************************/
	handleRecheck() {
		this.isSpinner = true;
		this.isTableReady = false;
		this.status = this.selectedStatus;
		if (this.selectedRows.length === 0) {
			this.showUIToast('No records selected', CA_MESSAGE_RECORD_SIZE, 'warning', '5000', 'pester');
			this.isSpinner = false;
			this.isTableReady = true;
		} else {
			getSanctionCheckResults({ individualId: this.selectedRows, accountId: this.recordId, status: this.status })
				.then((result) => {
					if (result.successToast == 'Success' && this.isInRecordPage == false) {
						this.showUIToast('Success', CA_MESSAGE_RESCREENING_SUCCESS, 'success', '5000', 'dismissable');
						this.isSpinner = false;
						this.isTableReady = true;
                        this.selectedRows=[];						
					}
					if (result.successToast == 'Success' && this.isInRecordPage == true) {
						this.showUIToast('Success', CA_MESSAGE_SUCCESS, 'success', '5000', 'dismissable');
						this.isSpinner = false;
						this.isTableReady = true;
						this.selectedRows=[];	
					}
					if(result.statusforToast=='ErrorStatus' && this.isInRecordPage == true)
					{
						this.showUIToast('Error', CA_MESSAGE_ERROR, 'error', '5000', 'dismissable');
						this.isSpinner = false;
						this.isTableReady = true;
						this.selectedRows=[];
					}
					if(result.statusforToast=='ErrorStatus' && this.isInRecordPage == false)
					{
						this.showUIToast('Error', CA_MESSAGE_RESCREENING_FAILED, 'error', '5000', 'dismissable');
						this.isSpinner = false;
						this.isTableReady = true;
						this.selectedRows=[];
					}
					if (result.statusforToast == 'ProcessingStatus') {
						this.showUIToast('Warning', CAMessageonProcessingStatus_Individual, 'warning', '5000', 'dismissable');
						this.isSpinner = false;
						this.isTableReady = true;
						this.selectedRows=[];	
					}
					if (result.statusforToast == 'NotProcessing') {
						this.showUIToast('Info', CA_MESSAGE_FIRST_PROCESSING, 'info', '5000', 'dismissable');
						this.isSpinner = false;
						this.isTableReady = true;
						this.selectedRows=[];	
					}
					if (result.statusforToast == 'bothStatus') {
						//var statusValue1 = result.statusCountforProcessing;
						//var statusValue2 = result.statusCountforOther;
						this.showUIToast('Info', CAMessageonCombinedStatus_Individual, 'info', '7000', 'dismissable');
						this.isSpinner = false;
						this.isTableReady = true;
						this.selectedRows=[];	
					}
					this.isSpinner = false;
					this.isTableReady = true;
					this[NavigationMixin.Navigate](this.viewAllPage);
					this.handleViewALLPageResults();
					this.localReload = true;
				})
				.catch((error) => {
						this.showUIToast('Something went wrong', CA_MESSAGE_EXCEPTION, 'error', '7000', 'dismissable');
					this.isSpinner = false;
					this.isTableReady = true;
				});
				
		}
	}

	/******************************************************************************************************************************************** 
	 * @description Action for manually adding additional entities.
	********************************************************************************************************************************************/
	handleFormSubmit() {
		this.dispatchEvent(new CustomEvent('save', { detail: {} }));
	}

	handleFormError(event) {
		// this.showUIToast('Something went wrong', 'Oops.. You don\'t have the necessary privileges to screen this account. See your administrator' 
		// + 'or the Account Owner for help', '5000', 'dismissable');
		const inputFields = this.template.querySelectorAll('lightning-input-field');
		if (inputFields) {
			inputFields.forEach(field => {
				if (field.dataset.field != 'name') {
					// field.reset();
				}
			});
		}
	}

	/******************************************************************************************************************************************** 
	 * @description Adding the data from the manually additional entities form to the data table.
	********************************************************************************************************************************************/
	handleFormSuccess(event) {
		//console.log(JSON.stringify(event.detail));
		let newEntry = {};
		newEntry.Name__c = event.detail.fields.Name__c.value;
		newEntry.Role__c = event.detail.fields.Role__c.value;
		newEntry.Type__c = event.detail.fields.Type__c.value;
		newEntry.Year__c = event.detail.fields.Year__c.value;
		newEntry.Nationality__c = event.detail.fields.Nationality__c.value;
		newEntry.Id = event.detail.id;
		/*if (!/^\d+$/.test(event.detail.fields.Year__c.value)) {
			//alert('afterIf==='+newEntry.Year__c);
            const inputFields = this.template.querySelector('lightning-input-field');
			alert('inputField==='+JSON.stringify(inputFields));
            const event = new ShowToastEvent({
				title: 'Validation Error',
				message: 'Please enter only numeric values.',
				variant: 'error',
			});
			this.dispatchEvent(event);
        } else {*/
		let tempTable = [...this.tableData.slice(0, 9)];
		tempTable.unshift(newEntry);
		this.fullTableData.unshift(newEntry);
		this.isLargeTable = this.fullTableData.length > 10;
		this.tableData = [...tempTable];
		const inputFields = this.template.querySelectorAll('lightning-input-field');
		if (inputFields) {
			inputFields.forEach(field => {
				if (field.dataset.field != 'name') {
					field.reset();
				}
			});
		}
	//}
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

	/******************************************************************************************************************************************** 
	 * @description Handle the navigation to the previous page action.
	********************************************************************************************************************************************/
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
	//method to save the broker review values in the View all page
	handleSave() {
		updateComplianceScreening({ records: JSON.stringify(this.changeList), recordId: this.recordId })
			.then(() => {
				this.showUIToast('Success', 'Record saved successfully', 'success', ' 5000', 'dismissable');
			})
			.catch((error) => {
					this.showUIToast('Something went wrong', CA_MESSAGE_BROKER_VALUE, 'error', '5000', 'dismissable');
				window.location.reload();
			});
		this.isEdit = false;
	}

	/******************************************************************************************************************************************** 
	 * @description Handles closing and opening of section panels.
	 * @param {Object} event
	********************************************************************************************************************************************/
	handleSectionToggle(event) {
		// Querying the associated elements for which event was fired
		let targetId = event.target.dataset.sectionId;
		let section = this.template.querySelector('[data-id="' + targetId + '"]');
		let downarrow = this.template.querySelector('[data-id="' + targetId + '-hide"]');
		let rightarrow = this.template.querySelector('[data-id="' + targetId + '-show"]');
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

	/*******************************************************************************************************************************************/
	closeModal() {
		this.isModalOpen = false;
	}

	/*******************************************************************************************************************************************/
	handleToggleDisplaySize() {
		if (this.showMore) {
			this.tableData = this.fullTableData;
		} else {
			this.tableData = [...this.fullTableData.slice(0, 10)];
		}
		this.showMore = !this.showMore;
	}

	/******************************************************************************************************************************************** 
	 * @description Sends a pop-up notification to alert the user of a success, error, or warning.
	 * @param {String} title 
	 * @param {String} message
	 * @param {String} variant
	********************************************************************************************************************************************/
	showUIToast(title, message, variant, duration, mode) {
		const event = new ShowToastEvent({
			title: title,
			message: message,
			variant: variant,
			duration: duration,
			mode: mode
		});
		this.dispatchEvent(event);
	}
}