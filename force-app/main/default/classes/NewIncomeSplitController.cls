public with sharing class NewIncomeSplitController {
    public String retUrl { get; private set; }
    public Boolean foundError { get; private set; }
    private Id objectId = null;
    public static final String POLICY = 'Novidea_HPC__Policy__c';
    public static final String APPLICATION = 'Novidea_HPC__Application__c';

    public NewIncomeSplitController(ApexPages.StandardController controller) {
        objectId = Apexpages.currentPage().getParameters().get('id');
    }
    public NewIncomeSplitController(ApexPages.StandardSetController controller) {
        objectId = Apexpages.currentPage().getParameters().get('id');
    }

    public void init() {
        foundError = false;
        String objectType = objectId.getSObjectType().getDescribe().getName();
        Id policyLevel = NOVU.RecordTypeUtils.getIdByDevNameAndFullSObjType('Policy_Level', 'HPC_Collection__Income_Split__c');
        if (objectType == APPLICATION) {
            if (Novidea_HPC.TriggerUtils.isTriggerEnabledCSOnly(NOVU.SecurityUtils.STOP_START_CHECK.CHECKFLSACCESS + '')) {
                NOVU.SecurityUtils.checkFields(
                    'Novidea_HPC__Application__c',
                    new Set<String>{ 'Novidea_HPC__Account__c' },
                    NOVU.SecurityUtils.FLS.ACCESS
                );
            }
            Id accountId = [SELECT Novidea_HPC__Account__c FROM Novidea_HPC__Application__c WHERE Id = :objectId].Novidea_HPC__Account__c;
            retUrl = String.Format(
                'lightning/o/HPC_Collection__Income_Split__c/new?recordTypeId={0}&defaultFieldValues=Name={1},' +
                'HPC_Collection__Settlement_Method__c=Settles By Brokerage,HPC_Collection__Application__c={2},' +
                'HPC_Collection__Client__c={3},HPC_Collection__Carrier__c={4}',
                new List<Object>{ policyLevel, 'New_Income_Split_Name', objectId, accountId, accountId }
            );
        } else if (objectType == POLICY) {
            if (Novidea_HPC.TriggerUtils.isTriggerEnabledCSOnly(NOVU.SecurityUtils.STOP_START_CHECK.CHECKFLSACCESS + '')) {
                NOVU.SecurityUtils.checkFields(
                    'Novidea_HPC__Policy__c',
                    new Set<String>{ 'Novidea_HPC__Client__c', 'Novidea_HPC__Carrier__c' },
                    NOVU.SecurityUtils.FLS.ACCESS
                );
            }
            Novidea_HPC__Policy__c policy = [
                SELECT Novidea_HPC__Client__c, RecordType.DeveloperName, Novidea_HPC__Carrier__c
                FROM Novidea_HPC__Policy__c
                WHERE Id = :objectId
            ];
            Boolean hasClient = policy.Novidea_HPC__Client__c != null;
            Boolean hasCarrier = policy.Novidea_HPC__Carrier__c != null;

            retUrl = String.Format(
                'lightning/o/HPC_Collection__Income_Split__c/new?recordTypeId={0}&defaultFieldValues=Name={1},' +
                'HPC_Collection__Settlement_Method__c=Settles By Brokerage,HPC_Collection__Policy__c={2}' +
                (hasClient ? ',HPC_Collection__Client__c={3}' : '') +
                (hasCarrier ? ',HPC_Collection__Carrier__c={4}' : ''),
                new List<Object>{
                    policyLevel,
                    '',
                    objectId,
                    policy.Novidea_HPC__Client__c,
                    policy.Novidea_HPC__Carrier__c
                }
            );
        }
    }
}