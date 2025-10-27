@isTest
public with sharing class PolicyBreakdownServiceTest {
	@isTest
	static void callSaveBreakdownsDispatcherTest() {
		Novidea_HPC__Product_Def__c multiSectionGeneralDef = new Novidea_HPC__Product_Def__c(Name = 'MultiSectionGeneralDef');
		Novidea_HPC__Product_Def__c defSection1 = new Novidea_HPC__Product_Def__c(Name = 'section 1');
		Novidea_HPC__Product_Def__c defSection2 = new Novidea_HPC__Product_Def__c(Name = 'section 2');
		Novidea_HPC__Product_Def__c sectionCompoundProductDefinition2 = new Novidea_HPC__Product_Def__c(
			Name = 'SectionCompoundParent2',
			Novidea_HPC__DeveloperName__c = 'SectionCompoundParent2'
		);
		Database.insert(new List<Novidea_HPC__Product_Def__c>{ multiSectionGeneralDef, defSection1, defSection2, sectionCompoundProductDefinition2 });
		Novidea_HPC__General_Switches__c gs = new Novidea_HPC__General_Switches__c(Name = 'Default');
		gs.Novidea_HPC__Risk_Sequential_Number_Field__c = 'Novidea_HPC__Endorsement_Number__c';
		gs.Novidea_HPC__No_default_income_creation_Policy_RT_csv__c = 'Multi_Section,Section,Declaration_Multi_Section,Declaration_Section';
		gs.Novidea_HPC__Income_Premium_Field__c = 'Novidea_HPC__Premium__c';
		gs.Novidea_HPC__Multi_Section_Product_Definition_Id__c = multiSectionGeneralDef.Id;
		gs.Novidea_HPC__Income_Payment_Schedule_Field_Api__c = null;
		gs.Novidea_HPC__Income_Is_Approved_Field__c = 'Novidea_HPC__Is_Updated_by_Production__c';
		gs.Novidea_HPC__Third_Party_Main_Income_Field_Api__c = 'Novidea_HPC__Main_Income__c';
		gs.Novidea_HPC__Compound_Section_Header_Product_Def_Id__c = null;
		gs.Novidea_HPC__Policy_Collection_Type_Field_Api__c = '';
		gs.Novidea_HPC__CarrierPBDAllowedStatuses__c = 'Active';
		gs.Novidea_HPC__Third_Party_Main_Income_Field_Api__c = 'Novidea_HPC__Main_Income__c';
		gs.Novidea_HPC__Compound_Section_header_Product_Def_Id__c = sectionCompoundProductDefinition2.Id;
		Database.insert(gs);
		
		String apiClass = 'Novidea_HPC.ConnectDeclarationToBinderApi';
		String actionCall = 'savePolicyBreakdowns';
		Map<String, Id> rtIds = NOVU.RecordTypeUtils.getIdsByDevNameAndFullSObjType(
			new List<String>{ 'Declaration_Multi_Section', 'Declaration_Section', 'Binder_Multi_Section', 'Binder_Section' },
			'Novidea_HPC__Policy__c'
		);
		Novidea_HPC__Policy__c binderMultiPolicy = new Novidea_HPC__Policy__c(
			Name = 'Binder multi Test Policy',
			RecordTypeId = rtIds.get('Binder_Multi_Section'),
			Novidea_HPC__Effective_Date__c = Date.today(),
			Novidea_HPC__Expiration_Date__c = Date.today().addDays(1)
		);
		Novidea_HPC__Policy__c declarationMultiPolicy = new Novidea_HPC__Policy__c(
			Name = 'Declaration multi Test Policy',
			RecordTypeId = rtIds.get('Declaration_Multi_Section'),
			Novidea_HPC__Effective_Date__c = Date.today(),
			Novidea_HPC__Expiration_Date__c = Date.today().addDays(1)
		);
		Database.insert(new List<Novidea_HPC__Policy__c>{ binderMultiPolicy, declarationMultiPolicy });
		Novidea_HPC__Policy__c binderPolicy = new Novidea_HPC__Policy__c(
			Name = 'Binder Test Policy',
			RecordTypeId = rtIds.get('Binder_Section'),
			Novidea_HPC__Main_Policy__c = binderMultiPolicy.Id,
			Novidea_HPC__Effective_Date__c = Date.today(),
			Novidea_HPC__Expiration_Date__c = Date.today().addDays(1)
		);
		Novidea_HPC__Policy__c declarationPolicy = new Novidea_HPC__Policy__c(
			Name = 'Declaration Test Policy',
			RecordTypeId = rtIds.get('Declaration_Section'),
			Novidea_HPC__Main_Policy__c = declarationMultiPolicy.Id,
			Novidea_HPC__Effective_Date__c = Date.today(),
			Novidea_HPC__Expiration_Date__c = Date.today().addDays(1)
		);
		Database.insert(new List<Novidea_HPC__Policy__c>{ binderPolicy, declarationPolicy });
		
		Novidea_HPC__Policy_Breakdown__c policyBreakdown = new Novidea_HPC__Policy_Breakdown__c();
		policyBreakdown.Novidea_HPC__Binder_Section__c = binderPolicy.Id;
		policyBreakdown.Novidea_HPC__Policy__c = declarationPolicy.Id;
		policyBreakdown.Novidea_HPC__Line_Type__c = 'Sign-down';
		policyBreakdown.Novidea_HPC__Written_Line_Percentage__c = 10;
		PolicyBreakdownService.PolicyBreakdownServiceWrapper wrapper = new PolicyBreakdownService.PolicyBreakdownServiceWrapper();
		wrapper.policyBreakdown = policyBreakdown;
		List<PolicyBreakdownService.PolicyBreakdownServiceWrapper> wrappers = new List<PolicyBreakdownService.PolicyBreakdownServiceWrapper>{wrapper};
		List<PolicyBreakdownService.Response> responses = PolicyBreakdownService.callSaveBreakdownsDispatcher(wrappers);
		PolicyBreakdownService.Response response = responses[0];
		
		Assert.areEqual(true, response.success, 'The response should be successful');
		Assert.areEqual('Success', response.message, 'The response Message  should be Success');
		Assert.isNotNull(response.pbdId, 'The response should have the created policy breakdown id');
	}
}