@isTest(seeAllData=false)
private with sharing class PostingTriggerHelperTest {
	@TestSetup
	private static void makeData() {
		NIBA__Posting__c journalPosting1 = new NIBA__Posting__c(NIBA__Posting_Type__c = 'Journal');
		NIBA__Posting__c cashReceiptPosting = new NIBA__Posting__c(NIBA__Posting_Type__c = 'Cash Receipt');
		NIBA__Posting__c systemPosting = new NIBA__Posting__c(NIBA__Posting_Type__c = 'System');
		NIBA__Posting__c claimPosting1 = new NIBA__Posting__c(NIBA__Posting_Type__c = 'Claim');
		NIBA__Posting__c claimPosting2 = new NIBA__Posting__c(NIBA__Posting_Type__c = 'Claim');
		NIBA__Posting__c journalPosting2 = new NIBA__Posting__c(NIBA__Posting_Type__c = 'Journal');
		Database.insert(
			new List<NIBA__Posting__c>{ journalPosting1, journalPosting2, systemPosting, cashReceiptPosting, claimPosting1, claimPosting2 }
		);
	}

	@isTest
	private static void testCounterIsCreatedWithCorrectValue() {
		List<NBU__Counter__c> counter = [
			SELECT NBU__Counter__c
			FROM NBU__Counter__c
			WHERE NBU__Counter_Name__c = 'Journal And System Posting Voucher Counter'
		];
		System.assert(!counter.isEmpty(), 'Counter should have been created');
		System.assertEquals(3, counter[0].NBU__Counter__c, 'Incorect counter number');
	}

	@isTest
	private static void testPostingCreatedWithReference() {
		List<NIBA__Posting__c> postings = [SELECT NIBA__Posting_Type__c, Voucher_Number__c, Journal_Reference__c FROM NIBA__Posting__c];
		System.assert(!postings.isEmpty(), 'Postings should have been created');
		List<String> referencedPostingTypes = new List<String>{ 'Journal', 'System' };
		Set<String> expectedJournalReferences = new Set<String>{ 'JNL000001', 'JNL000002', 'JNL000003' };
		for (NIBA__Posting__c currPosting : postings) {
			if (referencedPostingTypes.contains(currPosting.NIBA__Posting_Type__c)) {
				System.assert(
					String.isNotBlank(currPosting.Voucher_Number__c) && String.isNotBlank(currPosting.Journal_Reference__c),
					'Posting should have reference values'
				);
				System.assert(
					expectedJournalReferences.remove(currPosting.Journal_Reference__c),
					'Posting did not have an expected Journal Reference'
				);
			}
		}
	}
}