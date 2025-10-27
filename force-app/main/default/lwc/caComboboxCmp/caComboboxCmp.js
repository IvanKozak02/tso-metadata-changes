import { LightningElement,api } from 'lwc';

export default class caComboboxCmp extends LightningElement {    
    @api label;
    @api placeholder;
    @api options;
    @api value;
    @api context;
    @api selected;
    @api type;
    isDisabled = false;

    connectedCallback(){
        console.log('Inn combo box');        
        console.log('placeholder--',this.placeholder);
        console.log('selected--',this.selected);
        console.log('combo--options--',JSON.parse(JSON.stringify(this.options)));
        console.log('value--',this.value);
        console.log('context--',this.context);
        console.log('type--',this.type);
        if(this.type && this.type === 'Company') {
            this.isDisabled = true;
        }
        console.log('type--',this.isDisabled);
        console.log('type--',this.type);
        console.log('type--', this.type === 'Company');
    }

    handleChange(event) {
       // debugger;
        //event.preventDefault();
        try{
            console.log('detail '+JSON.stringify(event));
            this.value = event.target.value;
            if(this.value != undefined){
                this.dispatchEvent(new CustomEvent('picklistchanged', {
                    composed: true,
                    bubbles: true,
                    cancelable: true,
                    detail: {
                        data: { context: this.context, value: this.value }
                    }
                }));
            }
        }catch(e){
            console.log('Error in Datatable '+e.message);
        }
        
    }

    @api 
    get picklistOptions(){        
        let options = JSON.parse(JSON.stringify(this.options));        
        if(this.selected != undefined){        
        let foundIndex = options.findIndex((item => item.value == this.selected));        
        options[foundIndex].selected = 'Selected';        
        }
        return options;
    }
}