import { LightningElement, track, api} from 'lwc';

export default class AngularAppContainer extends LightningElement {
    @api src;
    @api recordId;
    @api height = '550px';
    @track isAppLoaded = false;
    @track isMessageSend = false;

    get iframe() {
      return this.template.querySelector('iframe');
    }

    connectedCallback() {
        this.appListener = this.handleAppEvents.bind(this);
        window.addEventListener("message", this.appListener);
    }

    renderedCallback() {
      if(!this.isAppLoaded) return;

      const message = {
        recordId: this.recordId
      }
      this.postMessageToApp(message);
      this.isMessageSend = true;
    }

    handleAppEvents(event) {
        const data = event.data;
    
        if(data.isLoaded) {
          this.isAppLoaded = data.isLoaded;
          console.log('App is loaded!');
        };
    }

    postMessageToApp(message) {
      this.iframe.contentWindow.postMessage(message, '*');
    }
}