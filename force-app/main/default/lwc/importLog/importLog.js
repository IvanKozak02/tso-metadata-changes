import { LightningElement, api, track } from 'lwc';
const appPackage = '/apex/ImportLogPackage';

export default class ImportLog extends LightningElement {
    @api recordId;
    @track pageUrl;

    get orgUrl() {
        const urlString = window.location.href;
        return urlString.substring(0, urlString.indexOf("/lightning"));
      }
    
    connectedCallback() {
        this.pageUrl = this.orgUrl + appPackage;
    }
}