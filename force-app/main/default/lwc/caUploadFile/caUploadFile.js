import { LightningElement, track, api, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { loadScript } from 'lightning/platformResourceLoader';
import CAUploadFileErrorMessage from '@salesforce/label/c.CAUploadFileErrorMessage';
import convertLabelToApiName from "@salesforce/apex/CAUploadFileController.convertLabelToApiName";
import isMandatoryColumnsEmpty from "@salesforce/apex/CAUploadFileController.isMandatoryColumnsEmpty";
import createAddtionalEntitiesFromFile from "@salesforce/apex/CAUploadFileController.createAddtionalEntitiesFromFile";
import checkValidNumberOfRecords from "@salesforce/apex/CAUploadFileController.checkValidNumberOfRecords";

//Import message service features required for publishing and the message channel
import { publish, MessageContext } from 'lightning/messageService';
import additionalEntitiesDataTableMC from '@salesforce/messageChannel/caAdditionalEntitiesDataTableMessageChannel__c';

import JSZip from '@salesforce/resourceUrl/jszip';
import XLSX_MINI_JS from '@salesforce/resourceUrl/XLSX_MINI_JS';

const UPLOAD_FILE = 'Upload File';
const ERROR_MESSAGE=CAUploadFileErrorMessage;
export default class CaUploadFile extends LightningElement {
	// Context object which provides information about the LWC that are using the Lightning message service.
	@wire(MessageContext)
	messageContext;

	// To get record id from the page
	@api recordId;

	// To upload type of file
	@track acceptedFormats = ['.csv', '.xlsx'];
	isTableReady = true;
	showLoadingSpinner = false;
	jsUtilityInitialized = false;

	MAX_FILE_SIZE = 200000; // Max file size 2.0 MB
	filesUploaded = [];
	fileContent;

	@api componentLabel;
	// To store text to be displayed on UI (HTML)
	label = {
		uploadFile : UPLOAD_FILE
	};
	
	labels = ['Name', 'Type', 'Role', 'Nationality','Year'];
	mandatoryColumns = ['Name', 'Type'];

	get disableButton() {
		return !this.isTableReady;
	}

/***********************************************************************************************************************************************/
	connectedCallback(){
		this.initXL();
	}

/********************************************************************************************************************************************
 * @param {Object} event 
********************************************************************************************************************************************/
	async handleFileUpload(event) {
		const files = event.target.files;
		if (files.length == 1) {
			this.filesUploaded = files;
			this.file = this.filesUploaded[0];
			this.fileName = this.file.name;
			// Extract file extension
			let fileExtension = this.fileName.split('.');
			fileExtension = fileExtension[fileExtension.length - 1];
			const fileContent = await this.readFile(fileExtension);
			// The file will not be successfully uploaded if it is not valid.
			if (await this.checkFileValidation(fileContent)) {
				// Populate the data table and the data base
				await this.populateAdditionalEntities(fileContent);
			} else {
				this.dispatchShowSpiner(false);
				this.showUIToast('Error', ERROR_MESSAGE, 'Error');
			}
		}
	}

/************************************************************************************************************************************************ 
 * @description Clears the value of target input, each time user clicks on field. This ensures that the onchange event will be triggered for the 
 * same file as well.
 * @param {Object} event 
************************************************************************************************************************************************/
	onInputClick = (event) => {
		event.target.value = ''
	}

/************************************************************************************************************************************************ 
 * @description Sends a pop-up notification to alert the user of a success, error, or warning.
 * @param {String} title 
 * @param {String} message
 * @param {String} variant
************************************************************************************************************************************************/ 
	showUIToast(title, message, variant) {
		const event = new ShowToastEvent({
			title: title,
			message: message,
			variant: variant,
			mode: 'pester'
		});
		this.dispatchEvent(event);
	}

/************************************************************************************************************************************************ 
 * @description Reads the file and proccessing it's content.
 * @param {String} fileExtension
************************************************************************************************************************************************/
	async readFile(fileExtension) {
		const file = [...this.template.querySelector('input.file-upload').files][0];
		try {
			setTimeout(() => {
				if (this.showLoadingSpinner) {
					this.showUIToast('Error', ERROR_MESSAGE, 'Error'); 
				}
			}, 10000);
			this.dispatchShowSpiner(false);
			const loadedFile = await this.loadFile(file); // add fileExtension param
			if (fileExtension === 'csv') {
				this.fileContent = this.parseCSV(loadedFile);
			} else {
				this.fileContent = this.parseExcel(loadedFile);
			}
			return this.fileContent;		
		} catch(e) {
			this.showUIToast('Error', ERROR_MESSAGE, 'Error');
			console.log('exception....' +  e);
		}
	}

/************************************************************************************************************************************************ 
 * @description Loading the file
 * @param {Object} file 
 * @param {String} fileExtension
************************************************************************************************************************************************/
	async loadFile(file, fileExtension) { // use in an async function to await on the result 
		return new Promise((resolve, reject) => {
			this.dispatchShowSpiner(true);
			const reader = new FileReader();
			reader.onload = function() {
				resolve(reader.result);
			};
			reader.onerror = function() {
				reject(reader.error);
			};
			if (fileExtension == 'csv') {
				reader.readAsText(file);
			} else {
				reader.readAsBinaryString(file); // file extension is xlsx
			}
		});
	}

/************************************************************************************************************************************************ 
 * @description Converting the contents of a csv file into a string.
 * @param {Object} csv 
************************************************************************************************************************************************/ 
	parseCSV(csv) {
		var lines = csv.split(/\r\n|\n/);
		var result = [];
		var headers = lines[0].split(",");
		for (var i = 1; i < lines.length - 1; i++){
			var obj = {};
			var currentline=lines[i].split(",");
			for (var j = 0; j < headers.length; j++){
				obj[headers[j]] = currentline[j];
			}
			result.push(obj);
		}
		return JSON.stringify(result);
	}

/************************************************************************************************************************************************ 
 * @description Converting the contents of an excel file into a string.
 * @param {Object} xlsx 
************************************************************************************************************************************************/ 
	parseExcel(xlsx) {
		let workbook = XLSX.read(xlsx, {type: 'binary'});
		let headers = [];
		let sheet = workbook.Sheets[workbook.SheetNames[0]];
		let range = XLSX.utils.decode_range(sheet['!ref']);
		let C, R = range.s.r; 
		for (C = range.s.c; C <= range.e.c; ++C) {
			let cell = sheet[XLSX.utils.encode_cell({ c:C, r:R })] 
			let hdr = "UNKNOWN " + C;
			if (cell && cell.t) hdr = XLSX.utils.format_cell(cell);
			headers.push(hdr);
		}
		return JSON.stringify(XLSX.utils.sheet_to_row_object_array(workbook.Sheets[workbook.SheetNames[0]]));
	}

/*******************************************************************************************************************************************/
	initXL = () => {
		if (this.jsUtilityInitialized) {
			return;
		}
		Promise.all([
			loadScript(this, JSZip), 
			loadScript(this, XLSX_MINI_JS),
		])
		.then(()=> {
			this.jsUtilityInitialized = true;
		})
		.catch(error => {
			this.showUIToast('Error', error, 'Error'); 
		});
	}
	
/************************************************************************************************************************************************ 
 * @description Checks if the file content is valid.
 * @param {Array} fileContent
 * @return {Boolean} true if the file content is vaid.
************************************************************************************************************************************************/
	async checkFileValidation(fileContent) {
		let isValid = true;
		// If file size is to long to process (file size should be less then 2MB).
		// If the number of rows exceeds the maximum of 500 rows.
		// If there are any blank fields in the mandatory columns.
		if ((this.file.size > this.MAX_FILE_SIZE) || 
			(500 < await checkValidNumberOfRecords({ jsonString: fileContent })) || 
			(true == await isMandatoryColumnsEmpty({ jsonString: fileContent, mandatoryColumns: this.mandatoryColumns, recordId: this.recordId }))) {
			isValid = false;
		}
		return isValid;
	}

/************************************************************************************************************************************************ 
* @description Populate the data table on the CaAdditionalEntitiesListViewCmp LWC and insert the additional entities into the data base.
* @param {Array} fileContent
************************************************************************************************************************************************/
	async populateAdditionalEntities(fileContent) {
		// Converting each label in the file content into an API name.	
		fileContent = await convertLabelToApiName({ data : fileContent, labels : this.labels});
		console.log('fileContent: ' + fileContent);
		// Inserting the entities from the file content into the data base.
		let result = await createAddtionalEntitiesFromFile({ data: fileContent, recordId : this.recordId });
		this.dispatchShowSpiner(false);
		if (result == 'Success') {
			// Respond to UI event by publishing message
			publish(this.messageContext, additionalEntitiesDataTableMC, JSON.parse(fileContent));
			this.showUIToast('Success',  ' Upload Completed Successfully: ' + ' file name: ' + this.fileName , 'Success');
		}else {
			this.showUIToast('Error', ERROR_MESSAGE, 'Error');
		}
	}

/************************************************************************************************************************************************ 
* @description Fires an event to the container component for the spinner flag.
* @param {Boolean} isSpinner
************************************************************************************************************************************************/
	dispatchShowSpiner(isSpinner) {
		this.showLoadingSpinner = isSpinner;
		this.isTableReady = !isSpinner;
		let event = new CustomEvent('showspinner', {
			detail: {
				data: isSpinner
			}
		});
		this.dispatchEvent(event);
	}
}