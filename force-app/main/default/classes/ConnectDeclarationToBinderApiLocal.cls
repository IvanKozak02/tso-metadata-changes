public with sharing class ConnectDeclarationToBinderApiLocal {
    @InvocableMethod(label='Call ConnectDeclarationToBinder' description='')
    public static List<String> callHPCConnectDeclarationToBinder(List<IdWrapper> wrappers) {
        String binderDispatcher = 'Novidea_HPC.BinderDispatcher';
        String apiClass = 'Novidea_HPC.ConnectDeclarationToBinderApi';
        String actionCall = 'bindSectionToBinder';
        Map<String, Object> dataInputJson = new Map<String, Object>();
        Map<String, Object> dataMap = new Map<String, Object>{ 'id' => wrappers[0].binderSectionId };
        Map<String, Object> metaData = new Map<String, Object>{
            'recordId' => wrappers[0].pbdId,
            'sObjectToUpdate' => 'Novidea_HPC__Policy__c',
            'fieldToUpdate' => 'Novidea_HPC__Binder_Section__c'
        };
        Map<String, Object> dataEventMap = new Map<String, Object>{ 'metaData' => metaData, 'data' => dataMap };
        List<Object> inputList = new List<Object>{ dataEventMap };
        NOVU.NovideaRequest request = new NOVU.NovideaRequest(binderDispatcher, apiClass, actionCall, dataMap, metaData, InputList, wrappers[0].pbdId);
        NOVU.NovideaResponse response = (NOVU.NovideaResponse) NOVU.ActionsController.ActionsCall(request, binderDispatcher);
        return new List<String>{response.Message};
    }
        

    public class IdWrapper {
        @InvocableVariable
        public Id binderSectionId;

        @InvocableVariable
        public Id pbdId;
    }
}