/*
This process allows the implementer to decide in the flow process how to open the generated record/specific URL with different options,
In a new window/new tab/same tab.
*/
({
    invoke : function(component, event, helper) {
        return new Promise(function(resolve, reject) {        
            
            let URL = component.get("v.URL");
            let BrowserMode = component.get("v.BrowserMode").toLowerCase();
            let target = '_blank';
            let features = '';
            
            switch (BrowserMode) {
                case 'sametab':
                    target = '_self';
                    break;
                case 'newwindow':
                    features = features + 'height=100';
                    break;
                default:
                    break;
            }
         
            window.open( URL, target, features );
            resolve();
               
        });
    }
})