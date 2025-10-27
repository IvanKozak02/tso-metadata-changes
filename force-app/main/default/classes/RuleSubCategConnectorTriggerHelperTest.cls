@isTest
private class RuleSubCategConnectorTriggerHelperTest {
	@TestSetup
	static void makeData(){
		Account client = new Account(Name = 'client', Novidea_HPC__Tax_ID__c = '345');
		Account carrier = new Account(Name = 'carrier', Novidea_HPC__Tax_ID__c = '567');

		Novidea_HPC__Policy__c policy = new Novidea_HPC__Policy__c(
			Novidea_HPC__Policy_Number__c = '123',
			Novidea_HPC__Client__c = client.id,
			Novidea_HPC__Carrier__c = carrier.id
		);

		Database.insert(policy);

		Novidea_HPC__Income__c parentIncome = new Novidea_HPC__Income__c(
			Novidea_HPC__Policy__c = policy.id,
			Novidea_HPC__Premium__c = 550,
			Novidea_HPC__Number_of_Payments__c = 1,
			Novidea_HPC__Carrier__c = carrier.id,
			Hpc_Collection__First_Payment_Date__c = Date.today(),
			Novidea_HPC__Effective_Date__c = date.today().addMonths(-1),
			Novidea_HPC__Expiration_Date__c = date.today().addMonths(11)
		);

		insert parentIncome;
	}

	@isTest
	static void testOnBeforeInsertNegative() {
		List<Novidea_HPC__Policy__c> policy = [
			SELECT Id,
			(SELECT Id FROM Novidea_HPC__Incomes__r)
			FROM
			Novidea_HPC__Policy__c
		];

		Novidea_HPC__Income__c parentIncome = policy[0].Novidea_HPC__Incomes__r[0];

		Novidea_HPC__Rule_Sub_Category_Connector__c newRuleConnector = new Novidea_HPC__Rule_Sub_Category_Connector__c(
			Novidea_HPC__Income__c = parentIncome.Id,
			Novidea_HPC__Rate__c = 1,
			Novidea_HPC__Tax_Base__c = 10
		);

		insert newRuleConnector;

		List<Novidea_HPC__Rule_Sub_Category_Connector__c> ruleConnectorFromDb = [
			SELECT Novidea_HPC__Tax_Base__c FROM Novidea_HPC__Rule_Sub_Category_Connector__c
		];

		System.assertEquals(10, ruleConnectorFromDb[0].Novidea_HPC__Tax_Base__c, 'Novidea_HPC__Tax_Base__c should remain 10');
	}

	@isTest
	static void testOnBeforeInsertPositive() {
		List<Novidea_HPC__Policy__c> policy = [
			SELECT Novidea_HPC__Carrier__c,
			(SELECT Id FROM Novidea_HPC__Incomes__r)
			FROM
			Novidea_HPC__Policy__c
		];

		Novidea_HPC__Income__c parentIncome = policy[0].Novidea_HPC__Incomes__r[0];

		Novidea_HPC__Income__c childIncome = new Novidea_HPC__Income__c(
			Novidea_HPC__Client_Income__c = parentIncome.Id,
			Novidea_HPC__Policy__c = policy[0].Id,
			Novidea_HPC__Premium__c = 550,
			Novidea_HPC__Number_of_Payments__c = 1,
			Novidea_HPC__Carrier__c = policy[0].Novidea_HPC__Carrier__c,
			Hpc_Collection__First_Payment_Date__c = Date.today(),
			Novidea_HPC__Effective_Date__c = date.today().addMonths(-1),
			Novidea_HPC__Expiration_Date__c = date.today().addMonths(11)
		);
		insert childIncome;

		Novidea_HPC__Rule_Sub_Category_Connector__c newRuleConnectorParent = new Novidea_HPC__Rule_Sub_Category_Connector__c(
			Novidea_HPC__Income__c = parentIncome.Id,
			Novidea_HPC__Rate__c = 1,
			Novidea_HPC__Tax_Base__c = 10
		);

		Novidea_HPC__Rule_Sub_Category_Connector__c newRuleConnectorChild = new Novidea_HPC__Rule_Sub_Category_Connector__c(
			Novidea_HPC__Income__c = childIncome.Id,
			Novidea_HPC__Rate__c = 1,
			Novidea_HPC__Tax_Base__c = 10
		);

		insert new List<Novidea_HPC__Rule_Sub_Category_Connector__c>{newRuleConnectorParent, newRuleConnectorChild};

		List<Novidea_HPC__Rule_Sub_Category_Connector__c> ruleConnectorsFromDb = [
			SELECT Novidea_HPC__Tax_Base__c, Novidea_HPC__Income__c FROM Novidea_HPC__Rule_Sub_Category_Connector__c
		];

		for (Novidea_HPC__Rule_Sub_Category_Connector__c ruleConnector : ruleConnectorsFromDb) {
			if(ruleConnector.Novidea_HPC__Income__c == parentIncome.Id){
				newRuleConnectorParent = ruleConnector;
			} else if(ruleConnector.Novidea_HPC__Income__c == childIncome.Id){
				newRuleConnectorChild = ruleConnector;
			}
		}

		System.assertEquals(550, newRuleConnectorChild.Novidea_HPC__Tax_Base__c, 'Novidea_HPC__Tax_Base__c for the child connector should be changed to 550');
		System.assertEquals(10, newRuleConnectorParent.Novidea_HPC__Tax_Base__c, 'Novidea_HPC__Tax_Base__c for the parent should remain 10');
	}

