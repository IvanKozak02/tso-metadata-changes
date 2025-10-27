public class TrialBalanceDataFixBatch implements Database.Batchable<SObject>, Database.Stateful {
    static private final Date TODAY = Date.today();
    final private Id legalEntityId;
    final private Date currentDate;
    final private Date endingDate;

    // Parameterized constructor
    public TrialBalanceDataFixBatch(String legalEntityId, Date startingDate, Date endingDate) {
        this.legalEntityId = legalEntityId;
        this.currentDate = startingDate != null ? startingDate : TODAY.addYears(-1);
        this.endingDate = endingDate != null ? endingDate : TODAY.addDays(-1);
    }

    // Start method
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([
                SELECT Id, Name, NIBA__Trial_Balance_Date__c, NIBA__Legal_Entity__c, NIBA__Accounting_Period__c
                FROM NIBA__Trial_Balance_History__c
                WHERE NIBA__Legal_Entity__c = :this.legalEntityId
                AND NIBA__Trial_Balance_Date__c = :this.currentDate
                LIMIT 2
        ]);
    }

    // Execute method
    public void execute(Database.BatchableContext bc, List<NIBA__Trial_Balance_History__c> scope) { //scope = 1 TBH every time
        if (scope.isEmpty()) {
            System.debug('Warning message: There is no Trial Balance History for Legal Entity ' + this.legalEntityId + ' - ' + this.currentDate);
            return;
        }

        List<NIBA__Trial_Balance_History__c> updatedTrialBalances = new List<NIBA__Trial_Balance_History__c>();

        for (NIBA__Trial_Balance_History__c trialBalance : scope) { //scope = 2 TBH every time
            try {
                editJsonTrialBalanceHistory(legalEntityId, trialBalance);
                updatedTrialBalances.add(trialBalance);
            } catch (Exception e) {
                System.debug('Error message: Error while editing a trial balance history: ' + this.legalEntityId + ' - ' + this.currentDate);
                System.debug('Exception: ' + e.getMessage());
            }
        }

        if (!updatedTrialBalances.isEmpty()) {
            try {
                Database.update(updatedTrialBalances);
            } catch (Exception e) {
                System.debug('Error message: Error while updating trial balance histories: ' + e.getMessage());
            }
        }
    }

    // Finish method
    public void finish(Database.BatchableContext bc) {
        Date nextDate = this.currentDate.addDays(1);
        if (nextDate <= this.endingDate) {
            // Schedule the next batch run with a batch size of 1
            Database.executeBatch(new TrialBalanceDataFixBatch(this.legalEntityId, nextDate, this.endingDate), 1);
        }
    }


    //**************************************************** Internal Logic ********************************************//
    private static final String CLIENT = 'Client';
    private static final String THIRD_PARTY = 'Third Party';
    private static final String INSURER = '(Re)Insurer';
    private static final Set<String> ACCOUNT_TYPES_TO_ACCUMULATE = new Set<String>{ CLIENT, THIRD_PARTY, INSURER };

    //SELECT
    private static final String GENERIC_SELECT =
            'SELECT ' +
                    'SUM(NIBA__Credit_Amount_In_Settlement_CCY__c) creditLabel, ' +
                    'SUM(NIBA__Debit_Amount_In_Settlement_CCY__c) debitLabel, ' +
                    'NIBA__Settlement_Currency__c, ' +
                    'NIBA__Legal_Entity__c, ';
    private static final String SPECIFIC_ACCOUNT_SELECT =
            GENERIC_SELECT +
                    'NIBA__Account__r.Name nameLabel, ' +
                    'NIBA__Account__r.NIBA__Accounting_Code__c codeLabel ';
    private static final String ACCUMULATED_ACCOUNT_SELECT = GENERIC_SELECT + 'NIBA__Account__r.NIBA__Account_Type__c typeLabel ';

    //WHERE CLAUSE
    private static final String GENERIC_FILTER =
            'WHERE ' +
                queryConditionIsAllocated() +
                'NIBA__Settlement_Currency__c != NULL AND ' +
                '(NIBA__Credit_Amount_In_Settlement_CCY__c > 0 OR NIBA__Debit_Amount_In_Settlement_CCY__c > 0) AND ' +
                'NIBA__Legal_Entity__c IN :legalEntityIds AND ' +
                'NIBA__Account__r.NIBA__Account_Type__c != NULL AND ' +
                'CreatedDate < :currentDate AND ' +
                '(NIBA__Allocation_Ref__c = NULL OR NIBA__Allocation_Ref__r.CreatedDate > :currentDate) ';

    private static final String ACCUMULATED_ACCOUNTS_FILTER = ' NIBA__Account__r.NIBA__Account_Type__c IN :accountTypes '; //('Client','Third Party','(Re)Insurer')
    private static final String SPECIFIC_ACCOUNTS_FILTER = ' NIBA__Account_Type__c NOT IN :accountTypes ';

    //GROUP_BY
    private static final String GENERIC_GROUP_BY = ' GROUP BY NIBA__Legal_Entity__c, NIBA__Legal_Entity__r.Name, NIBA__Settlement_Currency__c, ';
    private static final String ACCUMULATED_GROUP_BY = GENERIC_GROUP_BY + ' NIBA__Account__r.NIBA__Account_Type__c ';
    private static final String SPECIFIC_GROUP_BY = GENERIC_GROUP_BY + ' NIBA__Account__r.Name, NIBA__Account__r.NIBA__Accounting_Code__c ';
    
    private static void editJsonTrialBalanceHistory(Id legalEntityId, NIBA__Trial_Balance_History__c trialBalance) {
        Map<String, Map<String, NIBA.TrialBalanceController.CurrencyTable>> legalEntityToCurrencyNameToTableMap = new Map<String, Map<String, NIBA.TrialBalanceController.CurrencyTable>>();
        List<Id> legalEntityIds = new List<Id>{legalEntityId};
        Datetime trialBalanceDatetime = getDatetime(trialBalance.NIBA__Trial_Balance_Date__c, legalEntityId);

        if(trialBalance.NIBA__Accounting_Period__c == null) {
            trialBalance.NIBA__JSON_Data__c = runTheProcessForDates(legalEntityIds, trialBalanceDatetime);
        } else {
            trialBalance.NIBA__JSON_Data__c = runTheProcessForAccountingPeriod(legalEntityIds, trialBalanceDatetime, trialBalance.NIBA__Accounting_Period__c);
        }
    }

    /**
     * Processes trial balance histories for the given legal entity IDs FILTER BY Posting.CreatedDate
     *
     * @param legalEntityIds List<Id> - The list of legal entity IDs to process.
     * @return String - The generated trial balance history JSON.
     */
    private static String runTheProcessForDates(List<Id> legalEntityIds, Datetime trialBalanceDatetime) {
        Map<String, Map<String, NIBA.TrialBalanceController.CurrencyTable>> legalEntityToCurrencyNameToTableMap = new Map<String, Map<String, NIBA.TrialBalanceController.CurrencyTable>>();

        List<AggregateResult> results = queryBalanceOfAccumulatedAccounts(legalEntityIds, trialBalanceDatetime);
        mapAggregatedCurrencyResultsInPlace(results, legalEntityToCurrencyNameToTableMap, true);

        results = queryBalanceOfSpecificAccounts(legalEntityIds, trialBalanceDatetime);
        mapAggregatedCurrencyResultsInPlace(results, legalEntityToCurrencyNameToTableMap, false);

        return createTrialBalanceHistories(legalEntityToCurrencyNameToTableMap);
    }

    /**
     * Processes trial balance histories for the given legal entity IDs FILTER BY Posting.Accounting_Period__c
     *
     * @param legalEntityIds List<Id> - The list of legal entity IDs to process.
     * @return String - The generated trial balance history JSON.
     */
    private static String runTheProcessForAccountingPeriod(List<Id> legalEntityIds, Datetime trialBalanceDatetime, Id accountingPeriodId) {
        Map<String, Map<String, NIBA.TrialBalanceController.CurrencyTable>> legalEntityToCurrencyNameToTableMap = new Map<String, Map<String, NIBA.TrialBalanceController.CurrencyTable>>();

        List<AggregateResult> results = queryBalanceOfAccumulatedAccountsAccountingPeriod(legalEntityIds, trialBalanceDatetime, accountingPeriodId);
        mapAggregatedCurrencyResultsInPlace(results, legalEntityToCurrencyNameToTableMap, true);

        results = queryBalanceOfSpecificAccountsAccountingPeriod(legalEntityIds, trialBalanceDatetime, accountingPeriodId);
        mapAggregatedCurrencyResultsInPlace(results, legalEntityToCurrencyNameToTableMap, false);

        return createTrialBalanceHistories(legalEntityToCurrencyNameToTableMap);
    }

    private static List<AggregateResult> queryBalanceOfAccumulatedAccountsAccountingPeriod(List<Id> legalEntityIds, Datetime currentDate, Id accountingPeriodId) {//currentDate use in the dynamic query
        postingSecurityCheck();
        Set<String> accountTypes = ACCOUNT_TYPES_TO_ACCUMULATE; //use in the dynamic query

        String query =
            ACCUMULATED_ACCOUNT_SELECT +
            ' FROM NIBA__Posting__c ' +
            GENERIC_FILTER +
            ' AND ' +
            'NIBA__Accounting_Period__c = :accountingPeriodId ' +
            ' AND ' +
            ACCUMULATED_ACCOUNTS_FILTER +
            ACCUMULATED_GROUP_BY;

        return Database.query(query);
    }

    private static List<AggregateResult> queryBalanceOfSpecificAccountsAccountingPeriod(List<Id> legalEntityIds, Datetime currentDate, Id accountingPeriodId) {//currentDate use in the dynamic query
        postingSecurityCheck();
        Set<String> accountTypes = ACCOUNT_TYPES_TO_ACCUMULATE; //use in the dynamic query

        String query =
            SPECIFIC_ACCOUNT_SELECT +
            ' FROM NIBA__Posting__c ' +
            GENERIC_FILTER +
            ' AND ' +
            'NIBA__Accounting_Period__c = :accountingPeriodId ' +
            ' AND ' +
            SPECIFIC_ACCOUNTS_FILTER +
            SPECIFIC_GROUP_BY;

        return Database.query(query); //This does not consider two accounts with the same account name without an accounting code.
    }

    private static List<AggregateResult> queryBalanceOfSpecificAccounts(List<Id> legalEntityIds, Datetime currentDate) {//currentDate use in the dynamic query
        postingSecurityCheck();
        Set<String> accountTypes = ACCOUNT_TYPES_TO_ACCUMULATE;
        String query = SPECIFIC_ACCOUNT_SELECT +
                       ' FROM NIBA__Posting__c ' +
                       GENERIC_FILTER +
                       ' AND ' +
                       SPECIFIC_ACCOUNTS_FILTER +
                       SPECIFIC_GROUP_BY;
        return Database.query(query);
    }

    private static List<AggregateResult> queryBalanceOfAccumulatedAccounts(List<Id> legalEntityIds, Datetime currentDate) { //currentDate use in the dynamic query
        postingSecurityCheck();
        Set<String> accountTypes = ACCOUNT_TYPES_TO_ACCUMULATE; //use in the dynamic query
        String query = ACCUMULATED_ACCOUNT_SELECT +
                       ' FROM NIBA__Posting__c ' +
                       GENERIC_FILTER +
                       ' AND ' +
                       ACCUMULATED_ACCOUNTS_FILTER +
                       ACCUMULATED_GROUP_BY;
        return Database.query(query);
    }

    private static String createTrialBalanceHistories(Map<String, Map<String, NIBA.TrialBalanceController.CurrencyTable>> legalEntityToCurrencyNameToTableMap) {
        List<String> legalEntityIds = new List<String>(legalEntityToCurrencyNameToTableMap.keySet());
        Map<String, NIBA.TrialBalanceController.CurrencyTable> currencyToTableMap = legalEntityToCurrencyNameToTableMap.get(legalEntityIds[0]);
        String dataAsJSON = JSON.serialize(currencyToTableMap); //(NOVU.JsonUtils.serialize(legalEntityToCurrencyNameToTableMap, 1, 0))[0];
        return dataAsJSON;
    }

    private static void mapAggregatedCurrencyResultsInPlace(List<AggregateResult> results, 
            Map<String, Map<String, NIBA.TrialBalanceController.CurrencyTable>> legalEntityToCurrencyNameToTableMap, 
            Boolean isAccountType)
    {
        for (AggregateResult result : results) {
            Id legalEntityId = (Id) result.get('NIBA__Legal_Entity__c');
            String currencyName = (String) result.get('NIBA__Settlement_Currency__c');

            if (!legalEntityToCurrencyNameToTableMap.containsKey(legalEntityId)) {
                legalEntityToCurrencyNameToTableMap.put(legalEntityId, new Map<String, NIBA.TrialBalanceController.CurrencyTable>());
            }

            Map<String, NIBA.TrialBalanceController.CurrencyTable> currencyToCurrencyTableMap = legalEntityToCurrencyNameToTableMap.get(
                legalEntityId
            );
            addCurrencyToTheTableMap(currencyToCurrencyTableMap, currencyName);

            NIBA.TrialBalanceController.CurrencyTable currentTable = currencyToCurrencyTableMap.get(currencyName);
            Map<String, NIBA.TrialBalanceController.CurrencyRow> currentRows = currentTable.currencyDataMap;

            Decimal debitValue = (Decimal) result.get('debitLabel');
            Decimal creditValue = (Decimal) result.get('creditLabel');
            String debitDecimal = String.valueOf(debitValue);
            String creditDecimal = String.valueOf(creditValue);
            NIBA.TrialBalanceController.CurrencyRow currentRow = setCurrencyRowLogic(isAccountType, result, creditDecimal, debitDecimal);

            currentRows.put(currentRow.name, currentRow);
            // currentTable.addTotalBalance(creditDecimal, debitDecimal); method is not visible, implement here:
            currentTable.credit = getSumOfStringsNumbers(currentTable.credit, creditDecimal);
            currentTable.debit = getSumOfStringsNumbers(currentTable.debit, debitDecimal);
            currentTable.total = getSumOfStringsNumbers(currentTable.total, getDifferenceOfStringsNumbers(debitDecimal, creditDecimal));
        }
    }

    private static String getSumOfStringsNumbers(String one, String other) {
        one = one == null ? '0' : one;
        other = other == null ? '0' : other;
        Decimal sumDecimal = Decimal.valueOf(one) + Decimal.valueOf(other);
        return String.valueOf(sumDecimal);
    }

    private static String getDifferenceOfStringsNumbers(String one, String other) {
        one = one == null ? '0' : one;
        other = other == null ? '0' : other;
        Decimal diffDecimal = Decimal.valueOf(one) - Decimal.valueOf(other);
        return String.valueOf(diffDecimal);
    }
    
    private static void addCurrencyToTheTableMap(Map<String, NIBA.TrialBalanceController.CurrencyTable> currencyToCurrencyTableMap, String currencyName) {
        if (!currencyToCurrencyTableMap.containsKey(currencyName)) {
            NIBA.TrialBalanceController.CurrencyTable currencyTable = ConstructCurrencyTable(currencyName);
            currencyToCurrencyTableMap.put(currencyName, currencyTable);
        }
    }

    // the CurrencyTable constructor is not visible - implement here
    private static NIBA.TrialBalanceController.CurrencyTable ConstructCurrencyTable(String currencyName) {
        NIBA.TrialBalanceController.CurrencyTable currencyTable = new NIBA.TrialBalanceController.CurrencyTable();
        currencyTable.name = currencyName;
        currencyTable.total = currencyTable.credit = currencyTable.debit = '0';
        currencyTable.currencyDataMap = new Map<String, NIBA.TrialBalanceController.CurrencyRow>();
        return currencyTable;
    }

    private static NIBA.TrialBalanceController.CurrencyRow setCurrencyRowLogic(Boolean isAccountType, AggregateResult result, String creditValue, String debitValue) {
        String name;
        String code;

        if (isAccountType) {
            String accountType = (String) result.get('typeLabel');
            Map<String, String> nameAndCode = getNameAndCodeForAccountType(accountType);
            name = nameAndCode.get('name');
            code = nameAndCode.get('code');
        } else {
            name = (String) result.get('nameLabel');
            code = result.get('codeLabel') != null ? (String) result.get('codeLabel') : '';
        }

        NIBA.TrialBalanceController.CurrencyRow currencyRow = ConstructCurrencyRow(name, code, creditValue, debitValue);
        return currencyRow;
    }

    // the CurrencyRow constructor is not visible - implement here
    private static NIBA.TrialBalanceController.CurrencyRow ConstructCurrencyRow(String name, String code, String creditValue, String debitValue) {
        NIBA.TrialBalanceController.CurrencyRow currencyRow = new NIBA.TrialBalanceController.CurrencyRow();
        currencyRow.name = name;
        currencyRow.code = code;
        currencyRow.credit = creditValue;
        currencyRow.debit = debitValue;
        currencyRow.value = getDifferenceOfStringsNumbers(debitValue, creditValue);
        return currencyRow;
    }

    private static Map<String, String> getNameAndCodeForAccountType(String accountType) {
        String name;
        String code;

        switch on accountType {
            when 'Client' {
                name = 'Clients';
                code = 'C';
            }
            when 'Third Party' {
                name = 'Third Parties';
                code = 'T';
            }
            when '(Re)Insurer' {
                name = 'Underwriters';
                code = 'U';
            }
            when else {
                throw new NOVU.NovideaExceptions.InvalidDataException('Invalid Account Type');
            }
        }

        return new Map<String, String>{ 'name' => name, 'code' => code };
    }

    private static void postingSecurityCheck() {
        if (NOVU.TriggerUtils.isTriggerEnabled('checkFLSAccess')) {
            Set<String> postingFields = new Set<String>{
                'NIBA__Credit_Amount_In_Settlement_CCY__c',
                'NIBA__Debit_Amount_In_Settlement_CCY__c',
                'NIBA__Settlement_Currency__c',
                'NIBA__Legal_Entity__c',
                'NIBA__Allocation_Ref__c',
                'NIBA__Account__c'
            };
            NOVU.SecurityUtils.checkFields('NIBA__Posting__c', postingFields, NOVU.SecurityUtils.FLS.ACCESS);

            Set<String> accField = new Set<String>{ 'NIBA__Account_Type__c', 'NIBA__Accounting_Code__c' };
            NOVU.SecurityUtils.checkFields('Account', accField, NOVU.SecurityUtils.FLS.ACCESS);
        }
    }

    public static final String POSTING_STATUS_PENDING = 'Pending for Approval';
    /**
     * NIBA__Posting__c.NIBA__Status__c is not exist in old IBA versions
    * @description Validate if Posting in statuses "Pending Approval", "Approved"
    * @return queryPart (String) query part to filter Postings in statuses "Pending Approval", "Approved"
    */
    private static String queryConditionIsAllocated() {
        // Define the object and field name
        final String objectApiName = 'NIBA__Posting__c';
        final String fieldName = 'NIBA__Status__c';
        String queryPart = '';

        // Check if the field exists on the object
        SObjectType objectType = Schema.getGlobalDescribe().get(objectApiName);
        Map<String, Schema.SObjectField> fieldMap = objectType.getDescribe().fields.getMap();
        if (fieldMap.containsKey(fieldName)) {
            // The field exists, add filter to the dynamic query
            queryPart = 'NIBA__Status__c != \'' + POSTING_STATUS_PENDING + '\' AND ';
        }

        return queryPart;
    }



    //********************************************************* Dates Utilities *********************************************************/
    private static final String CHECK_FLS_ACCESS = 'checkFLSAccess';
    private static final String ACCOUNT_TIME_ZONE_FIELD_API_NAME = 'NBU__Account_Time_Zone__c';
    private static final String ACCOUNT_CONFIGURATION_SOBJECT_API_NAME = 'NBU__Account_Configuration__c';
    private static TimeZone defaultOrganizationTimeZone;
    
    /**
     * @description getDatetime convert Date value to the END OF THE DAY in Datetime type
     * @param  dateValue     date in Date type
     * @param  legalEntityId legal entity context
     * @return               the END OF THE DAY in Datetime type
     */
    private static Datetime getDatetime(Date dateValue, Id legalEntityId) {
        // Create the last minute of the day in GMT
        Datetime gmtLastMinuteOfDay = Datetime.newInstanceGmt(dateValue.year(), dateValue.month(), dateValue.day(), 23, 59, 59);
        
        // Get the current user's time zone
        TimeZone userTimeZone = UserInfo.getTimeZone();
        
        // Convert the GMT Datetime to the user's local time
        Datetime localLastMinuteOfDay = gmtLastMinuteOfDay.addSeconds(userTimeZone.getOffset(gmtLastMinuteOfDay) / 1000);
        
        // Log the local Datetime
        System.debug('Local Datetime: ' + localLastMinuteOfDay);
        
        // If you need to convert it back to GMT
        Datetime adjustedGmtDatetime = localLastMinuteOfDay.addSeconds(-userTimeZone.getOffset(localLastMinuteOfDay) / 1000);
        
        // Log the adjusted GMT Datetime
        System.debug('Adjusted GMT Datetime: ' + adjustedGmtDatetime);
    
        return adjustedGmtDatetime;
    }
    
    /**
     * Purpose of this method to get Time Zone of Legal entity
     * Legal Entity Time Zone stored on NBU__Account_Time_Zone__c of associated Account Configuration record
     * @param legalEntityId - legal entity Id
     * @return TimeZone - Legal Entity Time Zone
     */
    private static TimeZone getLegalEntityTimeZone(Id legalEntityId) {
      
       
        TimeZone legalEntityTimeZone = UserInfo.getTimeZone();

        return legalEntityTimeZone;
    }
    
    /**
     * Purpose of this method to get default Time Zone
     * Default Time Zone of Legal Entity = Company Information Time Zone(TimeZoneSidKey of Organization record).
     */
    private static void setDefaultOrganizationTimeZone() {
        if (defaultOrganizationTimeZone != null) {
            return;
        }
        String organizationTimeZoneName = '';
        if (NOVU.TriggerUtils.isTriggerEnabled(CHECK_FLS_ACCESS)) {
            final String sObjectApiName = 'Organization';
            final Set<String> sObjectFieldsSet = new Set<String>{ 'TimeZoneSidKey' };
            NOVU.SecurityUtils.checkFields(sObjectApiName, sObjectFieldsSet, NOVU.SecurityUtils.FLS.ACCESS);
        }
        String organizationTimeZoneSidKey = [SELECT TimeZoneSidKey FROM Organization].TimeZoneSidKey;
        defaultOrganizationTimeZone = TimeZone.getTimeZone(organizationTimeZoneSidKey);
    }
}