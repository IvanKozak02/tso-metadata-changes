public with sharing class CreateGroupPostingBatch implements Schedulable {

    private String dispatcherName = 'NIBA.IbaDispatcher';
    private String className = 'NIBA.GroupPostingDynamicallyController';
    private String actionName = 'createPostingGroupByBatch';
    
    private final string GROUP_POSTING_BATCH = 'Query_By_Statement_Accounts_Batch';
    private final string GROUP_TYPE = 'Account Statement';
    private final string QUERY_NAME = 'defaultQuery'; // The key should match the key in the custom metadata Query_By_Statement_Accounts_Batch
    
    /** To be used for tests */
    private Boolean isTestSuccess;
    
    /** Default Constructor */
    public CreateGroupPostingBatch() {}
    
    /** Constructor for unit tests */
    public CreateGroupPostingBatch(String dispatcherName, String className, String actionName, Boolean isTestSuccess) {
        this.dispatcherName = dispatcherName != null ? dispatcherName : this.dispatcherName;
        this.className = className != null ? className : this.className;
        this.actionName = actionName != null ? actionName : this.actionName;
        this.isTestSuccess = isTestSuccess;
    }
    
    public void execute(SchedulableContext q) {
        try {
            Map<String, Object> dataMap = new Map<String, Object>{
                'relatedRecordIds' => null,
                'metadataName' => GROUP_POSTING_BATCH,
                'groupType' => GROUP_TYPE,
                'asOfDate' => null,
                'queryName' => QUERY_NAME
            };
            if (Test.isRunningTest()) {
                if(isTestSuccess == true) {
                    System.debug('Test result: CreateGroupPostingBatch executed successfully');
                    return;
                }
            }
            NOVU.NovideaRequest request = new NOVU.NovideaRequest(dispatcherName, className, actionName, dataMap, null, null);
            NOVU.NovideaResponse response = (NOVU.NovideaResponse) NOVU.ActionsController.ActionsCall(request, dispatcherName);
            if (!response.Success) {
                throw new NOVU.NovideaExceptions.ConfigurationException(response.Message);
            }
        } catch (Exception exc) {
            System.debug(exc.getMessage());
            throw new NOVU.NovideaExceptions.ConfigurationException(exc.getMessage());
        }
    }
}