	@isTest
	static void testOnBeforeInsertBulk() {
		List<Novidea_HPC__Policy__c> policy = [
			SELECT Novidea_HPC__Carrier__c,
			(SELECT Id FROM Novidea_HPC__Incomes__r)
			FROM
			Novidea_HPC__Policy__c
		];

		List<Novidea_HPC__Income__c> parentIncomes = new List<Novidea_HPC__Income__c>();
		for (Integer i = 0; i < 5; i++) {
			Novidea_HPC__Income__c parentIncome = new Novidea_HPC__Income__c(
				Novidea_HPC__Policy__c = policy[0].id,
				Novidea_HPC__Premium__c = 100 + i,
				Novidea_HPC__Number_of_Payments__c = 1,
				Novidea_HPC__Carrier__c = policy[0].Novidea_HPC__Carrier__c,
				Hpc_Collection__First_Payment_Date__c = Date.today(),
				Novidea_HPC__Effective_Date__c = date.today().addMonths(-1),
				Novidea_HPC__Expiration_Date__c = date.today().addMonths(11)
			);

			parentIncomes.add(parentIncome);
		}
		insert parentIncomes;

		List<Novidea_HPC__Income__c> childIncomes = new List<Novidea_HPC__Income__c>();

		for (Novidea_HPC__Income__c parentIncome : parentIncomes) {
			Novidea_HPC__Income__c childIncome = new Novidea_HPC__Income__c(
				Novidea_HPC__Client_Income__c = parentIncome.Id,
				Novidea_HPC__Policy__c = policy[0].id,
				Novidea_HPC__Premium__c = parentIncome.Novidea_HPC__Premium__c,
				Novidea_HPC__Number_of_Payments__c = 1,
				Novidea_HPC__Carrier__c = policy[0].Novidea_HPC__Carrier__c,
				Hpc_Collection__First_Payment_Date__c = Date.today(),
				Novidea_HPC__Effective_Date__c = date.today().addMonths(-1),
				Novidea_HPC__Expiration_Date__c = date.today().addMonths(11)
			);
			childIncomes.add(childIncome);
		}

		insert childIncomes;

		List<Novidea_HPC__Rule_Sub_Category_Connector__c> newRuleConnectors = new List<Novidea_HPC__Rule_Sub_Category_Connector__c>();
		for (Novidea_HPC__Income__c parentIncome : parentIncomes) {
			Novidea_HPC__Rule_Sub_Category_Connector__c newRuleConnector = new Novidea_HPC__Rule_Sub_Category_Connector__c(
				Novidea_HPC__Income__c = parentIncome.Id,
				Novidea_HPC__Rate__c = 1,
				Novidea_HPC__Tax_Base__c = 10
			);
			newRuleConnectors.add(newRuleConnector);
		}

		for (Novidea_HPC__Income__c childIncome : childIncomes) {
			Novidea_HPC__Rule_Sub_Category_Connector__c newRuleConnector = new Novidea_HPC__Rule_Sub_Category_Connector__c(
				Novidea_HPC__Income__c = childIncome.Id,
				Novidea_HPC__Rate__c = 1,
				Novidea_HPC__Tax_Base__c = 10
			);
			newRuleConnectors.add(newRuleConnector);
		}

		insert newRuleConnectors;

		List<Novidea_HPC__Rule_Sub_Category_Connector__c> ruleConnectorsFromDb = [
			SELECT Novidea_HPC__Income__r.Novidea_HPC__Premium__c,  Novidea_HPC__Income__r.Novidea_HPC__Client_Income__c, Novidea_HPC__Tax_Base__c
			FROM Novidea_HPC__Rule_Sub_Category_Connector__c
			WHERE Novidea_HPC__Income__c != NULL
		];

		Integer parentCounter = 0;
		Integer childCounter = 0;

		for (Novidea_HPC__Rule_Sub_Category_Connector__c ruleConnector : ruleConnectorsFromDb) {
			if(ruleConnector.Novidea_HPC__Income__r.Novidea_HPC__Client_Income__c != null){
				System.assertEquals(ruleConnector.Novidea_HPC__Income__r.Novidea_HPC__Premium__c, ruleConnector.Novidea_HPC__Tax_Base__c, 
					'The rule connector tax base for uwr txns should be equal to the uwr txn premium');
					childCounter++;
			} else{
				System.assertEquals(10, ruleConnector.Novidea_HPC__Tax_Base__c, 'The rule connector tax base for parent txns should remain 10');
				parentCounter++;
			}
		}

		System.assertEquals(5, parentCounter, parentCounter);
		System.assertEquals(5, childCounter, childCounter);

		List<HPC_Collection__Receipt__c> receiptList = [
			SELECT Id FROM HPC_Collection__Receipt__c
			WHERE HPC_Collection__Income__c IN :parentIncomes
			OR HPC_Collection__Income__c IN :childIncomes
		];

		List<Novidea_HPC__Rule_Sub_Category_Connector__c> ruleConnectorsForReceipts = new List<Novidea_HPC__Rule_Sub_Category_Connector__c>();
		for (HPC_Collection__Receipt__c receipt : receiptList) {
			Novidea_HPC__Rule_Sub_Category_Connector__c newRuleConnector = new Novidea_HPC__Rule_Sub_Category_Connector__c(
				HPC_Collection__Receipt__c = receipt.Id,
				Novidea_HPC__Rate__c = 1,
				Novidea_HPC__Tax_Base__c = 10
			);
			ruleConnectorsForReceipts.add(newRuleConnector);
		}

		insert ruleConnectorsForReceipts;

		Integer parentCounterReceipt = 0;
		Integer childCounterReceipt = 0;

		ruleConnectorsForReceipts = [
			SELECT HPC_Collection__Receipt__r.HPC_Collection__Net_Premium__c, HPC_Collection__Receipt__r.HPC_Collection__Client_Receipt__c,
			Novidea_HPC__Tax_Base__c
			FROM Novidea_HPC__Rule_Sub_Category_Connector__c
			WHERE HPC_Collection__Receipt__c != NULL
		];

		for (Novidea_HPC__Rule_Sub_Category_Connector__c ruleConnector : ruleConnectorsForReceipts) {
			if(ruleConnector.HPC_Collection__Receipt__r.HPC_Collection__Client_Receipt__c != null){
				System.assertEquals(ruleConnector.HPC_Collection__Receipt__r.HPC_Collection__Net_Premium__c, ruleConnector.Novidea_HPC__Tax_Base__c, 
					'The rule connector tax base for uwr receipts should be equal to the uwr receipt premium');
					parentCounterReceipt++;
			} else{
				System.assertEquals(10, ruleConnector.Novidea_HPC__Tax_Base__c, 'The rule connector tax base for parent receipts should remain 10');
				childCounterReceipt++;
			}
		}
	}
}