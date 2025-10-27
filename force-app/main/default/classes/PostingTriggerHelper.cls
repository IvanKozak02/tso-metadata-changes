public with sharing class PostingTriggerHelper {
	public static Boolean stopTrigger = false;

	public static void onBeforeInsert(List<NIBA__Posting__c> newPostings) {
		if (stopTrigger) {
			return;
		}
		assignVoucherNumberAndJournalReference(newPostings);
	}

	public static void assignVoucherNumberAndJournalReference(List<NIBA__Posting__c> newPostings) {
		List<String> relevantPostingTypes = new List<String>{ 'Journal', 'System' };
		List<NIBA__Posting__c> journalOrSystemPostings = new List<NIBA__Posting__c>();
		for (NIBA__Posting__c newPosting : newPostings) {
			if (String.isNotBlank(newPosting.NIBA__Posting_Type__c) && relevantPostingTypes.contains(newPosting.NIBA__Posting_Type__c)) {
				journalOrSystemPostings.add(newPosting);
			}
		}
		if (journalOrSystemPostings.isEmpty()) {
			return;
		}
		String voucherCounterName = 'Journal And System Posting Voucher Counter';
		List<Integer> voucherCounters = NBU.CounterUtils.getCounterNumbers(voucherCounterName, journalOrSystemPostings.size());
		for (Integer i = 0; i < journalOrSystemPostings.size(); ++i) {
			String voucherCounterStr = String.valueOf(voucherCounters[i]);
			journalOrSystemPostings[i].Voucher_Number__c = voucherCounterStr;
			journalOrSystemPostings[i].Journal_Reference__c = 'JNL' + voucherCounterStr.leftPad(6, '0');
		}
	}
}