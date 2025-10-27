@isTest
public class ContentVersionTriggerHelperTest {
	@isTest
	static void testCreateDocGenFromContentVersion() {
		ContentVersion cv1 = new ContentVersion(
			Title = 'Test Document 1',
			PathOnClient = 'test1.docx',
			VersionData = Blob.valueOf('Test Content')
		);

		ContentVersion cv2 = new ContentVersion(
			Title = 'Test Document 2',
			PathOnClient = 'test2.docx',
			VersionData = Blob.valueOf('Test Content')
		);
		insert new List<ContentVersion>{ cv1, cv2 };

		Map<Id, ContentVersion> contentVersionMap = new Map<Id, ContentVersion>(
			[
				SELECT ContentDocumentId, Title
				FROM ContentVersion
			]
		);

		List<DocGen_Filing_control__c> docGenFilingList = [
			SELECT ContentDocument__c, ContentVersion__c
			FROM DocGen_Filing_control__c
		];

		DocGen_Filing_control__c docGenCv1;
		DocGen_Filing_control__c docGenCv2;
		for (DocGen_Filing_control__c docGenFiling : docGenFilingList) {
			if (contentVersionMap.get(docGenFiling.ContentVersion__c).Title == 'Test Document 1') {
				cv1 = contentVersionMap.get(docGenFiling.ContentVersion__c);
				docGenCv1 = docGenFiling;
			} else {
				cv2 = contentVersionMap.get(docGenFiling.ContentVersion__c);
				docGenCv2 = docGenFiling;
			}
		}

		Assert.areEqual(2, docGenFilingList.size(), 'There should be two DocGen_Filing_control__c records created.');
		Assert.areEqual(cv1.ContentDocumentId, docGenCv1.ContentDocument__c, 'ContentDocument__c should match the first docGen');
		Assert.areEqual(cv1.Id, docGenCv1.ContentVersion__c, 'ContentVersion__c should match the first docGen');
		Assert.areEqual(cv2.ContentDocumentId, docGenCv2.ContentDocument__c, 'ContentDocument__c should match the second docGen');
		Assert.areEqual(cv2.Id, docGenCv2.ContentVersion__c, 'ContentVersion__c should match the second docGen');
	}
}