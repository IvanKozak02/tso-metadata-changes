import LightningDatatable from 'lightning/datatable';
import ComboboxTemplate from './combobox-template.html';
import TooltipTemplate from './tooltip-template.html';

export default class CaPicklistDatatableCmp extends LightningDatatable {
    static customTypes = {
        picklist: {
            template: ComboboxTemplate,
            typeAttributes: ['label', 'placeholder', 'options', 'value', 'context','selected', 'type'],
        }, 
        tooltip : {
            template: TooltipTemplate,
            typeAttributes: ['text', 'tooltip','date','id'],
        } 
    };
}